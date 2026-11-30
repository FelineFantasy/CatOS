[org 0x7c00]

start:
    cli
    xor ax, ax
    mov ds, ax

    ; DS must be valid before writing to a memory operand
    mov [boot_drive], dl
    mov es, ax
    mov ss, ax
    mov sp, 0x7C00
    sti

    mov byte [disk_retries], 3

.read_kernel:
    mov ah, 0x02
    mov al, 4
    mov ch, 0
    mov cl, 2
    mov dh, 0
    mov dl, [boot_drive]
    mov bx, 0x1000
    int 0x13
    jnc .read_ok

    ; a transient floppy error is common: reset the controller and retry
    dec byte [disk_retries]
    jz disk_error

    mov ah, 0x00
    mov dl, [boot_drive]
    int 0x13
    jmp .read_kernel

.read_ok:
    jmp 0x0000:0x1000

disk_error:
    mov si, panic_cat
    call print_string

.halt_system:
    cli
    hlt
    jmp .halt_system

boot_drive   db 0
disk_retries db 0

panic_cat  db "  /\_/\  ", 0x0D, 0x0A
           db " ( o.o ) > Disk read error!", 0x0D, 0x0A
           db "  > ^ <  ", 0x0D, 0x0A, 0

%define NEED_CLEAR_SCREEN
%define NEED_PRINT_STRING
%include "src/api/io.asm"

times 510 - ($ - $$) db 0
dw 0xAA55
