if (fx_text != "") {
    draw_set_halign(fa_center);
    draw_set_color(c_black);
    draw_text(x + 1, y + 1, fx_text);
    var tcol = make_color_rgb(90, 230, 90);
    if (string_char_at(fx_text, 1) == "-") tcol = make_color_rgb(240, 80, 70);
    if (string_char_at(fx_text, 1) == "x") tcol = c_orange;
    if (string_pos("Rispetto +", fx_text) == 1) tcol = make_color_rgb(120, 200, 255);
    if (string_pos("Rispetto -", fx_text) == 1) tcol = make_color_rgb(240, 80, 70);
    if (string_pos("Moltiplicatore", fx_text) == 1) tcol = c_orange;
    draw_set_color(tcol);
    draw_text(x, y, fx_text);
    draw_set_color(c_white);
    draw_set_halign(fa_left);
    exit;
}
draw_self();
