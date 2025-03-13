.data
prompt:     .asciiz "Enter five positive integers: "
newline:    .byte   '\n'
space:      .byte   ' '
            .align  2
array:      .space  20
size:       .word   5


.text
            .globl  main

main:
    li      $v0,        4
    la      $a0,        prompt
    syscall

    la      $s0,        array
    lw      $t0,        size
    move    $t1,        $zero

readArray:
    beq     $t1,        $t0,        exit_readArray

    li      $v0,        5
    syscall
    sll     $t2,        $t1,        2
    add     $t2,        $s0,        $t2
    sw      $v0,        0($t2)

    addi    $t1,        $t1,        1
    j       readArray

exit_readArray:
    li      $t1,        1
    lw      $t2,        0($s0)

findMax:
    beq     $t1,        $t0,        exit_findMax

    sll     $t3,        $t1,        2
    add     $t3,        $s0,        $t3
    lw      $t3,        0($t3)

    addi    $t1,        $t1,        1

    slt     $t4,        $t2,        $t3
    beqz    $t4,        findMax

    move    $t2,        $t3
    j       findMax

exit_findMax:
    li      $v0,        1
    move    $a0,        $t2
    syscall

    li      $t1,        1
    lw      $t2,        0($s0)

findMin:
    beq     $t1,        $t0,        exit_findMin

    sll     $t3,        $t1,        2
    add     $t3,        $s0,        $t3
    lw      $t3,        0($t3)

    addi    $t1,        $t1,        1

    slt     $t4,        $t2,        $t3
    bnez    $t4,        findMin

    move    $t2,        $t3
    j       findMin

exit_findMin:
    li      $v0,        11
    lb      $a0,        space
    syscall

    li      $v0,        1
    move    $a0,        $t2
    syscall

    li      $v0,        11
    lb      $a0,        newline
    syscall

    li      $v0,        10
    syscall