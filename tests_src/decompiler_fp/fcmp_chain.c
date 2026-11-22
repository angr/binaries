/* One double argument tested against constants many times: two equality tests, then range tests.
   clang --target=armv7a-linux-gnueabihf -mfloat-abi=hard -mfpu=vfpv3-d16 -O1 -ffreestanding -fno-asynchronous-unwind-tables -c -o fcmp_chain_armhf.o fcmp_chain.c */

extern double on_huge(double x);
extern double on_tiny(double x);
extern double on_pos(double x, double y);
extern double on_neg(double x, double y);
extern double on_frac(double x, double y);
extern double on_two(double x, double y);

double fcmp_chain(double x, double y)
{
    if (y == 0.0)
        return 1.0;
    if (y == 1.0)
        return x;
    if (y >= 1e300)
        return on_huge(x);
    if (y <= -1e300)
        return on_tiny(x);
    if (y > 0.0) {
        if (y < 1.0)
            return on_frac(x, y);
        if (y < 2.0)
            return on_two(x, y);
        if (y > 64.0)
            return on_huge(x);
        return on_pos(x, y);
    }
    if (y > -1.0)
        return on_frac(x, -y);
    if (y > -2.0)
        return on_two(x, -y);
    if (y < -64.0)
        return on_tiny(x);
    return on_neg(x, y);
}
