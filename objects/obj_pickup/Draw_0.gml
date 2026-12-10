var lift = dsin(bob) * 2;
draw_set_alpha(0.3);
draw_set_color(c_black);
draw_ellipse(x - 12, y + 8, x + 12, y + 14, false);
draw_set_alpha(0.35 + 0.15 * dsin(bob));
draw_set_color(c_white);
draw_circle(x, y + lift, 17, false);
draw_set_alpha(1);
draw_sprite(sprite_index, 0, x, y + lift);

if (instance_exists(obj_player) && obj_player.alive) {
    var px = obj_player.x;
    var py = obj_player.y;
    if (obj_player.in_vehicle && instance_exists(obj_player.current_vehicle)) {
        px = obj_player.current_vehicle.x;
        py = obj_player.current_vehicle.y;
    }
    if (point_distance(x, y, px, py) < 60) {
        var label = "Pistola";
        if (weapon == "smg") label = "Mitraglietta";
        if (weapon == "shotgun") label = "Fucile";
        if (weapon == "flame") label = "Lanciafiamme";
        if (weapon == "rocket") label = "Lanciarazzi";
        if (weapon == "health") label = "Pronto soccorso";
        if (weapon == "armor") label = "Giubbotto";
        if (weapon == "cash") label = "$" + string(cash_value);
        if (weapon == "repair") label = "Riparazione";
        if (weapon == "bribe") label = "Tangente $500";
        if (weapon == "life") label = "Vita extra";
        draw_set_halign(fa_center);
        draw_set_color(c_black);
        draw_text(x + 1, y - 31, label);
        draw_set_color(c_white);
        draw_text(x, y - 32, label);
        draw_set_halign(fa_left);
    }
}
