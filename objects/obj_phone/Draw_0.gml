// Glow under available phones in their gang colour.
if (!used) {
    var glow = c_lime;
    if (gang == "east") glow = make_color_rgb(80, 150, 255);
    if (gang == "centre") glow = make_color_rgb(230, 90, 220);
    gpu_set_blendmode(bm_add);
    draw_set_alpha(0.25 + 0.15 * sin(current_time / 180));
    draw_set_color(glow);
    draw_circle(x, y, 22, false);
    draw_set_alpha(1);
    gpu_set_blendmode(bm_normal);
    draw_set_color(c_white);
}
draw_self();
if (!used && instance_exists(obj_player)) {
    if (point_distance(x, y, obj_player.x, obj_player.y) < 90 && !obj_player.mission_on) {
        draw_set_halign(fa_center);
        draw_set_color(c_white);
        draw_text(x, y - 28, "F");
        draw_set_halign(fa_left);
    }
}
