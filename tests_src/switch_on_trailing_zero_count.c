/*
 * Each switch below indexes its jump table with the trailing-zero count of a value that has just been checked to have
 * exactly one bit set. The count is computed in the block that ends in the indirect jump, and nothing compares it with
 * the table size: the compiler knows from the check that a byte gives 0 to 7 and a 16-bit word gives 0 to 15.
 */
#include <stdio.h>
#include <stdlib.h>

static volatile unsigned sink;

/* the caller zero-extends the byte, so the count is taken of the argument register itself */
__attribute__((noinline)) static void permission(unsigned char bit)
{
    if (__builtin_popcount(bit) != 1) {
        puts("not a single permission");
        return;
    }
    switch (__builtin_ctz(bit)) {
    case 0: puts("read"); break;
    case 1: printf("write %u\n", sink); break;
    case 2: sink += 3; break;
    case 3: putchar('x'); break;
    case 4: sink ^= 0x55; break;
    case 5: fputs("append\n", stderr); break;
    case 6: sink = sink * 7 + 1; break;
    case 7: abort();
    default: __builtin_unreachable();
    }
}

/* the byte is cut out of a wider argument, so the count is taken of a zero-extended register */
__attribute__((noinline)) static void level(unsigned value)
{
    unsigned char bit = (unsigned char)value;

    if (__builtin_popcount(bit) != 1) {
        puts("not a single level");
        return;
    }
    switch (__builtin_ctz(bit)) {
    case 0: puts("trace"); break;
    case 1: printf("debug %u\n", sink); break;
    case 2: sink += 5; break;
    case 3: putchar('i'); break;
    case 4: sink ^= 0x33; break;
    case 5: fputs("error\n", stderr); break;
    case 6: sink = sink * 3 + 4; break;
    case 7: exit(7);
    default: __builtin_unreachable();
    }
}

__attribute__((noinline)) static void channel(unsigned value)
{
    unsigned short bit = (unsigned short)value;

    if (__builtin_popcount(bit) != 1) {
        puts("not a single channel");
        return;
    }
    switch (__builtin_ctz(bit)) {
    case 0: puts("left"); break;
    case 1: printf("right %u\n", sink); break;
    case 2: sink += 11; break;
    case 3: putchar('c'); break;
    case 4: sink ^= 0xaa; break;
    case 5: fputs("sub\n", stderr); break;
    case 6: sink = sink * 5 + 2; break;
    case 7: sink >>= 1; break;
    case 8: puts("rear left"); break;
    case 9: printf("rear right %u\n", sink + 1); break;
    case 10: sink -= 9; break;
    case 11: putchar('t'); break;
    case 12: sink |= 0x100; break;
    case 13: fputs("height\n", stderr); break;
    case 14: sink = ~sink; break;
    case 15: exit(15);
    default: __builtin_unreachable();
    }
}

int main(int argc, char **argv)
{
    for (int i = 1; i < argc; i++) {
        unsigned long v = strtoul(argv[i], NULL, 0);
        permission((unsigned char)v);
        level((unsigned)(v >> 8));
        channel((unsigned)(v >> 16));
    }
    return (int)(sink & 1);
}
