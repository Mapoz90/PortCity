draw_self();
if (sign_text == "") {
    var hw = sprite_width * 0.5;
    var hh = sprite_height * 0.5;
    var ux = x - hw * 0.45 + (roof_seed mod 12);
    var uy = y - hh * 0.4 + ((roof_seed div 5) mod 10);
    draw_set_color(c_black);
    draw_set_alpha(0.3);
    draw_rectangle(ux - 9 + 3, uy - 7 + 4, ux + 9 + 3, uy + 7 + 4, false);
    draw_set_alpha(1);
    draw_set_color(make_color_rgb(150, 152, 156));
    draw_rectangle(ux - 9, uy - 7, ux + 9, uy + 7, false);
    draw_set_color(make_color_rgb(90, 92, 98));
    draw_circle(ux, uy, 4, false);
    draw_set_color(make_color_rgb(60, 60, 66));
    draw_rectangle(ux - 9, uy - 7, ux + 9, uy + 7, true);
    if (roof_seed mod 3 == 0) {
        var tx = x + hw * 0.4;
        var ty = y + hh * 0.35;
        draw_set_color(c_black);
        draw_set_alpha(0.3);
        draw_circle(tx + 4, ty + 5, 11, false);
        draw_set_alpha(1);
        draw_set_color(make_color_rgb(120, 86, 60));
        draw_circle(tx, ty, 11, false);
        draw_set_color(make_color_rgb(160, 120, 84));
        draw_circle(tx - 2, ty - 2, 6, false);
    }
    draw_set_color(c_white);
}
if (sign_text != "") {
    var night = 0;
    if (instance_exists(obj_player)) {
        var phase = obj_player.day_time / (60 * 240);
        night = clamp((0.5 - 0.5 * cos(phase * 2 * pi)) * 1.3 - 0.25, 0, 0.55);
    }
    // Some neon signs flicker.
    var flick = 1;
    if ((floor(x / 100) + floor(y / 100)) mod 3 == 0 && (current_time div 90) mod 17 < 2) flick = 0.25;
    draw_set_alpha(flick);
    draw_set_halign(fa_center);
    draw_set_valign(fa_middle);
    draw_set_color(c_black);
    draw_text_transformed(x + 2, y + 2, sign_text, 1.3, 1.3, 0);
    if (night > 0.05) {
        draw_set_alpha(0.35 + night);
        draw_set_color(sign_col);
        draw_text_transformed(x, y, sign_text, 1.45, 1.45, 0);
        draw_set_alpha(1);
    }
    draw_set_color(sign_col);
    draw_text_transformed(x, y, sign_text, 1.3, 1.3, 0);
    draw_set_halign(fa_left);
    draw_set_valign(fa_top);
    draw_set_color(c_white);
    draw_set_alpha(1);
}

// Blinking red warning light on some rooftops at night.
if (roof_seed mod 4 == 1 && instance_exists(obj_player)) {
    var phase = obj_player.day_time / (60 * 240);
    var dark = clamp((0.5 - 0.5 * cos(phase * 2 * pi)) * 1.3 - 0.25, 0, 0.55);
    if (dark > 0.1) {
        var lx = x - sprite_width * 0.42;
        var ly = y + sprite_height * 0.4;
        var lit = ((current_time div 600) + roof_seed) mod 2 == 0;
        draw_set_color(lit ? c_red : make_color_rgb(80, 20, 20));
        draw_circle(lx, ly, 3, false);
        if (lit) {
            gpu_set_blendmode(bm_add);
            draw_set_alpha(dark * 0.6);
            draw_set_color(c_red);
            draw_circle(lx, ly, 12, false);
            draw_set_alpha(1);
            gpu_set_blendmode(bm_normal);
        }
        draw_set_color(c_white);
    }
}
