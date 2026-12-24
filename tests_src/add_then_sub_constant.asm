; Functions that add a constant to a value and subtract a constant from the sum, like obfuscated code does.
bits 64
section .text
global _start, add_then_sub, load_const_plus_pointer, store_const_plus_pointer, load_const_plus_pointer_unequal

_start:
    xor edi, edi
    mov eax, 60
    syscall

; (x + C) - C
add_then_sub:
    lea rax, [rdi + 0x33a34e89]
    sub rax, 0x33a34e89
    ret

; *((C + *p) - C)
load_const_plus_pointer:
    mov rcx, 0x33a34e89
    add rcx, [rdi]
    mov eax, [rcx - 0x33a34e89]
    ret

; *((C + *p) - C) = v
store_const_plus_pointer:
    mov rcx, 0x33a34e89
    add rcx, [rdi]
    mov [rcx - 0x33a34e89], esi
    ret

; *((5 + *p) - 12)
load_const_plus_pointer_unequal:
    mov rcx, 5
    add rcx, [rdi]
    movzx eax, byte [rcx - 12]
    ret
