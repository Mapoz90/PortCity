draw_sprite_ext(sprite_index, image_index, x + 3, y + 4, image_xscale, image_yscale, image_angle, c_black, 0.3);
draw_self();

// Mission target: a red marker bobbing above the head.
if (is_target) {
    var bob_y = y - 24 + sin(current_time / 150) * 3;
    draw_set_color(c_red);
    draw_triangle(x - 6, bob_y - 8, x + 6, bob_y - 8, x, bob_y, false);
    draw_set_color(c_white);
}

// Umbrella while it rains.
if (instance_exists(obj_player) && obj_player.raining) {
    var ucol = choose_col;
    draw_set_color(ucol);
    draw_circle(x, y - 2, 9, false);
    draw_set_color(c_black);
    draw_circle(x, y - 2, 9, true);
    draw_set_color(c_white);
}
