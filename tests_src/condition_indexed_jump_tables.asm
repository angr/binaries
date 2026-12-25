; Two-entry jump tables whose indices are not bounded by a comparison.
;
; The function condition_indexed_dispatch indexes a two-entry jump table with a setne result, then indexes a
; four-entry jump table with a bounds-checked argument.
; The function remainder_indexed_loop has a loop whose last block indexes a two-entry jump table with a remainder.
; The two jump table entries are the block after the loop and the first block of the loop.

bits 32

section .text

global _start
global condition_indexed_dispatch:function (condition_indexed_dispatch.end - condition_indexed_dispatch)
global remainder_indexed_loop:function (remainder_indexed_loop.end - remainder_indexed_loop)
global next_state:function (next_state.end - next_state)

_start:
    push 2
    push 7
    call condition_indexed_dispatch
    add esp, 8
    push eax
    call remainder_indexed_loop
    add esp, 4
    mov ebx, eax
    mov eax, 1
    int 0x80

align 16
condition_indexed_dispatch:
    mov eax, [esp + 4]
    mov edx, [esp + 8]
    xor ecx, ecx
    cmp eax, edx
    setne cl
    jmp [ecx * 4 + condition_table]
.equal:
    mov eax, 100
    ret
.not_equal:
    cmp edx, 3
    ja .default
    jmp [edx * 4 + switch_table]
.case_0:
    add eax, 10
    ret
.case_1:
    lea eax, [eax + eax * 2]
    ret
.case_2:
    neg eax
    ret
.case_3:
    shr eax, 4
    ret
.default:
    xor eax, eax
    ret
.end:

align 16
remainder_indexed_loop:
    push ebx
    mov ebx, [esp + 8]
.head:
    push ebx
    call next_state
    add esp, 4
    mov ebx, eax
    xor edx, edx
    mov ecx, 2
    div ecx
    jmp [edx * 4 + remainder_table]
.leave:
    mov eax, ebx
    pop ebx
    ret
.end:

align 16
next_state:
    mov eax, [esp + 4]
    imul eax, eax, 1103515245
    add eax, 12345
    shr eax, 3
    ret
.end:

section .rodata

align 4
condition_table:
    dd condition_indexed_dispatch.equal, condition_indexed_dispatch.not_equal
switch_table:
    dd condition_indexed_dispatch.case_0, condition_indexed_dispatch.case_1
    dd condition_indexed_dispatch.case_2, condition_indexed_dispatch.case_3
remainder_table:
    dd remainder_indexed_loop.leave, remainder_indexed_loop.head
