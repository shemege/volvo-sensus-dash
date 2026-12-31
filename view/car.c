/* car.c - Read-only Volvo Sensus vehicle signals via QtVictoriaIF.dll
 *
 * Uses:
 *  - QVICIFCarSignal::GetInfo()          -> light, night, tyre[4], unit[3], value[4]
 *  - QVICIFCarSignal::GetInfoExtension() -> part[10] (4 doors, boot, 4 windows, roof), climate[2], air, spare
 *  - QVICIFLocation (optional, crash-guarded with data\where-try) -> GPS lat/lon, satellites
 *  - COREDLL GetLocalTime/GetSystemTime  -> clock HH:MM
 *
 * All signals are strictly read-only. Raw bytes are exposed in diag_text so the
 * user can verify what their specific IHU firmware reports on the Diagnostics tab.
 */
#include "view.h"

typedef struct {
  int light;
  char night;
  u8 tyre[4];
  int unit[3];   /* [0]=fuel unit, [1]=speed unit, [2]=distance unit */
  int value[4];  /* [0]=avg fuel, [1]=avg speed, [2]=inst fuel, [3]=distance to empty */
} car_info;

typedef struct {
  u8 part[10];   /* 0..4: 4 doors + boot; 5..9: 4 windows + roof */
  u8 climate[2];
  u8 air;
  u8 spare;
} car_more;

typedef char _chk_info[sizeof(car_info) == 0x28 && __builtin_offsetof(car_info, unit) == 0x0C && sizeof(car_more) == 0x0E ? 1 : -1];

typedef struct {
  unsigned short wYear, wMonth, wDayOfWeek, wDay, wHour, wMinute, wSecond, wMilliseconds;
} SYSTEMTIME;

enum { PARTS = 14 };

char car_says[260];
char gps_says[96];
char clock_text[16];
char diag_text[260];

static u8 now_parts[PARTS], normal_parts[PARTS];
static int is_normal;
static int demo_mode = 0;
static int car_dll_ok = 0;
static int car_sig_ok = 0;
static int gps_state = 0; /* 0=not tried, 1=active, -1=disabled/unavailable */

static wchar_t normal_file[300];
static wchar_t demo_file[300];
static wchar_t where_mark[300];

static void *(*cs_instance)(void);
static void (*cs_init)(void *);
static void *(*cs_get)(void *, car_info *);
static void *(*cs_get_more)(void *, car_more *);

static HANDLE g_vic_lib;
static u32 gps_since;
static volatile int gps_lat_raw, gps_lon_raw, gps_sats;
static volatile u32 gps_seq;
static u32 gps_seen;

static void gps_nothing(void *self) { (void)self; }
static void gps_on_place(void *self, int first, int second, int c, int d, int e, int f, const void *sats, unsigned count)
{
  (void)self; (void)c; (void)d; (void)e; (void)f; (void)sats;
  gps_lat_raw = first;
  gps_lon_raw = second;
  gps_sats = (int)count;
  __atomic_fetch_add(&gps_seq, 1, __ATOMIC_RELEASE);
}
static void *const gps_calls[] = { (void *)gps_nothing, (void *)gps_on_place };
static void *const *gps_listener = gps_calls;

static void *load_sym(HANDLE lib, const char *name)
{
  if (!lib) return 0;
  wchar_t w[200];
  int i = 0;
  for (; name[i] && i < 199; i++) w[i] = (wchar_t)name[i];
  w[i] = 0;
  return (void *)GetProcAddressW(lib, w);
}

static void save_bytes(const wchar_t *path, const u8 *buf, DWORD len)
{
  DWORD put = 0;
  HANDLE f = CreateFileW(path, GENERIC_WRITE, 0, 0, CREATE_ALWAYS, FILE_ATTRIBUTE_NORMAL, 0);
  if (f != INVALID_HANDLE_VALUE) {
    WriteFile(f, buf, len, &put, 0);
    CloseHandle(f);
  }
}

static int load_bytes(const wchar_t *path, u8 *buf, DWORD len)
{
  DWORD got = 0;
  HANDLE f = CreateFileW(path, GENERIC_READ, FILE_SHARE_READ, 0, OPEN_EXISTING, FILE_ATTRIBUTE_NORMAL, 0);
  if (f == INVALID_HANDLE_VALUE) return 0;
  int ok = ReadFile(f, buf, len, &got, 0) && got == len;
  CloseHandle(f);
  return ok;
}

void car_init(void)
{
  wsprintfW(normal_file, L"%scar-normal", g_data);
  wsprintfW(demo_file, L"%sdemo-mode", g_data);
  wsprintfW(where_mark, L"%swhere-try", g_data);

  is_normal = load_bytes(normal_file, normal_parts, PARTS);
  u8 d = 0;
  if (load_bytes(demo_file, &d, 1)) demo_mode = (d != 0);

  g_vic_lib = LoadLibraryW(L"QtVictoriaIF.dll");
  if (g_vic_lib) {
    car_dll_ok = 1;
    cs_init = (void (*)(void *))load_sym(g_vic_lib, "?Initialize@QVICIFCarSignal@@QAAXXZ");
    cs_instance = (void *(*)(void))load_sym(g_vic_lib, "?GetInstance@QVICIFCarSignal@@SAPAV1@XZ");
    cs_get = (void *(*)(void *, car_info *))load_sym(g_vic_lib, "?GetInfo@QVICIFCarSignal@@QBA?AUQVICIF_CarSignal_Info@@XZ");
    cs_get_more = (void *(*)(void *, car_more *))load_sym(g_vic_lib, "?GetInfoExtension@QVICIFCarSignal@@QBA?AUQVICIF_CarSignal_Info_Extension@@XZ");
    if (cs_instance && cs_init) cs_init(cs_instance());
    if (cs_instance && cs_get && cs_get_more) car_sig_ok = 1;
    ihu_log(L"[car] QtVictoriaIF.dll loaded, QVICIFCarSignal=%s", car_sig_ok ? L"ok" : L"missing");
  } else {
    ihu_log(L"[car] QtVictoriaIF.dll not loaded (error %u)", GetLastError());
  }

  fmt(gps_says, sizeof gps_says, "0 0 0 0 0");
  fmt(clock_text, sizeof clock_text, "--:--");
}

void car_learn_shut(void)
{
  memcpy(normal_parts, now_parts, PARTS);
  is_normal = 1;
  save_bytes(normal_file, normal_parts, PARTS);
  char hx[60];
  ihu_log(L"[car] baseline saved: %s", (const wchar_t *)L"ok");
  (void)hex_text(hx, sizeof hx, normal_parts, PARTS, PARTS);
}

void car_set_demo(int on)
{
  demo_mode = on ? 1 : 0;
  u8 d = (u8)demo_mode;
  save_bytes(demo_file, &d, 1);
  ihu_log(L"[car] demo mode set to %d", demo_mode);
}

int car_get_demo(void) { return demo_mode; }

static void update_clock(void)
{
  SYSTEMTIME st;
  memset(&st, 0, sizeof st);
  GetLocalTime(&st);
  if (st.wYear < 2000) GetSystemTime(&st);
  fmt(clock_text, sizeof clock_text, "%02d:%02d", (int)st.wHour, (int)st.wMinute);
}

static void gps_tick(void)
{
  if (gps_state < 0 || !g_vic_lib) return;
  if (gps_state == 0) {
    /* Crash guard: if the previous run aborted during QVICIFLocation init, skip it */
    if (GetFileAttributesW(where_mark) != 0xFFFFFFFFu) {
      gps_state = -1;
      ihu_log(L"[gps] skipped after previous incomplete try");
      return;
    }
    u8 mark = 1;
    save_bytes(where_mark, &mark, 1);
    gps_since = GetTickCount();

    void *(*loc_inst)(void) = (void *(*)(void))load_sym(g_vic_lib, "?GetInstance@QVICIFLocation@@SAPAV1@XZ");
    int (*loc_reg)(void *, void *) = (int (*)(void *, void *))load_sym(g_vic_lib, "?RegisterListener@QVICIFLocation@@QAA_NPAVQVICIFLocationListener@@@Z");
    if (!loc_inst || !loc_reg) {
      DeleteFileW(where_mark);
      gps_state = -1;
      ihu_log(L"[gps] QVICIFLocation symbols not present");
      return;
    }
    void *obj = loc_inst();
    if (!obj || !(loc_reg(obj, (void *)&gps_listener) & 0xFF)) {
      DeleteFileW(where_mark);
      gps_state = -1;
      ihu_log(L"[gps] QVICIFLocation listener registration failed");
      return;
    }
    gps_state = 1;
    ihu_log(L"[gps] QVICIFLocation listener active");
  }
  if (gps_state == 1 && gps_since && GetTickCount() - gps_since > 15000) {
    DeleteFileW(where_mark);
    gps_since = 0;
  }
  u32 seq = __atomic_load_n(&gps_seq, __ATOMIC_ACQUIRE);
  if (seq != gps_seen) {
    gps_seen = seq;
    fmt(gps_says, sizeof gps_says, "1 %d %d %d 0", gps_lat_raw, gps_lon_raw, gps_sats);
  }
}

void car_beat(void)
{
  update_clock();
  gps_tick();

  car_info info;
  car_more more;
  memset(&info, 0, sizeof info);
  memset(&more, 0, sizeof more);
  info.unit[0] = 4; info.unit[1] = 2; info.unit[2] = 2; /* library default = unknown */

  int any = 0;
  if (car_sig_ok) {
    cs_get(cs_instance(), &info);
    cs_get_more(cs_instance(), &more);
    memcpy(now_parts, more.part, 10);
    memcpy(now_parts + 10, info.tyre, 4);
    any = (info.unit[0] != 4 || info.unit[1] != 2 || info.unit[2] != 2);
    for (int k = 0; k < PARTS; k++) any |= (now_parts[k] != 0);
  }

  /* Format for QML Car.qml:
   * [0]=any [1]=known [2..15]=now[14] [16..29]=normal[14]
   * [30..32]=unit[3] [33..36]=value[4] [37]=night [38]=light
   * [39..40]=climate[2] [41]=air [42]=dll_ok [43]=sig_ok
   */
  int n = fmt(car_says, sizeof car_says, "%d %d", any, is_normal);
  for (int k = 0; k < PARTS; k++) n += fmt(car_says + n, (int)sizeof car_says - n, " %d", now_parts[k]);
  for (int k = 0; k < PARTS; k++) n += fmt(car_says + n, (int)sizeof car_says - n, " %d", normal_parts[k]);
  for (int k = 0; k < 3; k++) n += fmt(car_says + n, (int)sizeof car_says - n, " %d", info.unit[k]);
  for (int k = 0; k < 4; k++) n += fmt(car_says + n, (int)sizeof car_says - n, " %d", info.value[k]);
  fmt(car_says + n, (int)sizeof car_says - n, " %d %d %d %d %d %d %d",
      info.night != 0, info.light, more.climate[0], more.climate[1], more.air, car_dll_ok, car_sig_ok);

  char hx[60];
  fmt(diag_text, sizeof diag_text, "DLL:%s SIG:%s GPS:%s | PARTS:%s | CLIM:%02X %02X AIR:%02X LGT:%d NGT:%d",
      car_dll_ok ? "OK" : "NO",
      car_sig_ok ? "OK" : "NO",
      gps_state == 1 ? (gps_seen ? "FIX" : "WAIT") : "OFF",
      hex_text(hx, sizeof hx, now_parts, PARTS, PARTS),
      more.climate[0], more.climate[1], more.air, info.light, info.night != 0);
}
