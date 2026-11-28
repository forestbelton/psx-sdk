#include <stdint.h>

#define GPU_GP0 (*(volatile uint32_t *)0x1F801810)
#define GPU_GP1 (*(volatile uint32_t *)0x1F801814)

static inline void gpu_wait_ready(void)
{
    /* Bit 26 of GPUSTAT: Ready to receive Cmd Word */
    while ((GPU_GP1 & (1u << 26)) == 0)
    {
        __asm__ volatile("" ::: "memory");
    }
}

void main(void)
{
    /* 1. Reset GPU */
    GPU_GP1 = 0x00000000;

    /* 2. Enable display (GP1 03h: 0 = display on) */
    GPU_GP1 = 0x03000000;

    /* 3. Set display mode: 320x240, NTSC, 15-bit color (GP1 08h) */
    GPU_GP1 = 0x08000001;

    /* 4. Fill VRAM rectangle (GP0 02h): bright green (0x00FF00) at (0,0), size 320x240 */
    gpu_wait_ready();
    GPU_GP0 = 0x0200FF00;          /* Command 0x02 + BGR color (0x00FF00 = Green) */
    GPU_GP0 = 0x00000000;          /* Top-left X=0, Y=0 */
    GPU_GP0 = (240u << 16) | 320u; /* Height=240, Width=320 */

    while (1)
    {
        __asm__ volatile("" ::: "memory");
    }
}
