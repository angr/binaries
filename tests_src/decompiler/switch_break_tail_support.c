/* Out-of-line helpers for dispatch() in switch_break_tail.c; see the build commands there. */
struct req;
volatile int sink;
int handle(int k) { return k + sink; }
int open_req(struct req *p) { return sink + (p != 0); }
int run_req(struct req *p, int k) { return k * sink + (p != 0); }
int fallback(struct req *p) { return sink - (p != 0); }
