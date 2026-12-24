; Three jump tables whose dispatch blocks have two predecessors each.
;
; The blocks .head_inc and .head_dec both end with `cmp eax, 3` and branch to the dispatch block .switch_a or to
; the dispatch block .switch_b, so the two switches share their heads. The dispatch block .switch_c has its own
; two heads, .head_inc_c and .head_dec_c.

bits 32

section .text

global _start
global switch_cases_sharing_heads:function (switch_cases_sharing_heads.end - switch_cases_sharing_heads)

_start:
    push 0
    push 0
    push 0
    push 0
    push 0
    push 0
    call switch_cases_sharing_heads
    mov ebx, eax
    mov eax, 1
    int 0x80

align 16
switch_cases_sharing_heads:
    cmp dword [esp + 0x10], 0
    jne .other
    mov eax, [esp + 4]
    mov ecx, [esp + 8]
    and ecx, 3
    cmp dword [esp + 0xc], 0
    jne .head_dec
.head_inc:
    add eax, 1
    cmp eax, 3
    jbe .switch_a
.switch_b:
    jmp [ecx * 4 + table_b]
.head_dec:
    sub eax, 1
    cmp eax, 3
    ja .switch_b
.switch_a:
    jmp [eax * 4 + table_a]
.other:
    mov edx, [esp + 0x14]
    cmp dword [esp + 0x18], 0
    jne .head_dec_c
.head_inc_c:
    add edx, 1
    cmp edx, 3
    jbe .switch_c
.default:
    mov eax, 99
    ret
.head_dec_c:
    sub edx, 1
    cmp edx, 3
    ja .default
.switch_c:
    jmp [edx * 4 + table_c]
.a0:
    mov eax, 10
    ret
.a1:
    mov eax, 11
    ret
.a2:
    mov eax, 12
    ret
.a3:
    mov eax, 13
    ret
.c0:
    mov eax, 30
    ret
.c1:
    mov eax, 31
    ret
.c2:
    mov eax, 32
    ret
.c3:
    mov eax, 33
    ret
.b0:
    mov eax, 20
    ret
.b1:
    mov eax, 21
    ret
.b2:
    mov eax, 22
    ret
.b3:
    mov eax, 23
    ret
.end:

section .rodata

align 4
table_a:
    dd switch_cases_sharing_heads.a0, switch_cases_sharing_heads.a1
    dd switch_cases_sharing_heads.a2, switch_cases_sharing_heads.a3
table_b:
    dd switch_cases_sharing_heads.b0, switch_cases_sharing_heads.b1
    dd switch_cases_sharing_heads.b2, switch_cases_sharing_heads.b3
table_c:
    dd switch_cases_sharing_heads.c0, switch_cases_sharing_heads.c1
    dd switch_cases_sharing_heads.c2, switch_cases_sharing_heads.c3
