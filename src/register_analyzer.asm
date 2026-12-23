global main
default rel

section .data
    value_a dq 100
    value_b dq 250
    value_c dq 500
    byte_data db 0x3A
    word_data dw 0x1234

    numbers dq 10, 20, 30, 40, 50

    bit_a db 0x3C
    bit_b db 0x0F

section .bss
    direct_result resq 1
    indirect_result resq 1
    second_result resq 1
    third_result resq 1
    fifth_result resq 1

    zero_result resq 1
    borrow_result resw 1
    overflow_result resb 1

    and_result resb 1
    or_result resb 1
    xor_result resb 1
    not_result resb 1

section .text

main:
    mov rbp, rsp; for correct debugging
    push rbx

    ; 1. Register Assignment

    mov rax, [value_a]
    mov rbx, [value_b]
    mov rcx, [value_c]
    mov al, [byte_data]
    mov dx, [word_data]

    ; 2. Register Relationships

    mov rax, 0x123456789ABCDEF0

    ; Check RAX, EAX, AX, AH, AL
    mov al, 0x55

    ; RAX = 0x123456789ABCDE55
    mov ax, 0x1122

    ; RAX = 0x123456789ABC1122
    mov eax, 0xAABBCCDD

    ; RAX = 0x00000000AABBCCDD

    ; 3. Register and Immediate Addressing

    mov rax, rbx
    mov rcx, 100
    mov rdx, 0x1234

    ; 4. Direct Memory Addressing

    mov rax, [numbers]
    mov [direct_result], rax

    ; 5. Register Indirect Addressing

    lea rbx, [numbers]
    mov rax, [rbx]
    mov [indirect_result], rax

    ; 6. Based-Indexed Addressing
    ; numbers[2] = 30

    mov rcx, 2
    mov rax, [rbx + rcx*8]
    mov [third_result], rax

    ; 7. Displacement Addressing
    ; numbers[1] = 20
    
    mov rax, [rbx + 8]
    mov [second_result], rax
    
    ; numbers[4] = 50

    mov rcx, 4
    mov rax, [rbx + rcx*8]
    mov [fifth_result], rax

    ; 8. Zero Flag

    mov rax, 25
    sub rax, 25

    ; RAX = 0, ZF = 1
    mov [zero_result], rax

    ; 9. Carry Flag and Sign Flag

    mov ax, 3
    sub ax, 5

    ; AX = 0xFFFE, CF = 1, SF = 1
    mov [borrow_result], ax

    ; 10. Overflow Flag

    mov al, 127
    add al, 1

    ; AL = 0x80, OF = 1
    mov [overflow_result], al

    ; 11. AND Operation

    mov al, [bit_a]
    and al, [bit_b]

    ; AL = 0x0C
    mov [and_result], al

    ; 12. OR Operation

    mov al, [bit_a]
    or al, [bit_b]

    ; AL = 0x3F
    mov [or_result], al

    ; 13. XOR Operation

    mov al, [bit_a]
    xor al, [bit_b]

    ; AL = 0x33
    mov [xor_result], al

    ; 14. NOT Operation

    mov al, [bit_a]
    not al

    ; AL = 0xC3
    mov [not_result], al

    ; End program

    pop rbx
    mov eax, 0
    ret
