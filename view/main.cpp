/* main.cpp - Sensus Telemetry view process (SensusTelemetry.exe).
 *
 * Loads qml\main.qml with the car's own Qt 5.1, attaches the HMI shell handshake
 * (shell.cpp), and polls read-only vehicle signals from QtVictoriaIF.dll (car.c).
 */
#include "view.h"
#include "args.h"
#include "../ihu/applog.h"

void operator delete(void *) noexcept {}
void operator delete(void *, unsigned int) noexcept {}

extern "C" {
wchar_t g_base[260];
wchar_t g_data[280];
}

static QString qs(const wchar_t *s) { return QString::fromWCharArray((const ushort_t *)s, (int)ihu_wcslen(s)); }

static void on_qt_message(QtMsgType type, const QMessageLogContext &, const QString &text)
{
  ihu_log(L"[qt %d] %s", (int)type, (const wchar_t *)text.utf16());
}

extern "C" int ihu_main(void)
{
  static prog_args args;
  wchar_t dir[260], path[320];
  int n = (int)GetModuleFileNameW(0, dir, 260);
  while (n > 0 && dir[n - 1] != L'\\') n--;
  dir[n] = 0; /* "...\app\" */

  int b = n - 1;
  while (b > 0 && dir[b - 1] != L'\\') b--;
  for (int i = 0; i < b; i++) g_base[i] = dir[i];
  g_base[b] = 0;
  wsprintfW(g_data, L"%sdata\\", g_base);
  CreateDirectoryW(g_data, 0);

  wsprintfW(path, L"%sview.log", g_data);
  ihu_log_to_file(path);
  applog_start(L"\\HDD3", L"SensusTelemetry", L"view");
  ihu_log_also = applog_write;

  args_get(&args);
  ihu_log(L"[tel] Sensus Telemetry v" APP_VERSION L" starting in %s", dir);

  car_init();

  new (ihu_alloc(1024)) QGuiApplication(args.argc, args.argv, 0x050100);
  qInstallMessageHandler(on_qt_message);

  QQuickView *view = new (ihu_alloc(1024)) QQuickView(0);
  QSurfaceFormat fmt = view->window()->requestedFormat();
  fmt.setSamples(0); /* fast software/GLES2 rendering on both IHU 3.0 & 3.2 */
  view->window()->setFormat(fmt);
  reinterpret_cast<QQuickWindow *>(view)->setClearBeforeRendering(true);
  reinterpret_cast<QQuickWindow *>(view)->setColor(QColor((Qt::GlobalColor)2));

  wchar_t qdir[300];
  wsprintfW(qdir, L"%sqml", dir);
  view->engine()->addImportPath(qs(qdir));
  view->setResizeMode(QQuickView::SizeRootObjectToView);
  view->window()->resize(768, 1024);

  TelemetryShell *shell = shell_start(view);

  wsprintfW(path, L"%sqml\\main.qml", dir);
  if (!ihu_file_exists(path)) {
    ihu_log(L"[tel] missing %s", path);
    return 2;
  }
  view->setSource(QUrl::fromLocalFile(qs(path)));
  shell_qml_loaded(shell);

  int rc = QGuiApplication::exec();
  ihu_log(L"[tel] exit %d", rc);
  return rc;
}
