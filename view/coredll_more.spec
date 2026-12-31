# Extra COREDLL exports verified on both IHU 3.0 and IHU 3.2 (matches SPAppstore/ihu/coredll_store.spec)
@dll COREDLL.dll
BOOL MoveFileW(LPCWSTR from, LPCWSTR to);
void GetSystemTime(void *st);
