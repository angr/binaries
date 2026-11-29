/*
 * An MSVC-style two-level jump table whose index is a 16-bit field of a writable global record.
 * The byte index table and the address table are both in the code section.
 *
 * This file is assembled together with jumptable_data_index.c.
 *
 * The dispatch code has the following shape.
 *
 *   mov   byte ptr [esi+0x41], 1
 *   movsx eax, word ptr [esi+0xd]
 *   lea   ebp, [eax-0x20]
 *   cmp   ebp, 0x9d
 *   ja    default
 *   xor   edx, edx
 *   mov   dl, idx_table[ebp]
 *   jmp   jmp_table[edx*4]
 */
    .intel_syntax noprefix
    .text
    .globl _msvc_two_level
_msvc_two_level:
    push ebp
    push esi
    mov esi, OFFSET _g_rec
    cmp byte ptr [esi], 1
    jne .Ldefault
    cmp byte ptr [esi+1], 0
    je .Lskip1
    inc byte ptr [esi+2]
.Lskip1:
    cmp byte ptr [esi+3], 0
    je .Lskip2
    inc byte ptr [esi+4]
.Lskip2:
    mov byte ptr [esi+0x41], 1
    movsx eax, word ptr [esi+13]
    lea ebp, [eax-0x20]
    cmp ebp, 0x9d
    ja .Ldefault
    xor edx, edx
    mov dl, byte ptr [.Lidx_table+ebp]
    jmp dword ptr [.Ljmp_table+edx*4]
.Lcase0:
    mov eax, 0x12c
    jmp .Lout
.Lcase1:
    mov eax, 0x1f4
    jmp .Lout
.Lcase2:
    mov eax, 0x186a0
    jmp .Lout
.Ldefault:
    mov eax, 0xc8
.Lout:
    pop esi
    pop ebp
    ret
    .align 4
.Ljmp_table:
    .long .Lcase0, .Lcase1, .Lcase2, .Ldefault
.Lidx_table:
    .byte 0, 3, 3, 1, 3, 3, 2, 3, 3, 3, 1
    .fill 0x9e - 11, 1, 3

    .data
    .globl _g_rec
_g_rec:
    .byte 1, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0
    .short 0x100
    .fill 0x50, 1, 0
