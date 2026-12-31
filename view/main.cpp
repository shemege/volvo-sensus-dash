/* main.cpp - Sensus Telemetry view process (SensusTelemetry.exe).
 *
 * Startup sequence matches SPAppstore/view/main.cpp (proven on IHU 3.0, 3.1, 3.2).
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
  wchar_t dir[260], path[320], qdir[300];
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
  ihu_log(L"[tel] Sensus Telemetry v" APP_VERSION L" starting in %s (%d args)", dir, args.argc - 1);

  wsprintfW(qdir, L"%sqml", dir);
  wsprintfW(path, L"%s\\main.qml", qdir);
  if (!ihu_file_exists(path)) {
    ihu_log(L"[tel] missing %s", path);
    return 2;
  }

  /* Match SPAppstore startup order exactly */
  qInstallMessageHandler(on_qt_message);
  new (ihu_alloc(1024)) QGuiApplication(args.argc, args.argv, 0x050100);
  QQuickView *view = new (ihu_alloc(1024)) QQuickView(0);
  ihu_log(L"[tel] Qt is up");

  view->setResizeMode(QQuickView::SizeRootObjectToView);
  {
    QSurfaceFormat f = view->window()->requestedFormat();
    f.setSamples(8);
    view->window()->setFormat(f);
    view->window()->resize(768, 1024);
    view->quickWindow()->setColor(QColor(Qt::transparent));
    view->quickWindow()->setClearBeforeRendering(true);
  }
  view->engine()->addImportPath(qs(qdir));

  car_init();
  TelemetryShell *shell = shell_start(view);

  view->setSource(QUrl::fromLocalFile(qs(path)));
  if (!view->rootObject()) {
    ihu_log(L"[tel] main.qml failed to load; falling back to Rescue.qml");
    wsprintfW(path, L"%s\\Rescue.qml", qdir);
    view->setSource(QUrl::fromLocalFile(qs(path)));
  }
  shell_qml_loaded(shell);

  ihu_log(L"[tel] entering event loop");
  int rc = QGuiApplication::exec();
  ihu_log(L"[tel] exit %d", rc);
  return rc;
}
