draw_sprite_ext(sprite_index, image_index, x + 3, y + 4, image_xscale, image_yscale, image_angle, c_black, 0.3);
draw_self();

// Flashlight beam at night.
if (instance_exists(obj_player)) {
    var phase = obj_player.day_time / (60 * 240);
    var dark = clamp((0.5 - 0.5 * cos(phase * 2 * pi)) * 1.3 - 0.25, 0, 0.55);
    if (dark > 0.15) {
        var fx = x + lengthdir_x(10, image_angle);
        var fy = y + lengthdir_y(10, image_angle);
        gpu_set_blendmode(bm_add);
        draw_set_alpha(dark * 0.5);
        draw_set_color(make_color_rgb(255, 245, 200));
        draw_triangle(fx, fy,
            fx + lengthdir_x(80, image_angle - 16), fy + lengthdir_y(80, image_angle - 16),
            fx + lengthdir_x(80, image_angle + 16), fy + lengthdir_y(80, image_angle + 16), false);
        draw_set_alpha(1);
        gpu_set_blendmode(bm_normal);
        draw_set_color(c_white);
    }
}
