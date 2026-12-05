/*
 * A jump table entry that points at the cold part of another function.
 *
 * Built as three translation units (see shared_cold_label.build.sh), linked in this order:
 * - FRAME_UNIT: frame_context() indexes bound[22] before its switch, so GCC takes case 22 as unreachable. It still
 *   writes a table entry for it, pointing at an empty label at the end of its cold section (frame_context.cold).
 * - RESTACK_UNIT: restack() has a cold part (restack.cold) that calls bad_detail() and jumps back to its epilogue.
 * - main.
 * The linker puts the second cold section right after the first one, so case 22 of frame_context's table is the
 * address of restack.cold, a part of restack() that frame_context() never reaches.
 */

struct node { int a, b; struct node *next; };
struct win { int kind; int layer; int above; };

#if defined(FRAME_UNIT)

extern struct node *bound[22];

int frame_context(unsigned context, int a, int b)
{
    unsigned x = context;
again:
    for (struct node *n = bound[x]; n; n = n->next)
        if (n->a == a && n->b == b)
            return x;
    switch (x) {
    case 0: case 1: case 3: case 4: case 5: case 12: case 13: case 20: case 21:
        return 0;
    case 2: x = 1; goto again;
    case 6: case 7: case 11: if (x == 11) return 0; x = 11; goto again;
    case 8: case 9: case 10: case 14: case 15: case 16: case 17: case 18: case 19: x = 4; goto again;
    case 22: __builtin_unreachable();
    }
    return 0;
}

#elif defined(RESTACK_UNIT)

extern void note(const char *msg, struct win *w);
extern int occludes(struct win *w, struct win *s);
__attribute__((cold)) extern void bad_detail(unsigned detail);

int restack(struct win *w, struct win *s, unsigned detail)
{
    if (s && s->kind == 2 && s->layer != w->layer)
        return 0;
    switch (detail) {
    case 0: note("above", w); return occludes(w, s) ? 1 : 0;
    case 1: note("below", w); return occludes(s, w) ? 2 : 0;
    case 2: return w->above ? 3 : 0;
    case 3: return s && s->above ? 4 : 0;
    case 4: return occludes(w, s) + occludes(s, w);
    default: bad_detail(detail); return 0;
    }
}

#else

#include <stdio.h>
#include <stdlib.h>

struct node *bound[22];
int frame_context(unsigned context, int a, int b);
int restack(struct win *w, struct win *s, unsigned detail);

void note(const char *msg, struct win *w) { printf("%s %d\n", msg, w->layer); }
int occludes(struct win *w, struct win *s) { return s && w->layer > s->layer; }
void bad_detail(unsigned detail) { fprintf(stderr, "bad detail %u\n", detail); }

int main(int argc, char **argv)
{
    struct win w = {1, argc, 0}, s = {2, 1, 1};
    unsigned n = argc > 1 ? (unsigned)atoi(argv[1]) : 0;
    return frame_context(n % 22, argc, 0) + restack(&w, &s, n);
}

#endif
