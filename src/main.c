#include <TYPES.H>
#include <LIBGTE.H>
#include <LIBGPU.H>

void main(void)
{
    RECT rect;

    ResetGraph(0);

    setRECT(&rect, 0, 0, 320, 240);
    ClearImage(&rect, 0x00, 0xff, 0x00);

    SetDispMask(1);

    while (1)
    {
        __asm__ volatile("" ::: "memory");
    }
}
