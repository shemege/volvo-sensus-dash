#pragma once
#include <ihu/ihu.h>
#include "util.h"
#ifdef __cplusplus
#include "qt_min.h"
#endif

#ifndef APP_NAME
#define APP_NAME "Telemetry"
#endif
#ifndef APP_VERSION
#define APP_VERSION "1.0.0"
#endif

#ifdef __cplusplus
extern "C" {
#endif
extern wchar_t g_base[260];   /* "\HDD3\Qt\0x000000D7\" */
extern wchar_t g_data[280];   /* "\HDD3\Qt\0x000000D7\data\" */
#ifdef __cplusplus
}
#endif

/* ---- car.c: read-only Volvo Sensus vehicle signals ---- */
#ifdef __cplusplus
extern "C" {
#endif

void car_init(void);
void car_beat(void);          /* call once per second on UI thread */
void car_learn_shut(void);    /* save current doors/windows/roof/tyre bytes as baseline */
void car_set_demo(int on);    /* persist demo mode preference */
int  car_get_demo(void);

extern char car_says[260];    /* space-separated telemetry packet for QML */
extern char gps_says[96];     /* "ok lat lon sats speed_kmh" */
extern char clock_text[16];   /* "HH:MM" */
extern char diag_text[260];   /* human-readable diagnostic summary of DLLs & raw hex */

#ifdef __cplusplus
}
#endif

/* ---- shell.cpp: HMI widget-state handshake + QML bridge ---- */
#ifdef __cplusplus
inline void *operator new(unsigned int, void *p) noexcept { return p; }
extern const QMetaObject *const qobject_meta_import __asm__("__imp_?staticMetaObject@QObject@@2UQMetaObject@@B");
class TelemetryShell;
TelemetryShell *shell_start(QQuickView *view);
void shell_qml_loaded(TelemetryShell *shell);
#endif
