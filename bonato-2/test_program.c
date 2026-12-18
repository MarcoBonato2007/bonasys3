// riscv64-unknown-elf-gcc -march=rv32i -mabi=ilp32 -nostdlib -T link.ld -o test_program.elf test_program.c
// riscv64-unknown-elf-objdump -d test_program.elf
// riscv64-unknown-elf-objcopy -O verilog --verilog-data-width=4 test_program.elf test_program.hex

int main() {
    const int HALF_SECOND_CYCLES = 50000000;
    volatile unsigned int* led = (volatile unsigned int*) 0x0000;

    while (1) {
        // Switch LED 0 on and off continuously
        for (int i=0;i<HALF_SECOND_CYCLES;i++) {
            *led = 1;
        }
        for (int i=0;i<HALF_SECOND_CYCLES;i++) {
            *led = 0;
        }
    }
}
