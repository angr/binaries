/*
 * Inlined memset and memcpy that use rep stos and rep movs.
 *
 * Build command:
 *   gcc -nostdlib -static -Wl,--build-id=none -o ../tests/x86_64/inlined_rep_stos_movs inlined_rep_stos_movs.S
 */
    .intel_syntax noprefix
    .text

    .globl _start
_start:
    mov eax, 60
    xor edi, edi
    syscall

/* void fill_bytes(char *dst, int value, size_t n) */
    .globl fill_bytes
fill_bytes:
    mov rcx, rdx
    mov eax, esi
    rep stosb
    ret

/* void fill_bytes_const(char *dst) */
    .globl fill_bytes_const
fill_bytes_const:
    xor eax, eax
    mov ecx, 0x30
    rep stosb
    ret

/* Each dword is 0x01010101. */
    .globl fill_dwords_ones
fill_dwords_ones:
    mov rcx, rsi
    mov eax, 0x01010101
    rep stosd
    ret

    .globl fill_qwords_const
fill_qwords_const:
    mov ecx, 32
    mov rax, -1
    rep stosq
    ret

/* The bytes of the dword are different. */
    .globl fill_dwords_value
fill_dwords_value:
    mov rcx, rsi
    mov eax, 0x12345678
    rep stosd
    ret

/* MSVC inlines memset(dst, 0x2a, n) like this. */
    .globl fill_dwords_and_bytes
fill_dwords_and_bytes:
    mov rdx, rsi
    mov rcx, rdx
    mov eax, 0x2a2a2a2a
    shr rcx, 2
    rep stosd
    mov rcx, rdx
    and rcx, 3
    rep stosb
    ret

/* void copy_bytes(char *dst, const char *src, size_t n) */
    .globl copy_bytes
copy_bytes:
    mov rcx, rdx
    rep movsb
    ret

    .globl copy_dwords
copy_dwords:
    mov rcx, rdx
    rep movsd
    ret

    .globl copy_qwords_const
copy_qwords_const:
    mov ecx, 12
    rep movsq
    ret

/* The direction flag is set. */
    .globl copy_bytes_backward
copy_bytes_backward:
    mov rcx, rdx
    std
    rep movsb
    cld
    ret

    .globl fill_bytes_backward
fill_bytes_backward:
    mov rcx, rdx
    mov eax, esi
    std
    rep stosb
    cld
    ret

/* char *copy_bytes_end(char *dst, const char *src, size_t n) */
    .globl copy_bytes_end
copy_bytes_end:
    mov rcx, rdx
    rep movsb
    mov byte ptr [rdi], 0
    mov rax, rsi
    ret

/* int *fill_dwords_end(int *dst, size_t n) */
    .globl fill_dwords_end
fill_dwords_end:
    mov rcx, rsi
    xor eax, eax
    rep stosd
    mov rax, rdi
    ret

/* The function returns the counter after the loop. */
    .globl fill_bytes_count
fill_bytes_count:
    mov rcx, rdx
    mov eax, esi
    rep stosb
    mov rax, rcx
    ret

/* The source is one byte after the destination. */
    .globl move_bytes_down
move_bytes_down:
    mov rcx, rsi
    lea rsi, [rdi + 1]
    rep movsb
    ret

/* The source is one byte before the destination, so the loop repeats the first byte. */
    .globl repeat_first_byte
repeat_first_byte:
    mov rcx, rsi
    lea rsi, [rdi - 1]
    rep movsb
    ret

/* The source is 64 bytes before the destination, and the loop copies 32 bytes. */
    .globl copy_bytes_apart
copy_bytes_apart:
    mov ecx, 32
    lea rsi, [rdi - 64]
    rep movsb
    ret
