draw_self();
if (!used && instance_exists(obj_player)) {
    if (point_distance(x, y, obj_player.x, obj_player.y) < 90 && !obj_player.mission_on) {
        draw_set_halign(fa_center);
        draw_set_color(c_white);
        draw_text(x, y - 28, "F");
        draw_set_halign(fa_left);
    }
}
