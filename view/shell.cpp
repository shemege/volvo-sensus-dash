/* shell.cpp - HMI widget-state handshake + QML data bridge for Sensus Telemetry.
 *
 * Follows the verified SPAppstore / sls13n sensus-sdk handshake sequence so the
 * tile renders cleanly on IHU 3.0, 3.1 and 3.2.
 */
#include "view.h"

/* ---- meta-object of TelemetryShell ----------------------------------------- */

static const struct {
  QByteArrayData data[8];
  char chars[68];
} shell_strings = {
  {
    { -1, 14, 0, 8 * 16 - 0 * 16 + 0 },   /* 0 "TelemetryShell" */
    { -1, 6,  0, 8 * 16 - 1 * 16 + 15 },  /* 1 "onWill" */
    { -1, 0,  0, 8 * 16 - 2 * 16 + 22 },  /* 2 "" */
    { -1, 5,  0, 8 * 16 - 3 * 16 + 23 },  /* 3 "onDid" */
    { -1, 7,  0, 8 * 16 - 4 * 16 + 29 },  /* 4 "onFrame" */
    { -1, 6,  0, 8 * 16 - 5 * 16 + 37 },  /* 5 "onFull" */
    { -1, 7,  0, 8 * 16 - 6 * 16 + 44 },  /* 6 "onLearn" */
    { -1, 12, 0, 8 * 16 - 7 * 16 + 52 },  /* 7 "onToggleDemo" */
  },
  "TelemetryShell\0onWill\0\0onDid\0onFrame\0onFull\0onLearn\0onToggleDemo\0"
};

static const unsigned shell_data[] = {
  7,        /* revision */
  0,        /* class name */
  0, 0,     /* class info */
  6, 14,    /* methods: count, offset */
  0, 0,     /* properties */
  0, 0,     /* enums */
  0, 0,     /* constructors */
  0,        /* flags */
  0,        /* signal count */
  1, 0, 44, 2, 0x0a,
  3, 0, 45, 2, 0x0a,
  4, 0, 46, 2, 0x0a,
  5, 0, 47, 2, 0x0a,
  6, 0, 48, 2, 0x0a,
  7, 0, 49, 2, 0x0a,
  43, 43, 43, 43, 43, 43,
  0
};

class TelemetryShell;
static void shell_static_metacall(QObject *o, QMetaObject::Call c, int id, void **a);
static QMetaObject shell_meta = { { 0, &shell_strings, shell_data, shell_static_metacall, 0, 0 } };

typedef void (*register_fn)(void *ui, void *name, void *spoken, void *picture, int slider, unsigned, unsigned, unsigned, int);
static register_fn register_app;
static wchar_t tile_picture[320];

static QString qs_w(const wchar_t *s) { return QString::fromWCharArray((const ushort_t *)s, (int)ihu_wcslen(s)); }
static QString qs_a(const char *s)
{
  wchar_t w[280];
  int i = 0;
  for (; s && s[i] && i < 279; i++) w[i] = (wchar_t)(unsigned char)s[i];
  w[i] = 0;
  return qs_w(w);
}

static void put_text(void *at, const wchar_t *s) { new (at) QString(qs_w(s)); }

static void describe(QIVIBuiltInSystemUI *ui, bool collapsed)
{
  void *text[3];
  if (!register_app) return;
  put_text(&text[0], collapsed ? L"" APP_NAME : L"");
  put_text(&text[1], L"");
  put_text(&text[2], collapsed ? tile_picture : L"");
  register_app(ui, &text[0], &text[1], &text[2], 0, 0, 0, 0, 0);
}

class TelemetryShell : public QObject {
public:
  QQuickView *const view;

  TelemetryShell(QQuickView *v, QIVIBuiltInSystemUI *ui)
    : QObject(0), view(v), sysui(ui), layoutTimer(0), dataTimer(0), ticks(0),
      changing(false), allowed(false), loaded(false), frames(0), blank(0), described(0), last() {}

  const QMetaObject *metaObject() const override { return &shell_meta; }
  void *qt_metacast(const char *name) override
  {
    const char *mine = "TelemetryShell";
    int i = 0;
    while (name && name[i] && name[i] == mine[i]) i++;
    if (name && name[i] == 0 && mine[i] == 0) return this;
    return QObject::qt_metacast(name);
  }
  int qt_metacall(QMetaObject::Call c, int id, void **a) override
  {
    id = QObject::qt_metacall(c, id, a);
    if (id < 0) return id;
    if (c == QMetaObject::InvokeMetaMethod) {
      if (id < 6) shell_static_metacall(this, c, id, a);
      id -= 6;
    }
    return id;
  }

  void onWill()
  {
    changing = true;
    described = 0;
    watch();
    sysui->reportWillSetWidgetStateCompleted(QIVIBuiltInSystemUI::PausingResultNoCapture);
  }

  void onDid()
  {
    changing = false;
    applyLayout();
    sysui->reportDidSetWidgetStateCompleted(QIVIBuiltInSystemUI::DrawingResultFirstDrawCompleted);
    watch();
  }

  void onFrame()
  {
    if (!frames++) ihu_log(L"[tel] first frame drawn");
  }

  void onFull()
  {
    if (sysui) sysui->requestFullScreenView();
  }

  void onLearn()
  {
    car_learn_shut();
    pushData();
  }

  void onToggleDemo()
  {
    car_set_demo(!car_get_demo());
    pushData();
  }

  void pushData()
  {
    car_beat();
    QObject *root = reinterpret_cast<QObject *>(view->rootObject());
    if (!root) return;
    root->setProperty("carSays", QVariant(qs_a(car_says)));
    root->setProperty("gpsSays", QVariant(qs_a(gps_says)));
    root->setProperty("clockText", QVariant(qs_a(clock_text)));
    root->setProperty("diagText", QVariant(qs_a(diag_text)));
    root->setProperty("demoMode", QVariant(car_get_demo()));
  }

  void start()
  {
    loaded = true;
    pushData();
    if (!dataTimer) dataTimer = startTimer(1000, Qt::CoarseTimer);
    if (!sysui) { render(true); return; }
    applyLayout();
    watch();
  }

  void applyLayout()
  {
    if (!sysui) return;
    SystemUI_LayoutInfo l = sysui->getWidgetAttribute();
    int now = l.layoutState == 2 ? 1 : 2;
    if (described != now) { described = now; describe(sysui, now == 1); }
    if (changing && l.layoutState != 3 && l.layoutState != 4) return;
    if (l.x != last.x || l.y != last.y || l.width != last.width || l.height != last.height ||
        l.secondaryY != last.secondaryY || l.layoutState != last.layoutState) {
      last = l;
      ihu_log(L"[tel] layout x=%d y=%d w=%d h=%d state=%u", l.x, l.y, l.width, l.height, l.layoutState);
      QObject *root = reinterpret_cast<QObject *>(view->rootObject());
      if (root) {
        if (l.width > 0 && l.height > 0) {
          root->setProperty("safeX", QVariant(l.x));
          root->setProperty("safeY", QVariant(l.y));
          root->setProperty("safeWidth", QVariant(l.width));
          root->setProperty("safeHeight", QVariant(l.height));
          root->setProperty("touchY", QVariant(l.secondaryY));
        }
        root->setProperty("layoutState", QVariant((int)l.layoutState));
      }
    }
    render(l.layoutState == 3 || l.layoutState == 4);
  }

protected:
  void timerEvent(QTimerEvent *e) override
  {
    int tid = e ? e->timerId() : 0;
    if (tid == dataTimer) {
      if (allowed || !sysui) pushData();
      return;
    }
    if (tid == layoutTimer) {
      applyLayout();
      if (allowed && !frames && ++blank % 8 == 0) {
        view->window()->hide();
        view->window()->show();
        view->window()->requestActivate();
        if (blank < 40) ticks = 24;
      }
      if (--ticks <= 0 && layoutTimer) {
        killTimer(layoutTimer);
        layoutTimer = 0;
      }
    }
  }

private:
  void watch()
  {
    ticks = 24;
    if (!layoutTimer) layoutTimer = startTimer(250, Qt::CoarseTimer);
  }

  void render(bool on)
  {
    if (on == allowed || (on && !loaded)) return;
    allowed = on;
    if (!on) { view->window()->hide(); return; }
    view->window()->show();
    view->window()->requestActivate();
    pushData();
  }

  QIVIBuiltInSystemUI *sysui;
  int layoutTimer, dataTimer, ticks;
  bool changing, allowed, loaded;
  unsigned frames, blank;
  int described;
  SystemUI_LayoutInfo last;
};

static void shell_static_metacall(QObject *o, QMetaObject::Call c, int id, void **a)
{
  (void)a;
  TelemetryShell *s = static_cast<TelemetryShell *>(o);
  if (c != QMetaObject::InvokeMetaMethod) return;
  if (id == 0) s->onWill();
  else if (id == 1) s->onDid();
  else if (id == 2) s->onFrame();
  else if (id == 3) s->onFull();
  else if (id == 4) s->onLearn();
  else if (id == 5) s->onToggleDemo();
}

static bool link_signal(QObject *sender, const char *signal, QObject *receiver, const char *slot, const wchar_t *what)
{
  QMetaObject::Connection c = QObject::connect(sender, signal, receiver, slot, Qt::AutoConnection);
  ihu_log(L"[tel] connect %s: %s", what, c.d_ptr ? L"ok" : L"FAILED");
  return c.d_ptr != 0;
}

struct LateImport { void **slot; const char *name; };
extern "C" LateImport late_IVIExtension[];

static bool load_ivi()
{
  HANDLE m = LoadLibraryW(L"IVIExtension.dll");
  if (!m) { ihu_log(L"[tel] IVIExtension.dll not loaded (%u)", GetLastError()); return false; }
  for (LateImport *f = late_IVIExtension; f->slot; f++) {
    wchar_t w[200];
    int i = 0;
    for (; f->name[i] && i < 199; i++) w[i] = (wchar_t)f->name[i];
    w[i] = 0;
    *f->slot = GetProcAddressW(m, w);
    if (!*f->slot) { ihu_log(L"[tel] IVIExtension missing %s", w); return false; }
  }
  register_app = (register_fn)GetProcAddressW(m, L"?registerAppDescriptions@QIVIBuiltInSystemUI@@QAAXVQString@@00W4SliderType@1@III_N@Z");
  wsprintfW(tile_picture, L"%sapp\\tile_icon.png", g_base);
  return true;
}

TelemetryShell *shell_start(QQuickView *view)
{
  QIVIBuiltInSystemUI *sysui = load_ivi() ? new (ihu_alloc(1024)) QIVIBuiltInSystemUI() : 0;
  shell_meta.d.superdata = qobject_meta_import;
  TelemetryShell *shell = new (ihu_alloc(sizeof(TelemetryShell) + 64)) TelemetryShell(view, sysui);
  link_signal(view->object(), "2frameSwapped()", shell, "1onFrame()", L"frameSwapped");
  if (sysui) {
    link_signal(sysui->object(), "2notifyWillSetWidgetState()", shell, "1onWill()", L"notifyWillSetWidgetState");
    link_signal(sysui->object(), "2notifyDidSetWidgetState()", shell, "1onDid()", L"notifyDidSetWidgetState");
    sysui->requestGetStartUpInformation();
    sysui->requestSwitchImageOperationOnTile(true);
  }
  return shell;
}

void shell_qml_loaded(TelemetryShell *shell)
{
  QObject *root = reinterpret_cast<QObject *>(shell->view->rootObject());
  if (root) {
    link_signal(root, "2fullScreenAsked()", shell, "1onFull()", L"fullScreenAsked");
    link_signal(root, "2learnAsked()", shell, "1onLearn()", L"learnAsked");
    link_signal(root, "2toggleDemoAsked()", shell, "1onToggleDemo()", L"toggleDemoAsked");
  } else {
    ihu_log(L"[tel] QML rootObject is null");
  }
  shell->start();
}
