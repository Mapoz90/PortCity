if (!visible) exit;
draw_sprite_ext(sprite_index, image_index, x + 3, y + 4, image_xscale, image_yscale, image_angle, c_black, 0.3);
if (invuln > 0 && (invuln div 5) mod 2 == 0) draw_set_alpha(0.4);
draw_self();
draw_set_alpha(1);
if (mission_on && (mission_kind == "deliver" || mission_kind == "steal")) {
    draw_set_color(c_yellow);
    draw_circle(mission_x, mission_y, 28, true);
    draw_line_width(x, y, mission_x, mission_y, 1);
}
