// gcc -O1 -fno-pie -no-pie -fno-asynchronous-unwind-tables -nostdlib -static -o load_across_call load_across_call.c
// strip load_across_call
//
// Each test function reads memory, calls a function that writes the same memory, and uses the old value after the call.

struct node {
    int value;
    struct node *next;
};

struct node g_first;
struct node g_second = {2, &g_first};
struct node g_first = {1, &g_second};
struct node *g_head = &g_first;
int g_count = 10;
int g_other;
const char *g_name = "name";
char g_buf_a[16];
char g_buf_b[16];

__attribute__((noinline)) void pop_head(void)
{
    g_head = g_head->next;
    g_count--;
}

__attribute__((noinline)) int bump_count(int delta)
{
    g_count += delta;
    return g_count;
}

__attribute__((noinline)) void copy_name(char *dst, const char *src)
{
    while ((*dst++ = *src++))
        ;
    g_name = dst;
}

__attribute__((noinline)) void fill(int *p)
{
    *p = g_count++;
}

__attribute__((noinline)) int value_before_pop(void)
{
    struct node *old = g_head;
    pop_head();
    return old->value;
}

__attribute__((noinline)) int count_delta(void)
{
    int before = g_count;
    pop_head();
    return g_count - before;
}

// The call is a part of the expression that uses the old value.
__attribute__((noinline)) int count_before_bump(int delta)
{
    int before = g_count;
    return bump_count(delta) * 3 + before;
}

__attribute__((noinline)) int bump_twice(void)
{
    int before = g_count;
    return bump_count(before) + bump_count(before);
}

__attribute__((noinline)) void copy_name_twice(void)
{
    const char *name = g_name;
    copy_name(g_buf_a, name);
    copy_name(g_buf_b, name);
}

__attribute__((noinline)) int deref_before_pop(struct node **pp)
{
    struct node *old = *pp;
    pop_head();
    return old->value + (*pp)->value;
}

// The address of the local variable is passed to the callee.
__attribute__((noinline)) int local_before_fill(void)
{
    int x;
    fill(&x);
    int before = x;
    fill(&x);
    return x - before;
}

// The value is stored to memory before the call.
__attribute__((noinline)) int result_before_bump(int delta)
{
    int result = bump_count(delta);
    g_other = result;
    pop_head();
    return result;
}

void _start(void)
{
    int r = value_before_pop() + count_delta() + count_before_bump(1) + bump_twice() + deref_before_pop(&g_head)
        + local_before_fill() + result_before_bump(2);
    copy_name_twice();
    __asm__ volatile("syscall" : : "a"(60), "D"(r));
    __builtin_unreachable();
}
