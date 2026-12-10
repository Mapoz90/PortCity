draw_self();
// Flashing roof lights on police cars while the player is wanted.
if (is_police && instance_exists(obj_player) && obj_player.wanted_level > 0) {
    var red_on = ((current_time div 180) mod 2) == 0;
    var lx = x + lengthdir_x(2, image_angle + 90);
    var ly = y + lengthdir_y(2, image_angle + 90);
    var rx = x + lengthdir_x(2, image_angle - 90);
    var ry = y + lengthdir_y(2, image_angle - 90);
    gpu_set_blendmode(bm_add);
    draw_set_alpha(0.55);
    draw_set_color(red_on ? c_red : c_blue);
    draw_circle(lx, ly, 9, false);
    draw_set_color(red_on ? c_blue : c_red);
    draw_circle(rx, ry, 9, false);
    draw_set_alpha(1);
    gpu_set_blendmode(bm_normal);
    draw_set_color(red_on ? c_red : c_blue);
    draw_circle(lx, ly, 3, false);
    draw_set_color(red_on ? c_blue : c_red);
    draw_circle(rx, ry, 3, false);
    draw_set_color(c_white);
}
