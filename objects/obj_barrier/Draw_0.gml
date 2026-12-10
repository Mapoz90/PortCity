draw_self();
// Flashing beacon on the roadblock.
var on = (current_time div 300) mod 2 == 0;
gpu_set_blendmode(bm_add);
draw_set_alpha(0.45);
draw_set_color(on ? c_red : c_blue);
draw_circle(x, y - 6, 10, false);
draw_set_alpha(1);
gpu_set_blendmode(bm_normal);
draw_set_color(c_white);
