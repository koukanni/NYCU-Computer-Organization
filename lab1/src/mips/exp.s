.data
prompt1:    .asciiz "Enter base (positive integers): "
prompt2:    .asciiz "Enter exponent (positive integers): "
newline:    .byte   '\n'

.text
            .globl  main

main:
    li      $v0,    4
    la      $a0,    prompt1
    syscall

    li      $v0,    5
    syscall
    move    $t0,    $v0

    li      $v0,    4
    la      $a0,    prompt2
    syscall

    li      $v0,    5
    syscall

    move    $a1,    $v0
    move    $a0,    $t0

    jal     power

    move    $a0,    $v0
    li      $v0,    1
    syscall

    li      $v0,    11
    lb      $a0,    newline
    syscall

    li      $v0,    10
    syscall

.text
power:
    addi    $sp,    $sp,        -4
    sw      $ra,    0($sp)

    bnez    $a1,    recursion

    li      $v0,    1

    addi    $sp,    $sp,        4
    jr      $ra

recursion:
    addi    $a1,    $a1,        -1

    jal     power

    lw      $ra,    0($sp)
    addi    $sp,    $sp,        4

    mul     $v0,    $v0,        $a0

    jr      $ra