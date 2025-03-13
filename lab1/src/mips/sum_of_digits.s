.data
prompt:     .asciiz "Enter an integer: "
newline:    .byte   '\n'

.text
            .globl  main

main:
    li      $v0,    4
    la      $a0,    prompt
    syscall

    li      $v0,    5
    syscall
    move    $t0,    $v0

loop:
    beqz    $t0,    exit_loop

    rem     $t2,    $t0,        10
    add     $t1,    $t1,        $t2
    div     $t0,    $t0,        10

    j       loop

exit_loop:
    li      $v0,    1
    move    $a0,    $t1
    syscall

    li      $v0,    11
    lb      $a0,    newline
    syscall

    li      $v0,    10
    syscall