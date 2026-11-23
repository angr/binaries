/*
 * get() passes a local to fill() as an out-parameter and returns it. fill()'s parameter type (unsigned int *)
 * types the local, whose stack slot is wider than the local. get_wide() does the same with an 8-byte local that
 * fill_bytes() writes through an unsigned char *, so the returned value is wider than what the pointer points to.
 *
 * x86_64-w64-mingw32-gcc -O2 -fomit-frame-pointer -shared -nostdlib -Wl,-e,DllMainCRTStartup -Wl,--no-insert-timestamp \
 *     -o returned_out_param.dll returned_out_param.c
 */

static volatile unsigned int seed = 7;

__attribute__((noipa)) void fill(unsigned int *out, unsigned int key)
{
    *out = seed * key;
}

__attribute__((noipa)) unsigned int get(unsigned int key)
{
    unsigned int value = 0;
    fill(&value, key);
    return value;
}

__attribute__((noipa)) __declspec(dllexport) int use(int a, int b)
{
    return (int)get((unsigned int)a + 5u) + a * b;
}

__attribute__((noipa)) void fill_bytes(unsigned char *out, unsigned int key)
{
    out[0] = (unsigned char)(seed * key);
}

__attribute__((noipa)) __declspec(dllexport) unsigned long long get_wide(unsigned int key)
{
    unsigned long long value = 0;
    fill_bytes((unsigned char *)&value, key);
    return value;
}

int __stdcall DllMainCRTStartup(void *module, unsigned long reason, void *reserved)
{
    (void)module;
    (void)reason;
    (void)reserved;
    return 1;
}
