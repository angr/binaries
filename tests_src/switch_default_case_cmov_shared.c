/*
 * The default case of the switch in clamp_kind selects a limit with a cmov. The null check before the switch also
 * jumps to the default case.
 */
long g0, g1, g2, g3, g4;

__attribute__((noinline)) void sink(long v)
{
    g0 = v;
}

__attribute__((noinline)) long clamp_kind(unsigned int kind, long v, int wide, long *out)
{
    long limit;
    long r;

    if (out == 0)
        goto fallback;

    switch (kind) {
    case 0:
        r = g0 + *out;
        break;
    case 1:
        r = g1 - *out;
        break;
    case 2:
        r = g2 * *out;
        break;
    case 3:
        r = g3 ^ *out;
        break;
    case 4:
        r = g4 | *out;
        break;
    default:
    fallback:
        limit = wide ? 0x7fffffffffffffffL : 0x7fffffffL;
        r = v != limit;
        break;
    }
    sink(r);
    return r + 1;
}

void _start(void)
{
    long x = 0;
    clamp_kind(1, 2, 3, &x);
    for (;;) { }
}
