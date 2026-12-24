// gcc -m32 -O2 -fno-pie -c -o ../../tests/i386/decompiler/switch_two_tables_one_bound.o switch_two_tables_one_bound.c
//
// One bound check on index, then a test of kind that picks between two six-entry jump tables.
//
// Each switch covers every index the bound check lets through, so the compiler emits both
// tables without a bound check of their own. The block in front of each table therefore ends
// in `kind == 3`, not in a comparison of index. The two tables share three case bodies: the
// ones returning base + 2, base + 6 and base + 30.
//
// It is a relocatable object, so it needs no C library to link against.

char *field_address(unsigned int index, char *base, unsigned short kind)
{
    if (index > 5)
        return 0;
    if (kind == 3) {
        switch (index) {
        case 0: return base + 2;
        case 1: return base + 6;
        case 2: return base + 10;
        case 3: return base + 14;
        case 4: return base + 18;
        case 5: return base + 30;
        default: __builtin_unreachable();
        }
    }
    switch (index) {
    case 0: return base + 2;
    case 1: return base + 6;
    case 2: return base + 34;
    case 3: return base + 42;
    case 4: return base + 30;
    case 5: return base + 50;
    default: __builtin_unreachable();
    }
}
