/*
 * Handlers reached only through a table of function pointers, dispatched with a tail call from one function.
 *
 * Only dispatch() jumps through the table (`return table[byte](d)`); the handlers return without dispatching again.
 * Every jump to a handler then comes from dispatch(), so a handler looks like a cold part of dispatch() that is
 * reached through a switch. Built without PIE, the table is not relocated, so only .eh_frame tells that the handlers
 * are functions.
 */
#include <stddef.h>

struct decoder {
    const unsigned char *buf;
    size_t len;
    size_t pos;
    unsigned flags;
};

typedef int (*handler_t)(struct decoder *d);

static int op_done(struct decoder *d) __attribute__((noinline));
static int op_lock(struct decoder *d) __attribute__((noinline));
static int op_rep(struct decoder *d) __attribute__((noinline));
static int op_seg(struct decoder *d) __attribute__((noinline));
static int op_size(struct decoder *d) __attribute__((noinline));
static int op_rex(struct decoder *d) __attribute__((noinline));
static int op_bad(struct decoder *d) __attribute__((noinline));
static int op_vex(struct decoder *d) __attribute__((noinline));

static handler_t const table[8] = { op_done, op_lock, op_rep, op_seg, op_size, op_rex, op_bad, op_vex };

static int op_done(struct decoder *d) { return (int)(d->pos + d->flags); }
static int op_lock(struct decoder *d) { d->flags |= 1; return (int)d->flags; }
static int op_rep(struct decoder *d) { d->flags ^= 2; return (int)(d->flags + d->pos); }
static int op_seg(struct decoder *d) { d->flags = (d->flags & ~0xf0u) | ((unsigned)d->buf[d->pos - 1] << 4); return 3; }
static int op_size(struct decoder *d) { d->flags ^= 0x100; return (int)d->len; }
static int op_rex(struct decoder *d) { if (d->flags & 0x200) return -2; d->flags |= 0x200; return 5; }
static int op_bad(struct decoder *d) { return -3 - (int)d->pos; }
static int op_vex(struct decoder *d) { if (d->len - d->pos < 2) return -4; d->pos += 2; return (int)(d->flags | 0x400); }

int dispatch(struct decoder *d) __attribute__((noinline));

int dispatch(struct decoder *d)
{
    if (d->pos >= d->len)
        return -1;
    return table[d->buf[d->pos++] & 7](d);
}

int main(int argc, char **argv)
{
    struct decoder d = { (const unsigned char *)argv[0], (size_t)argc, 0, 0 };
    return dispatch(&d);
}
