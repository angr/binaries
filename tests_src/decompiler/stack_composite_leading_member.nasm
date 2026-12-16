; nasm -felf64 -o stack_composite_leading_member.o stack_composite_leading_member.nasm && ld --build-id=none -e read_pointer_in_stack_struct -o ../../tests/x86_64/decompiler/stack_composite_leading_member stack_composite_leading_member.o
; x86-64 System V: each caller passes the address of a stack object to a callee, which makes
; the object a struct or an array, and then reads or writes the leading bytes of the object
; directly. The callees only give the stack objects their layouts.
BITS 64

%macro FUNC 1
GLOBAL %1:function
%1:
%endmacro

SECTION .text

; The object is a struct. The pointer in its leading member is dereferenced.
FUNC read_pointer_in_stack_struct
    push    rbx
    sub     rsp, 0x20
    mov     rsi, rdi
    mov     rdi, rsp
    call    init_record
    mov     rax, [rsp]
    mov     ebx, [rax+4]
    xor     esi, esi
    mov     rdi, rsp
    call    init_record
    mov     eax, ebx
    add     rsp, 0x20
    pop     rbx
    ret

; The object is an array of 8-byte elements. The pointer in its leading element is dereferenced.
FUNC read_pointer_in_stack_array
    sub     rsp, 0x28
    mov     rdi, rsp
    call    sum_elements
    mov     rax, [rsp]
    mov     eax, [rax+4]
    add     rsp, 0x28
    ret

; The object is an array of 8-byte elements. Its leading element is written.
FUNC write_stack_array_element
    push    rbx
    sub     rsp, 0x20
    mov     rbx, rdi
    mov     rdi, rsp
    call    sum_elements
    mov     [rsp], rbx
    mov     rdi, rsp
    call    sum_elements
    add     rsp, 0x20
    pop     rbx
    ret

; The object is an array of two 4-byte elements. All 8 bytes are read at once and returned.
FUNC read_whole_stack_array
    push    rbx
    sub     rsp, 0x10
    mov     rbx, rdi
    lea     rdi, [rsp+8]
    call    init_int_pair
    mov     rax, [rsp+8]
    mov     [rsp+8], rbx
    mov     rbx, rax
    lea     rdi, [rsp+8]
    call    init_int_pair
    mov     rax, rbx
    add     rsp, 0x10
    pop     rbx
    ret

; The object is an array of two 4-byte elements. All 8 bytes are zeroed at once.
FUNC zero_whole_stack_array
    push    rbx
    sub     rsp, 0x10
    lea     rdi, [rsp+8]
    call    init_int_pair
    mov     qword [rsp+8], 0
    lea     rdi, [rsp+8]
    call    init_int_pair
    add     rsp, 0x10
    pop     rbx
    ret

; The object is a struct. Its 8-byte leading member is zeroed.
FUNC zero_stack_struct_member
    sub     rsp, 0x28
    mov     rsi, rdi
    mov     rdi, rsp
    call    init_record
    mov     qword [rsp], 0
    xor     esi, esi
    mov     rdi, rsp
    call    init_record
    add     rsp, 0x28
    ret

; The object is a struct. The lowest byte of its 8-byte leading member is zeroed.
FUNC zero_stack_struct_byte
    sub     rsp, 0x28
    mov     rsi, rdi
    mov     rdi, rsp
    call    init_record
    mov     byte [rsp], 0
    xor     esi, esi
    mov     rdi, rsp
    call    init_record
    add     rsp, 0x28
    ret

; The object is a struct with two 4-byte leading members. An 8-byte register is stored over both.
FUNC write_two_stack_struct_members
    push    rbx
    sub     rsp, 0x20
    mov     rbx, rdi
    mov     rdi, rsp
    call    init_wide_record
    mov     [rsp], rbx
    mov     rdi, rsp
    call    init_wide_record
    add     rsp, 0x20
    pop     rbx
    ret

; The object is a struct with 16 bytes of leading padding. The leading 8 bytes are read, and so
; are the leading 4 bytes.
FUNC read_stack_struct_padding
    push    rbx
    push    rbp
    sub     rsp, 0x28
    mov     rdi, rsp
    call    init_record_tail
    mov     rbx, [rsp]
    mov     ebp, [rsp]
    mov     rdi, rsp
    call    init_record_tail
    mov     edi, ebp
    call    add_one
    add     rax, rbx
    add     rsp, 0x28
    pop     rbp
    pop     rbx
    ret

; The object is a struct with 2 bytes of leading padding. The byte at offset 2 is taken from a
; 4-byte read of the leading bytes.
FUNC read_byte_past_stack_struct_padding
    push    rbx
    sub     rsp, 0x20
    mov     rdi, rsp
    call    init_padded_record
    mov     ebx, [rsp]
    shr     ebx, 16
    mov     rdi, rsp
    call    init_padded_record
    movzx   eax, bl
    add     rsp, 0x20
    pop     rbx
    ret

; struct { unsigned long long; unsigned int; char; }
FUNC init_record
    mov     [rdi], rsi
    mov     dword [rdi+8], 1
    mov     byte [rdi+0xc], 2
    ret

; unsigned long long [4]
FUNC sum_elements
    mov     rax, [rdi+8]
    add     rax, [rdi+0x18]
    ret

; unsigned int [2]
FUNC init_int_pair
    mov     dword [rdi], 1
    mov     dword [rdi+4], 2
    ret

; struct { unsigned int; unsigned int; unsigned long long; char; }
FUNC init_wide_record
    mov     dword [rdi], 1
    mov     dword [rdi+4], 2
    mov     qword [rdi+8], 3
    mov     byte [rdi+0x10], 4
    ret

; struct { char padding[16]; unsigned int; char; }
FUNC init_record_tail
    mov     dword [rdi+0x10], 1
    mov     byte [rdi+0x14], 2
    ret

; struct { char padding[2]; char; unsigned int; }
FUNC init_padded_record
    mov     byte [rdi+2], 1
    mov     dword [rdi+4], 2
    ret

FUNC add_one
    lea     eax, [rdi+1]
    ret
