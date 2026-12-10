fx_life--;
y -= fx_rise;
if (fx_grow != 0) {
    image_xscale += fx_grow;
    image_yscale += fx_grow;
}
if (fx_fade && fx_life < 20) image_alpha = max(0, fx_life / 20);
if (fx_life <= 0) instance_destroy();
