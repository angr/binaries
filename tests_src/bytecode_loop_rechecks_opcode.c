/*
 * A small bytecode interpreter with one accumulator and a stack of 16 values. run() dispatches on each opcode byte
 * through a jump table. gcc -Os checks the opcode against the table before it sets up the stack frame and again at the
 * bottom of the loop, before it jumps back to the dispatch, so the jump table has two heads. From either check an
 * opcode past the table returns -1; opcode 0 returns the accumulator.
 */
#include <stdio.h>
#include <stdlib.h>

__attribute__((noipa)) long run(const unsigned char *pc, long acc)
{
    long stack[16];
    unsigned sp = 0;

    for (;;) {
        switch (*pc++) {
        case 0: return acc;
        case 1: acc += *pc++; break;
        case 2: acc -= *pc++; break;
        case 3: acc *= *pc++; break;
        case 4: acc ^= 0x1234; break;
        case 5: acc = -acc; break;
        case 6: acc <<= 2; break;
        case 7: acc >>= 1; break;
        case 8: acc %= 97; break;
        case 9: pc += acc ? 1 : *pc; break;
        case 10: acc++; break;
        case 11: acc--; break;
        case 12: stack[sp++ & 15] = acc; break;
        case 13: acc = stack[--sp & 15]; break;
        default: return -1;
        }
    }
}

int main(int argc, char **argv)
{
    static const unsigned char add_mul[] = {1, 5, 3, 7, 10, 0};        /* (0 + 5) * 7 + 1 = 36 */
    static const unsigned char flip[] = {4, 5, 8, 11, 0};              /* -(3 ^ 0x1234) % 97 - 1 */
    static const unsigned char skip[] = {9, 2, 1, 50, 6, 0};           /* acc is 0: jumps by 2 onto 50, past the table: -1 */
    static const unsigned char bad[] = {1, 1, 0xff};                    /* opcode 0xff is past the table */
    static const unsigned char save[] = {1, 4, 12, 3, 9, 13, 0};       /* push 4, * 9, pop: 4 */
    long start = argc > 1 ? strtol(argv[1], NULL, 0) : 0;
    printf("%ld %ld %ld %ld %ld\n", run(add_mul, start), run(flip, start + 3), run(skip, start), run(bad, start),
           run(save, start));
    return 0;
}
