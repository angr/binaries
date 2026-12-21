# gcc -nostdlib -static -o table_base_far_from_jump table_base_far_from_jump.s
#
# Each function loads the base of a 4-entry jump table into rbx, runs six conditional blocks, the code under test and
# six more conditional blocks, and then jumps through the table.
.intel_syntax noprefix
.globl _start
.text

.macro conditional_blocks
.irp n, 0, 1, 2, 3, 4, 5
    cmp esi, \n
    je 1f
    inc r9d
1:
.endr
.endm

.macro table_jump name
    cmp edi, 3
    ja \name\()_default
    mov eax, edi
    movsxd rax, dword ptr [rbx + rax*4]
    add rax, rbx
    jmp rax
\name\()_case0:
    mov eax, 0
    ret
\name\()_case1:
    mov eax, 1
    ret
\name\()_case2:
    mov eax, 2
    ret
\name\()_case3:
    mov eax, 3
    ret
\name\()_default:
    mov eax, 5
    ret
.pushsection .rodata
.p2align 2
\name\()_table:
    .long \name\()_case0 - \name\()_table
    .long \name\()_case1 - \name\()_table
    .long \name\()_case2 - \name\()_table
    .long \name\()_case3 - \name\()_table
.popsection
.endm

_start:
    mov edi, [rsp]
    xor esi, esi
    xor edx, edx
    call base_kept
    call base_exchanged
    call base_overwritten_on_one_path
    call base_reloaded_on_one_path
    call base_kept_across_call
    mov edi, eax
    mov eax, 60
    syscall
    hlt

.p2align 4
.globl base_kept
.type base_kept, @function
base_kept:
    lea rbx, [rip + base_kept_table]
    conditional_blocks
    conditional_blocks
    table_jump base_kept

.p2align 4
.globl base_exchanged
.type base_exchanged, @function
base_exchanged:
    lea rbx, [rip + base_exchanged_table]
    conditional_blocks
    xchg rbx, rdx
    conditional_blocks
    table_jump base_exchanged

.p2align 4
.globl base_overwritten_on_one_path
.type base_overwritten_on_one_path, @function
base_overwritten_on_one_path:
    lea rbx, [rip + base_overwritten_on_one_path_table]
    conditional_blocks
    test edx, edx
    je 2f
    lea rbx, [rip + base_kept_table]
2:
    conditional_blocks
    table_jump base_overwritten_on_one_path

.p2align 4
.globl base_reloaded_on_one_path
.type base_reloaded_on_one_path, @function
base_reloaded_on_one_path:
    lea rbx, [rip + base_reloaded_on_one_path_table]
    conditional_blocks
    test edx, edx
    je 2f
    lea rbx, [rip + base_reloaded_on_one_path_table]
2:
    conditional_blocks
    table_jump base_reloaded_on_one_path

.p2align 4
.globl base_kept_across_call
.type base_kept_across_call, @function
base_kept_across_call:
    lea rbx, [rip + base_kept_across_call_table]
    conditional_blocks
    call helper
    conditional_blocks
    table_jump base_kept_across_call

.p2align 4
helper:
    mov eax, 7
    ret
