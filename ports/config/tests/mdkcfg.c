#include <assert.h>
#include "../gamecfg.h"

int main(void)
{
    int w, h;
    assert(gamecfg_read(".", "mdk", 0, &w, &h) == 1 && w == 800 && h == 600);
    assert(gamecfg_write(".", "mdk", 0, 1280, 720) == 1);
    assert(gamecfg_read(".", "mdk", 0, &w, &h) == 1 && w == 1280 && h == 720);
    return 0;
}
