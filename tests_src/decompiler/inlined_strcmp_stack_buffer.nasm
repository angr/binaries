; nasm -fwin64 -o inlined_strcmp_stack_buffer.obj inlined_strcmp_stack_buffer.nasm && x86_64-w64-mingw32-ld --image-base 0x10000 --subsystem native --no-insert-timestamp -s -e DriverEntry -o ../../tests/x86_64/decompiler/inlined_strcmp_stack_buffer.sys inlined_strcmp_stack_buffer.obj
; x86-64 Windows: strcmp of a stack buffer against a constant string, inlined the way MSVC
; inlines it. The loop walks the constant string with rax and reads the stack buffer at
; [rax+r8], where r8 = &buf - &expected_name. The image base is 0x10000, like the image
; base of many x64 drivers, so the pointer difference is a small negative stack offset.
BITS 64
DEFAULT REL
GLOBAL DriverEntry
GLOBAL is_expected_name

SECTION .rdata
expected_name:  db "angr", 0

SECTION .text
; int is_expected_name(const struct request *req, unsigned long long flags)
; req->name is a 16-byte field at offset 8
is_expected_name:
    sub     rsp, 0x48
    mov     [rsp+0x30], rdx
    mov     rax, [rcx+8]
    mov     [rsp+0x20], rax
    mov     rax, [rcx+0x10]
    mov     [rsp+0x28], rax
    mov     byte [rsp+0x2f], 0
    lea     rax, [expected_name]
    lea     r8, [rsp+0x20]
    sub     r8, rax
.next_char:
    movzx   ecx, byte [rax]
    movzx   edx, byte [rax+r8]
    sub     ecx, edx
    jne     .done
    inc     rax
    test    edx, edx
    jne     .next_char
.done:
    xor     eax, eax
    test    ecx, ecx
    sete    al
    and     rax, [rsp+0x30]
    add     rsp, 0x48
    ret

DriverEntry:
    sub     rsp, 0x28
    mov     rcx, rdx
    mov     edx, 1
    call    is_expected_name
    add     rsp, 0x28
    ret
