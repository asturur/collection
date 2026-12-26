#include "../flight_mouse.h"
#include "../options.h"
#include <cassert>
#include <cstdio>

static void check_mouse(int hz)
{
    FlightMouse mouse;
    for (int i = 0; i < hz; ++i)
        mouse.update(360 / hz, -240 / hz, 1.f / hz, 2);
    assert(std::abs(mouse.turn - .45f) < .001f);
    assert(std::abs(mouse.pitch - .30f) < .001f);

    for (int i = 0; i < hz / 2; ++i)
        mouse.update(0, 0, 1.f / hz, 2);
    assert(mouse.turn == 0 && mouse.pitch == 0);

    mouse.update(-1000, 1000, 1.f / hz, 3);
    assert(mouse.turn == -1 && mouse.pitch == -1);
    mouse.update(120, -120, 1.f / hz, 0);
    assert(mouse.turn == 0 && mouse.pitch == 0);
}

int main()
{
    using namespace mister;
    check_mouse(30);
    check_mouse(60);
    check_mouse(120);

    FILE *old = fopen("mister-video.cfg", "w");
    assert(old);
    fputs("distance=4\nfog=2\nfilter=0\nprofile=0\nresolution=2\nmipmaps=2\nmsaa=1\naspect=1\n", old);
    fclose(old);
    load_options();
    assert(options.load().mode().width == 1280 && options.load().mouse == 2);
    set_mouse(3);
    selected = Aspect;
    handle(Action::Left);
    assert(options.load().mode().width == 960 && options.load().mode().height == 720);

    selected = Resolution;
    for (unsigned i = 0; i < mode_count; ++i) {
        const auto expected = modes[(i + 3) % mode_count];
        options.store({});
        load_options();
        const auto actual = options.load();
        assert(actual.mode().width == expected.width && actual.mode().height == expected.height);
        assert(actual.mouse == 3 && actual.distance == 4 && actual.msaa == 1);
        handle(Action::Right);
    }
    assert(options.load().mode().width == 960);
    handle(Action::Left);
    assert(options.load().mode().width == 800);
}
