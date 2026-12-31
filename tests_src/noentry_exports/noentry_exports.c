/*
 * A 32-bit Windows DLL with no entry point: AddressOfEntryPoint is 0, so the
 * only ways into it are its exports. It does not opt into DEP
 * (IMAGE_DLLCHARACTERISTICS_NX_COMPAT is clear).
 *
 * build.sh links it twice. noentry_code_in_text.dll keeps the code in .text,
 * which is marked executable as usual. noentry_code_in_data.dll moves the code
 * into .data, which is not; a 32-bit process without DEP runs it anyway.
 * Both export the variable `rounds` from .data.
 */

__declspec(dllimport) unsigned long __stdcall GetTickCount(void);
__declspec(dllimport) void __stdcall Sleep(unsigned long milliseconds);

__declspec(dllexport) unsigned int rounds = 3;

__declspec(dllexport) unsigned int __cdecl checksum(const unsigned char *data, unsigned int size)
{
    unsigned int sum = 0x811c9dc5u;
    for (unsigned int i = 0; i < size; i++) {
        sum ^= data[i];
        sum *= 0x01000193u;
    }
    return sum;
}

__declspec(dllexport) unsigned long __cdecl wait_ticks(unsigned long ticks)
{
    unsigned long start = GetTickCount();
    for (unsigned int i = 0; i < rounds; i++) {
        if (GetTickCount() - start >= ticks)
            break;
        Sleep(ticks / rounds);
    }
    return GetTickCount() - start;
}
