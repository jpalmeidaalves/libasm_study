Understanding register usage in x86_64 assembly (NASM) is essential for low-level system programming, binary analysis, performance optimization, and reverse engineering.

---

## 1. Overview of x86_64 Register Architecture

In 64-bit x86 architecture (x86_64 / AMD64), registers are high-speed storage locations built directly into the CPU. Registers are divided into several distinct groups:

- **General-Purpose Registers (GPRs):** 16 registers (64-bit wide) used for arithmetic, data movement, indexing, and logic.
- **Instruction Pointer (`RIP`):** Holds the memory address of the next instruction to execute.
- **Flags Register (`RFLAGS`):** Holds status flags resulting from execution (e.g., zero, sign, carry).
- **Segment Registers (`CS`, `DS`, `SS`, `ES`, `FS`, `GS`):** Largely legacy in 64-bit mode, but `FS` and `GS` are often used for Thread Local Storage (TLS).
- **Vector / SIMD Registers (`XMM0`-`XMM15` / `YMM0`-`YMM15` / `ZMM0`-`ZMM31`):** Used for floating-point math and SIMD operations.

---

## 2. General-Purpose Registers (GPRs) & Sub-Register Access

Each 64-bit general-purpose register can be accessed in smaller chunks (32-bit, 16-bit, or 8-bit) to ensure backward compatibility and memory efficiency.

### Register Naming Breakdown

| 64-bit Register | 32-bit (Lower) | 16-bit (Lower) | 8-bit (Lower) | Primary Historical / Modern Purpose |
| :--- | :--- | :--- | :--- | :--- |
| `RAX` | `EAX` | `AX` | `AL` | **Accumulator:** Arithmetic results, system call numbers, return values |
| `RBX` | `EBX` | `BX` | `BL` | **Base:** Base pointer for data memory access, callee-saved |
| `RCX` | `ECX` | `CX` | `CL` | **Counter:** Loop counter, shift/rotate count (`CL`) |
| `RDX` | `EDX` | `DX` | `DL` | **Data:** I/O operations, high 64 bits of multiplication/division |
| `RSI` | `ESI` | `SI` | `SIL` | **Source Index:** Source string/memory pointer, 2nd function arg |
| `RDI` | `EDI` | `DI` | `DIL` | **Destination Index:** Destination string pointer, 1st function arg |
| `RBP` | `EBP` | `BP` | `BPL` | **Base Pointer:** Stack frame base pointer (callee-saved) |
| `RSP` | `ESP` | `SP` | `SPL` | **Stack Pointer:** Top of the current call stack |
| `R8` | `R8D` | `R8W` | `R8B` | **General Purpose:** 5th function argument |
| `R9` | `R9D` | `R9W` | `R9B` | **General Purpose:** 6th function argument |
| `R10` | `R10D` | `R10W` | `R10B` | **General Purpose:** Temporary / Linux syscall parameter (`r10`) |
| `R11` | `R11D` | `R11W` | `R11B` | **General Purpose:** Temporary / Scratch register |
| `R12` | `R12D` | `R12W` | `R12B` | **General Purpose:** Callee-saved register |
| `R13` | `R13D` | `R13W` | `R13B` | **General Purpose:** Callee-saved register |
| `R14` | `R14D` | `R14W` | `R14B` | **General Purpose:** Callee-saved register |
| `R15` | `R15D` | `R15W` | `R15B` | **General Purpose:** Callee-saved register |

> **Important Rule (Zero-Extension):** Writing to a 32-bit sub-register (e.g., `mov eax, 5`) automatically **zero-extends** into the upper 32 bits of the 64-bit register (`RAX` becomes `0x0000000000000005`). However, writing to 16-bit or 8-bit registers leaves the upper bits unchanged.

---

## 3. System V AMD64 ABI (Linux / macOS Calling Convention)

When calling functions or issuing Linux system calls in assembly, specific registers are reserved for passing arguments and return values.

### Function Call Arguments (Standard C ABI)
When executing `call function_name`, parameters are passed in registers in this exact order:

1. `RDI` — 1st argument
2. `RSI` — 2nd argument
3. `RDX` — 3rd argument
4. `RCX` — 4th argument
5. `R8`  — 5th argument
6. `R9`  — 6th argument
7. **Stack** — 7th argument and above (pushed in reverse order)

*Return Value:* Returned in `RAX` (and `RDX` if a 128-bit structure is returned).

### Register Preservation Rules
- **Caller-Saved (Volatile):** `RAX`, `RCX`, `RDX`, `RSI`, `RDI`, `R8`, `R9`, `R10`, `R11`. Functions are free to overwrite these.
- **Callee-Saved (Non-Volatile):** `RBX`, `RBP`, `R12`, `R13`, `R14`, `R15`, `RSP`. If a function uses these, it must push them to the stack first and restore them before returning.

---

## 4. Linux System Calls (64-bit x86_64)

When invoking Linux kernel system calls using the `syscall` instruction:

- **Syscall Number:** Loaded into `RAX`.
- **Arguments:** Passed in `RDI`, `RSI`, `RDX`, `R10`, `R8`, `R9` (Notice `R10` replaces `RCX` for system calls because `syscall` destroys `RCX`).
- **Return Value:** Result placed in `RAX`.

### Example Linux Syscall Table Snippet

| Syscall Name | `RAX` | `RDI` | `RSI` | `RDX` |
| :--- | :--- | :--- | :--- | :--- |
| `sys_read` | `0` | File Descriptor (`fd`) | Buffer Pointer (`buf`) | Count (`count`) |
| `sys_write` | `1` | File Descriptor (`fd`) | Buffer Pointer (`buf`) | Count (`count`) |
| `sys_open` | `2` | Filename (`filename`) | Flags (`flags`) | Mode (`mode`) |
| `sys_exit` | `60` | Exit Code (`error_code`) | — | — |

---

## 5. Practical NASM Examples

### Hello World Example (`sys_write` & `sys_exit`)

```nasm
section .data
    msg db "Hello, x86_64 NASM!", 10
    msg_len equ $ - msg

section .text
    global _start

_start:
    ; sys_write(stdout, msg, msg_len)
    mov rax, 1          ; syscall 1: sys_write
    mov rdi, 1          ; arg1: fd 1 (stdout)
    mov rsi, msg        ; arg2: pointer to message
    mov rdx, msg_len    ; arg3: string length
    syscall             ; invoke kernel

    ; sys_exit(0)
    mov rax, 60         ; syscall 60: sys_exit
    xor rdi, rdi        ; arg1: exit code 0
    syscall             ; invoke kernel