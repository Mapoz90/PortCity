draw_self();
if (sign_text != "") {
    var night = 0;
    if (instance_exists(obj_player)) {
        var phase = obj_player.day_time / (60 * 240);
        night = clamp((0.5 - 0.5 * cos(phase * 2 * pi)) * 1.3 - 0.25, 0, 0.55);
    }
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
}
