/*
 * Jump tables whose index is loaded from a writable global variable.
 *
 * The initial value of each global variable is outside the range of its jump table.
 *
 * We build the i386 PE binary with the following command.
 *   i686-w64-mingw32-gcc -O2 -s -fno-tree-switch-conversion -o jumptable_data_index.exe \
 *       jumptable_data_index.c jumptable_data_index_msvc_two_level.S
 */
int g_mode = 1;
int g_count = 0;
int g_level = 1;
int g_base = 100;

void handler_a(void);
void handler_b(void);
void handler_c(void);
void handler_d(void);
void handler_e(void);
void handler_f(void);
int msvc_two_level(void);

__attribute__((noinline)) int dispatch(int argc, char **argv)
{
    /* we add extra blocks because angr treats a function with five or fewer blocks as a potential call table */
    if (argc > 3)
        g_count++;
    if (argc > 5)
        g_count += 2;
    if (argv == 0)
        g_count += 3;

    switch (g_mode) {
    case 32:
        handler_a();
        return 1;
    case 33:
        handler_b();
        return 2;
    case 34:
        handler_c();
        return 3;
    case 35:
        handler_d();
        return 4;
    case 37:
        handler_e();
        return 5;
    case 39:
        handler_f();
        return 6;
    default:
        return 0;
    }
}

__attribute__((noinline)) int dispatch_difference(int argc, char **argv)
{
    if (argc > 3)
        g_count++;
    if (argc > 5)
        g_count += 2;
    if (argv == 0)
        g_count += 3;

    /* the index is the difference of two global variables */
    switch (g_level - g_base) {
    case 0:
        handler_a();
        return 1;
    case 1:
        handler_b();
        return 2;
    case 2:
        handler_c();
        return 3;
    case 3:
        handler_d();
        return 4;
    case 5:
        handler_e();
        return 5;
    case 7:
        handler_f();
        return 6;
    default:
        return 0;
    }
}

void handler_a(void) { g_mode = 32; }
void handler_b(void) { g_mode = 33; }
void handler_c(void) { g_mode = 34; }
void handler_d(void) { g_mode = 35; }
void handler_e(void) { g_mode = 37; }
void handler_f(void) { g_mode = 39; }

int main(int argc, char **argv)
{
    return dispatch(argc, argv) + dispatch_difference(argc, argv) + msvc_two_level();
}
