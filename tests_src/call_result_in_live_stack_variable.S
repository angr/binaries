/*
 * A Windows x64 caller that reads a 24-byte object after the callee fills the object through a hidden result
 * pointer.
 *
 * copy_or_clear_record takes the hidden result pointer in rcx and returns it in rax.
 * sum_record_fields passes a stack buffer as the hidden result pointer, and reads two fields of the stack buffer
 * after the call.
 */
    .intel_syntax noprefix
    .text

    .globl start
start:
    xor eax, eax
    ret

    .p2align 4, 0xcc
    .globl copy_or_clear_record
copy_or_clear_record:
    mov rax, rcx
    test rdx, rdx
    je .Lempty
    mov r8b, [rdx]
    mov [rax], r8b
    mov r8, [rdx+8]
    mov [rax+8], r8
    mov rdx, [rdx+0x10]
    mov [rax+0x10], rdx
    ret
.Lempty:
    mov byte ptr [rax], 0
    ret

    .p2align 4, 0xcc
    .globl sum_record_fields
sum_record_fields:
    sub rsp, 0x48
    mov rdx, rcx
    lea rcx, [rsp+0x20]
    call copy_or_clear_record
    movzx eax, byte ptr [rsp+0x20]
    add rax, [rsp+0x28]
    add rsp, 0x48
    ret
