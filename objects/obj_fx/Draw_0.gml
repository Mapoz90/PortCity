if (fx_text != "") {
    draw_set_halign(fa_center);
    draw_set_color(c_black);
    draw_text(x + 1, y + 1, fx_text);
    draw_set_color(string_char_at(fx_text, 1) == "-" ? make_color_rgb(240, 80, 70) : (string_char_at(fx_text, 1) == "x" ? c_orange : make_color_rgb(90, 230, 90)));
    draw_text(x, y, fx_text);
    draw_set_color(c_white);
    draw_set_halign(fa_left);
    exit;
}
draw_self();
