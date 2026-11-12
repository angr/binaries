// Test binary for angr's decompiler: an int is sign-extended and then a constant that needs 64 bits is added to it.
//
// Built with gcc 15.3.0:
//   gcc -O2 -fno-pie -no-pie -o widened_int_plus_wide_constant widened_int_plus_wide_constant.c
//
// set_block() compiles to movsxd, movabs 0x100000000, add, and a 64-bit store. The stored value is the 64-bit sum: a
// decompilation that narrows the add to 32 bits, or casts the sum to int, drops the 2^32 term.

#define API __attribute__((noipa))

struct extent {
    long long block;
    int count;
};

API void set_block(struct extent *e, int first) {
    e->block = (long long)first + 0x100000000LL;
    e->count = first;
}

API long long extent_end(const struct extent *e) {
    return e->block + e->count;
}

int main(int argc, char **argv) {
    struct extent e;
    (void)argv;
    set_block(&e, argc);
    return (int)(extent_end(&e) >> 32);
}
