.data
prompt1:    .asciiz "Please enter the first number: "
prompt2:    .asciiz "Please enter the second number: "
space:      .byte   ' '
newline:    .byte   '\n'


.text
            .globl  main

main:
    li      $v0,    4
    la      $a0,    prompt1
    syscall

    li      $v0,    5
    syscall
    move    $t1,    $v0

    li      $v0,    4
    la      $a0,    prompt2
    syscall

    li      $v0,    5
    syscall
    move    $t2,    $v0

    move    $t3,    $t1
    move    $t4,    $t2

gcd:
    beqz    $t2,    exit_gcd

    rem     $t0,    $t1,        $t2
    move    $t1,    $t2
    move    $t2,    $t0

    j       gcd

exit_gcd:
    li      $v0,    1
    move    $a0,    $t1
    syscall

    li      $v0,    11
    lb      $a0,    space
    syscall

    div     $t3,    $t3,        $t1
    mul     $t3,    $t3,        $t4

    li      $v0,    1
    move    $a0,    $t3
    syscall

    li      $v0,    11
    lb      $a0,    newline
    syscall

    li      $v0,    10
    syscall