draw_set_halign(fa_left);
draw_set_valign(fa_top);
draw_set_color(c_black);
draw_rectangle(8, 8, 280, 132, false);
draw_set_color(c_white);
draw_text(16, 14, "PORT CITY");
draw_text(16, 34, "Soldi  $" + string(cash));
draw_text(16, 52, "Vita   " + string(max(0, health)));
var wname = "Pistola";
if (weapon == "smg") wname = "Mitraglietta";
if (weapon == "shotgun") wname = "Fucile";
if (weapon == "flame") wname = "Lanciafiamme";
if (weapon == "rocket") wname = "Lanciarazzi";
draw_text(16, 70, wname + "  " + string(ammo));
draw_set_color(c_white);
draw_text(16, 88, "Ricercato");
for (var i = 0; i < 6; i++) {
    draw_sprite(i < wanted_level ? spr_star : spr_star_off, 0, 104 + i * 24, 96);
}
if (arrest_timer > 0) {
    draw_set_color(c_red);
    draw_text(16, 190, "Ti stanno arrestando! Muoviti!");
    draw_set_color(c_white);
}
draw_text(16, 108, "Rispetto  Ovest " + string(respect_a) + "  Centro " + string(respect_c) + "  Est " + string(respect_b));

draw_set_color(c_yellow);
draw_text(16, 150, mission_text);
if (mission_on && mission_kind == "deliver") {
    draw_text(16, 170, "Porta l'auto al punto giallo");
}
if (mission_on && mission_kind == "survive") {
    draw_text(16, 170, "Resisti  " + string(ceil(mission_time / 60)) + "s");
}

draw_set_color(c_white);
draw_text(16, display_get_gui_height() - 28, "Frecce muovi/guida   Invio auto   Mouse spara   Tab arma   Ctrl pugno   Spazio freno a mano   F telefono");
