/* Scale a price by a factor when bit 0 of a flag word is set.
 * masked_scale does it with an AVX-512 masked scalar multiply (opmask from the flag word);
 * branch_scale does the same with an ordinary branch. */
#include <immintrin.h>

float masked_scale(unsigned flags, float price, float factor)
{
    __m128 p = _mm_set_ss(price);
    return _mm_cvtss_f32(_mm_mask_mul_ss(p, (__mmask8)flags, p, _mm_set_ss(factor)));
}

float branch_scale(unsigned flags, float price, float factor)
{
    return (flags & 1) ? price * factor : price;
}
