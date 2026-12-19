.intel_syntax noprefix
.globl _start
.text
_start:
    mov rdi, [rsp]
    call dispatch
    mov edi, eax
    mov eax, 60
    syscall
    hlt
.p2align 4
dispatch:
    cmp edi, 4999
    ja .Ldef
    mov eax, edi
    jmp [rax*8 + table]
.Ldef:
    mov eax, -1
    ret
case0:
    mov eax, 10
    ret
case1:
    mov eax, 11
    ret
case2:
    mov eax, 12
    ret
case3:
    mov eax, 13
    ret
.section .rodata
.p2align 3
table:
.rept 1250
    .quad case0, case1, case2, case3
.endr
