/*
 * Two callers of a function that does not return.
 *
 * return_one_or_panic has one path that returns 1 in eax and one path that calls panic.
 * forward_to_panic only calls panic.
 */
    .intel_syntax noprefix
    .text

    .globl return_one_or_panic
    .type return_one_or_panic, @function
return_one_or_panic:
    test edi, edi
    je .Lpanic
    mov eax, 1
    ret
.Lpanic:
    call panic
    .size return_one_or_panic, .-return_one_or_panic

    .p2align 4, 0xcc
    .globl forward_to_panic
    .type forward_to_panic, @function
forward_to_panic:
    mov rdi, rsi
    call panic
    .size forward_to_panic, .-forward_to_panic

    .p2align 4, 0xcc
    .globl panic
    .type panic, @function
panic:
    ud2
    .size panic, .-panic

    .p2align 4, 0xcc
    .globl _start
    .type _start, @function
_start:
    mov eax, 60
    xor edi, edi
    syscall
    .size _start, .-_start
