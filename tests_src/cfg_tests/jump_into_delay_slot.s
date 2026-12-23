# zig cc -target mips-linux-musleabi -nostdlib -static -g0 -Wl,--build-id=none -o jump_into_delay_slot jump_into_delay_slot.s
.set noreorder
.set noat
.text

.globl __start
.type __start, @function
.ent __start
__start:
    jal     conditional_branch
    move    $a0, $zero
    jal     shared_return
    move    $a1, $zero
    move    $a0, $v0
    li      $v0, 4001
    syscall
.end __start
.size __start, .-__start

# The delay slot of the beqz is the target of the jump in .Lzero.
# Returns 0x113 when a0 is 0, and 0x12 otherwise.
.globl conditional_branch
.type conditional_branch, @function
.ent conditional_branch
conditional_branch:
    li      $v0, 1
    beqz    $a0, .Lzero
.Lslot:
    addiu   $v0, $v0, 1
    addiu   $v0, $v0, 0x10
    jr      $ra
    nop
.Lzero:
    addiu   $v0, $v0, 0x100
    b       .Lslot
    nop
.end conditional_branch
.size conditional_branch, .-conditional_branch

# The jr and its delay slot are both jump targets.
# The jump to the delay slot continues in after_shared_return.
.globl shared_return
.type shared_return, @function
.ent shared_return
shared_return:
    beqz    $a0, .Lreturn_slot
    li      $v0, 1
    beqz    $a1, .Lreturn
    nop
    addiu   $v0, $v0, 0x10
.Lreturn:
    jr      $ra
.Lreturn_slot:
    addiu   $v0, $v0, 0x100
.end shared_return
.size shared_return, .-shared_return

.globl after_shared_return
.type after_shared_return, @function
.ent after_shared_return
after_shared_return:
    jr      $ra
    addiu   $v0, $v0, 0x1000
.end after_shared_return
.size after_shared_return, .-after_shared_return
