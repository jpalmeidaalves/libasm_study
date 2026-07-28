# Compiling an Assembly Program

This guide shows a simple, step-by-step way to compile an assembly program on Linux using NASM and the linker.

## 1. Create the source file

Create a file named `hello.asm`:

```asm
section .text
    global _start

_start:
    mov rax, 1          ; syscall write
    mov rdi, 1          ; file descriptor 1 (stdout)
    mov rsi, message   ; pointer to the message
    mov rdx, len       ; message length
    syscall

    mov rax, 60         ; syscall exit
    xor rdi, rdi       ; exit code 0
    syscall

section .data
message db "Hello, world!\n"
len equ $ - message
```

This program:
- writes `Hello, world!` to the screen
- exits cleanly

## 2. Assemble the source into an object file

Use NASM to convert the assembly source into an object file:

```bash
nasm -f elf64 -g -F dwarf hello.asm -o hello.o
```

Explanation of each part:
- `nasm`: the assembler we are using
- `-f elf64`: generate a 64-bit ELF object file for Linux
- `-g`: include debug symbols
- `-F dwarf`: include DWARF debug info
- `hello.asm`: the input source file
- `-o hello.o`: output object file

At this point, the assembly code has been translated into machine code, but it is not yet a runnable program.

## 3. Link the object file into an executable

Now link the object file with the linker:

```bash
ld -o hello hello.o
```

Explanation:
- `ld`: the linker
- `-o hello`: name the final executable `hello`
- `hello.o`: the object file to link

The linker resolves symbols and creates a runnable binary.

## 4. Run the program

```bash
./hello
```

Expected output:

```text
Hello, world!
```

## 5. What each step does

In short:
1. Write assembly code in `.asm`
2. Assemble it with NASM into an object file (`.o`)
3. Link the object file with `ld` into an executable
4. Run the executable

## 6. A basic Makefile

A Makefile automates the compilation steps so you do not need to type them manually every time.

Create a file named `Makefile`:

```make
NASM = nasm
LD = ld

all: hello

hello.o: hello.asm
	$(NASM) -f elf64 -g -F dwarf hello.asm -o hello.o

hello: hello.o
	$(LD) -o hello hello.o

run: hello
	./hello

clean:
	rm -f hello hello.o

.PHONY: all run clean
```

## 7. How the Makefile works

- `NASM = nasm` defines the assembler command
- `LD = ld` defines the linker command
- `all: hello` says the default target is `hello`
- `hello.o: hello.asm` tells Make that `hello.o` depends on `hello.asm`
- `$(NASM) ...` runs the assembly step
- `hello: hello.o` tells Make that the executable depends on the object file
- `$(LD) ...` runs the link step
- `run: hello` runs the program
- `clean` removes the generated files
- `.PHONY` marks targets that are not actual files

## 8. Using the Makefile

Build the program:

```bash
make
```

Run it:

```bash
make run
```

Remove generated files:

```bash
make clean
```

## 9. Notes

- The example uses Linux x86-64 conventions
- For other targets, the format flag may change (`elf32`, `macho`, etc.)
- If you use a different assembler or linker, the commands may be slightly different

## 10. Debugging with gdb

You can use `gdb` to inspect and step through assembly code. Make sure the program was built with debug symbols.

Build it with debug info:

```bash
nasm -f elf64 -g -F dwarf hello.asm -o hello.o
ld -o hello hello.o
```

Start the debugger:

```bash
gdb ./hello
```

Basic `gdb` commands for assembly:

```gdb
break * _start
run
layout asm
layout regs
info registers
x/10i $rip
disassemble
si
ni
p/x $rax
continue
quit
```

What these commands do:
- `break * _start`: pause execution at the start label
- `run`: start the program
- `layout asm`: show the assembly code in the terminal
- `layout regs`: show the registers alongside the code
- `info registers`: print the current register values
- `x/10i $rip`: show the next 10 instructions from the instruction pointer
- `disassemble`: show the current function or code block
- `si`: step one instruction
- `ni`: step over the next instruction (useful for skipping calls)
- `p/x $rax`: print a register value in hexadecimal
- `continue`: resume execution until the next breakpoint
- `quit`: exit gdb

## Quick example session

An example interactive session (user input prefixed with $):

```text
$ gdb ./hello
GNU gdb (GDB) ...
Reading symbols from ./hello...
(gdb) break * _start
Breakpoint 1 at 0x4000b0
(gdb) run
Starting program: ./hello

Breakpoint 1, 0x00000000004000b0 in _start ()
(gdb) x/10i $rip
    0x4000b0 <_start>:  mov    rax,0x1
    0x4000b7:           mov    rdi,0x1
    0x4000be:           mov    rsi,0x601030
    0x4000c5:           mov    rdx,0xa
    0x4000cc:           syscall
(gdb) si
0x00000000004000d2 in _start ()
(gdb) p/x $rax
$1 = 0x1
(gdb) continue
Continuing.
Hello, world!
[Inferior 1 (process 12345) exited normally]
(gdb) quit
``` 

 