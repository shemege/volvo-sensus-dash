# Extra COREDLL exports loaded at build time (verified on IHU 3.0 / 3.1 / 3.2)
@dll COREDLL.dll
BOOL MoveFileW(LPCWSTR from, LPCWSTR to);
void GetLocalTime(void *st);
void GetSystemTime(void *st);
