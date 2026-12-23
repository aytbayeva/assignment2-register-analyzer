# Assignment 2: Register and Memory Operations Analyzer

## A. Project Overview

For this assignment I used NASM to work with x86-64 registers and memory. I ran the program in SASM on Ubuntu in UTM. The source file is `src/register_analyzer.asm`.

The program loads values into registers, reads an array in different ways and saves the results in memory. I also used the debugger to check the flags after arithmetic and to look at the results of the bitwise operations.

## B. Register Organization

### General-purpose registers

RAX, RBX, RCX and RDX are 64-bit registers. Each one has smaller parts that can be used separately.

| 64-bit | 32-bit | 16-bit | High byte | Low byte |
| --- | --- | --- | --- | --- |
| RAX | EAX | AX | AH | AL |
| RBX | EBX | BX | BH | BL |
| RCX | ECX | CX | CH | CL |
| RDX | EDX | DX | DH | DL |

I started with `mov rax, 0x123456789ABCDEF0` and changed the smaller parts of RAX.

| Instruction | RAX afterward |
| --- | --- |
| `mov al, 0x55` | `0x123456789ABCDE55` |
| `mov ax, 0x1122` | `0x123456789ABC1122` |
| `mov eax, 0xAABBCCDD` | `0x00000000AABBCCDD` |

AL and AX only change their own bits. When I wrote to EAX, the upper 32 bits of RAX became zero.

### Special-purpose and segment registers

| Register | Purpose |
| --- | --- |
| RIP | Address of the next instruction to execute |
| RFLAGS | Stores processor flags |
| RSP | Points to the top of the stack |
| RBP | Can be used as a stack frame pointer |
| CS | Code segment selector |
| DS | Data segment selector |
| SS | Stack segment selector |
| ES | Extra segment selector |

I watched RIP as I stepped through the code. It moved forward by the size of each instruction during straight-line execution. A jump or a call can change where execution goes next. I left the segment registers alone.

### Screenshots

![SASM debugger](docs/screenshorts/Screenshot%202026-12-23%20at%2021.51.23.png)

![SASM debugger](docs/screenshorts/Screenshot%202026-12-23%20at%2021.51.27.png)

![SASM debugger](docs/screenshorts/Screenshot%202026-12-23%20at%2021.51.30.png)

![SASM debugger](docs/screenshorts/Screenshot%202026-12-23%20at%2021.52.53.png)

## C. Addressing Modes

With `mov rax, rbx`, the value comes from RBX. With `mov rcx, 100`, the value is written directly in the instruction. The same goes for `mov rdx, 0x1234`.

I used the array `numbers dq 10, 20, 30, 40, 50`. Each value takes up 8 bytes.

- `mov rax, [numbers]` reads the first value, 10.
- `lea rbx, [numbers]` puts the address of the array in RBX. Then `mov rax, [rbx]` reads the value at that address.
- With RCX set to 2, `mov rax, [rbx + rcx*8]` reads 30. The offset is 16 bytes.
- `mov rax, [rbx + 8]` reads 20. With RCX set to 4, the indexed instruction reads 50.

The address is the base plus the index times the scale, plus any displacement. I saved the values in separate result variables.

### Screenshot

![SASM debugger](docs/screenshorts/Screenshot%202026-12-23%20at%2022.01.35.png)

## D. Processor Flags

I checked the flags right after the arithmetic instructions. ZF shows whether the result is zero. CF shows an unsigned carry or borrow. SF is the top bit of the result, and OF shows signed overflow.

| Operation | Result | ZF | CF | SF | OF |
| --- | --- | --- | --- | --- | --- |
| 25 - 25 (64-bit) | 0 | 1 | 0 | 0 | 0 |
| 3 - 5 (16-bit) | 0xFFFE | 0 | 1 | 1 | 0 |
| 127 + 1 (8-bit) | 0x80 | 0 | 0 | 1 | 1 |

Subtracting 25 from 25 gives zero, so ZF is set. For 3 - 5, the subtraction needs a borrow and the result has its top bit set. This gives CF = 1 and SF = 1.

Adding 1 to 127 gives 0x80. That is outside the signed 8-bit positive range, so OF is set. The value still fits in an unsigned byte, so CF stays clear.

### Screenshots

![SASM debugger](docs/screenshorts/Screenshot%202026-12-23%20at%2021.48.11.png)

![SASM debugger](docs/screenshorts/Screenshot%202026-12-23%20at%2021.48.17.png)

![SASM debugger](docs/screenshorts/Screenshot%202026-12-23%20at%2021.48.21.png)

## E. Bitwise Operations

I used AL for all four operations. The inputs were 0x3C (00111100) and 0x0F (00001111).

| Operation | Result | Binary |
| --- | --- | --- |
| AND | 0x0C | 00001100 |
| OR | 0x3F | 00111111 |
| XOR | 0x33 | 00110011 |
| NOT | 0xC3 | 11000011 |

AND keeps bits 2 and 3 because both inputs have a 1 there. OR sets bits 0 through 5. XOR sets bits 0, 1, 4 and 5 because the inputs differ there. NOT flips every bit of 0x3C and leaves the flags unchanged.

### Screenshots

![SASM debugger](docs/screenshorts/Screenshot%202026-12-23%20at%2021.45.34.png)

![SASM debugger](docs/screenshorts/Screenshot%202026-12-23%20at%2021.45.38.png)

![SASM debugger](docs/screenshorts/Screenshot%202026-12-23%20at%2021.45.44.png)

![SASM debugger](docs/screenshorts/Screenshot%202026-12-23%20at%2021.45.49.png)

## F. Compile and Run

I used Ubuntu in UTM with SASM, NASM, GCC and GDB installed.

1. Open `src/register_analyzer.asm` in SASM.
2. Select NASM and x64 in the build settings.
3. Build the program and start debugging.
4. Open the registers panel and set a breakpoint on the instruction after the one you want to check.
5. Use Step Over to follow the changes.

## G. Reflection

The part I found most useful was watching RAX while changing AL, AX and EAX. I could see which bits stayed the same and when the upper half became zero. The array example also helped me understand why the index is multiplied by 8.

It took some care to stop right after an arithmetic instruction so I could read the flags. Seeing 3 - 5 and 127 + 1 in the debugger helped me understand the difference between a borrow and signed overflow. The bitwise results were easier to follow when I wrote the inputs in binary.
