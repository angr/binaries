/*
 * Fixed input for angr's Phoenix switch-end regression. In dispatch(), case 3's break is the only
 * way out of the switch, and it goes to the same `return fallback(p);` that the p->ready guard
 * reaches, so the decompiled switch has to be followed by that return.
 *
 * Build from the repository root with clang 21.1.8 and GNU ld 2.46 (x86_64-linux-gnu):
 * clang -O2 -fno-stack-protector -fcf-protection=none -fomit-frame-pointer \
 *     -c -o switch_break_tail.o \
 *     tests_src/decompiler/switch_break_tail.c
 * clang -O1 -fno-stack-protector -fcf-protection=none -fomit-frame-pointer \
 *     -c -o switch_break_tail_support.o \
 *     tests_src/decompiler/switch_break_tail_support.c
 * ld -e dispatch -o tests/x86_64/decompiler/switch_break_tail \
 *     switch_break_tail.o switch_break_tail_support.o
 *
 * The helpers live in their own translation unit so that the calls survive. This is an analysis
 * fixture, not a native executable to run.
 */
struct req { int ready, kind, mode, flags, level; };
int handle(int);
int open_req(struct req *);
int run_req(struct req *, int);
int fallback(struct req *);

int dispatch(struct req *p)
{
    int r;
    if (p->ready) {
        switch (p->kind) {
        case 0: return handle(0);
        case 1: return handle(1);
        case 2: return open_req(p);
        case 3:
            if (p->mode == 1) { if ((r = run_req(p, 1))) return r; }
            else if (p->mode == 2) { if ((r = run_req(p, 5))) return r; }
            else { if (p->flags) return 4; }
            if (p->level > 3)
                break;
            return 7;
        default: return 21;
        }
    }
    return fallback(p);
}
