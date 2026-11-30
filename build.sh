#!/bin/bash

echo "[1/3] Compiling boot.asm..."
nasm -f bin src/boot.asm -o boot.bin
if [ $? -ne 0 ]; then
    echo "[ERROR] Bootloader compilation failed!"
    exit 1
fi

echo "[2/3] Compiling kernel.asm..."
nasm -f bin src/kernel.asm -o kernel.bin
if [ $? -ne 0 ]; then
    echo "[ERROR] Kernel compilation failed!"
    exit 1
fi

echo "[3/3] Gluing into os.img..."
cat boot.bin kernel.bin > os.img
if [ $? -ne 0 ]; then
    echo "[ERROR] Failed to assemble os.img!"
    exit 1
fi

truncate -s 1440k os.img
if [ $? -ne 0 ]; then
    echo "[ERROR] Failed to pad os.img to 1440k!"
    exit 1
fi

echo "[SUCCESS] Build finished. Image created at os.img"
