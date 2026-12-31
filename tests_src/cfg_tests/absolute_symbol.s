# as --64 -o absolute_symbol.o absolute_symbol.s
# ld -pie --no-dynamic-linker -e add_one -o absolute_symbol absolute_symbol.o

.set max_value, -1

.text
.globl add_one
.type add_one, @function
add_one:
    leal 1(%rdi), %eax
    ret
.size add_one, .-add_one

.section .note.GNU-stack,"",@progbits
