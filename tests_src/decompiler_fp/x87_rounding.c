long double rounding_error(long double x)
{
    return x - (double)x;
}

long double spilled_rounding_error(long double x)
{
    volatile long double spill = x;
    long double value = spill;
    return value - (double)value;
}

void split_rounding(long double x, long double *error, double *out)
{
    volatile long double spill = x;
    long double value = spill;
    volatile double copy = (double)value;
    *error = value - copy;
    *out = copy;
}
