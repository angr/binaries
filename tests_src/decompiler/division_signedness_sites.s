// gcc -nostdlib -static -o ../../tests/x86_64/decompiler/division_signedness_sites division_signedness_sites.s
// x86-64: signed divisions that the decompiler used to print as unsigned divisions.

    .intel_syntax noprefix
    .text

    .globl _start
    .type _start, @function
_start:
    ret
    .size _start, .-_start

    .globl sink
    .type sink, @function
sink:
    ret
    .size sink, .-sink

// a signed division inside the condition of a loop
    .globl sdiv_in_condition
    .type sdiv_in_condition, @function
sdiv_in_condition:
    push rbx
    push r12
    push r13
    mov r12d, edi
    mov r13d, esi
    xor ebx, ebx
.Lcheck:
    mov eax, r12d
    cdq
    idiv r13d
    cmp ebx, eax
    jge .Ldone
    call sink
    add ebx, 1
    jmp .Lcheck
.Ldone:
    mov eax, ebx
    pop r13
    pop r12
    pop rbx
    ret
    .size sdiv_in_condition, .-sdiv_in_condition

// the divisor is still in edi when sink is called
    .globl sdiv_global_divisor
    .type sdiv_global_divisor, @function
sdiv_global_divisor:
    push rbx
    mov eax, edi
    mov edi, dword ptr [rip + divisor]
    cdq
    idiv edi
    mov ebx, eax
    call sink
    mov eax, ebx
    pop rbx
    ret
    .size sdiv_global_divisor, .-sdiv_global_divisor

    .data
    .globl divisor
    .type divisor, @object
divisor:
    .long 7
    .size divisor, 4

    .section .note.GNU-stack,"",@progbits
