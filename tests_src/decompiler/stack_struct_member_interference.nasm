; nasm -felf64 -o stack_struct_member_interference.o stack_struct_member_interference.nasm && ld --build-id=none -e reload_member_before_overwrite -o ../../tests/x86_64/decompiler/stack_struct_member_interference stack_struct_member_interference.o
; x86-64 System V: the caller keeps a struct of two 8-byte members on the stack and passes the
; address of the struct to a callee. The caller loads the first member into a register and then
; overwrites the member in the stack slot before it uses the register.
BITS 64

%macro FUNC 1
GLOBAL %1:function
%1:
%endmacro

SECTION .text

; The old value of the first member is the argument of consume_value. The new value of the
; first member is only seen by the second call of add_members.
FUNC reload_member_before_overwrite
    push    rbp
    push    rbx
    mov     rbx, rsi
    add     rbx, 1
    sub     rsp, 0x18
    mov     rbp, rsp
    mov     [rsp], rdi
    mov     rdi, rbp
    mov     [rsp+8], rsi
    call    add_members
    mov     rdi, [rsp]
    mov     [rsp], rbx
    call    consume_value
    mov     rdi, rbp
    call    add_members
    mov     rax, [rsp+8]
    add     rsp, 0x18
    pop     rbx
    pop     rbp
    ret

ALIGN 16
FUNC add_members
    mov     rax, [rdi]
    add     rax, [rdi+8]
    mov     [rdi+8], rax
    ret

ALIGN 16
FUNC consume_value
    mov     [rel sink], rdi
    ret

SECTION .bss

sink:
    resq    1
