# Linux x86-64 System Call Registers

| Order | Register | Purpose |
| --- | --- | --- |
| ID | rax | System call number, and stores the return value afterward |
| 1st | rdi | First argument |
| 2nd | rsi | Second argument |
| 3rd | rdx | Third argument |
| 4th | r10 | Fourth argument |
| 5th | r8 | Fifth argument |
| 6th | r9 | Sixth argument |

> Note: `rcx` is destroyed by the `syscall` instruction, so the fourth argument uses `r10` instead.

https://syscalls.w3challs.com/?arch=x86_64

https://filippo.io/linux-syscall-table/

## Common System Calls

### `sys_read` (ID: `0`)
Reads data from standard input, a file, or a network socket.

- `rax`: `0`
- `rdi`: file descriptor (`0` for stdin / keyboard)
- `rsi`: pointer to the memory buffer where data should be stored
- `rdx`: number of bytes to read

Example: `sys_read(0, buffer, 64)` reads up to 64 bytes from the keyboard.

### `sys_write` (ID: `1`)
Writes data to standard output, standard error, or a file.

- `rax`: `1`
- `rdi`: file descriptor (`1` for stdout, `2` for stderr)
- `rsi`: pointer to the string or buffer in memory to be printed
- `rdx`: number of bytes to write

Example: `sys_write(1, message, 13)` prints a 13-byte message to the terminal.

### `sys_open` (ID: `2`)
Opens a file path so you can read from or write to it.

- `rax`: `2`
- `rdi`: pointer to a null-terminated string containing the file path, for example `file.txt`
- `rsi`: flags, such as `0` for read-only, `1` for write-only, or `2` for read-write
- `rdx`: file permissions or mode, used when creating a new file, for example `0644`

Returns a file descriptor in `rax` to use in subsequent read, write, or close calls.

### `sys_close` (ID: `3`)
Closes an open file descriptor when you are done using it.

- `rax`: `3`
- `rdi`: the file descriptor integer to close

### `sys_exit` (ID: `60`)
Stops program execution cleanly and returns a status code to the operating system.

- `rax`: `60`
- `rdi`: exit code, with `0` for success and any non-zero value for an error