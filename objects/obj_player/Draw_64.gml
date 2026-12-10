if (hurt_flash > 0) {
    draw_set_alpha(hurt_flash / 12 * 0.35);
    draw_set_color(c_red);
    draw_rectangle(0, 0, display_get_gui_width(), display_get_gui_height(), false);
    draw_set_alpha(1);
}
// Night tint: darkness follows a slow day cycle, strongest in the middle of the night.
var phase = day_time / (60 * 240);
var dark = clamp((0.5 - 0.5 * cos(phase * 2 * pi)) * 1.3 - 0.25, 0, 0.55);
if (dark > 0.01) {
    draw_set_alpha(dark);
    draw_set_color(make_color_rgb(10, 14, 45));
    draw_rectangle(0, 0, display_get_gui_width(), display_get_gui_height(), false);
    draw_set_alpha(1);
}
if (raining) {
    draw_set_alpha(0.12);
    draw_set_color(make_color_rgb(40, 60, 90));
    draw_rectangle(0, 0, display_get_gui_width(), display_get_gui_height(), false);
    draw_set_alpha(0.45);
    draw_set_color(make_color_rgb(190, 210, 235));
    for (var i = 0; i < array_length(rain_drops); i++) {
        draw_line_width(rain_drops[i][0], rain_drops[i][1], rain_drops[i][0] - 2, rain_drops[i][1] + 9, 1);
    }
    draw_set_alpha(1);
}
var gw = display_get_gui_width();
var gh = display_get_gui_height();
var px = in_vehicle && instance_exists(current_vehicle) ? current_vehicle.x : x;
var py = in_vehicle && instance_exists(current_vehicle) ? current_vehicle.y : y;
draw_set_halign(fa_left);
draw_set_valign(fa_top);

// Top left: respect and mission text.
draw_set_alpha(0.6);
draw_set_color(c_black);
draw_rectangle(8, 8, 330, 50, false);
draw_set_alpha(1);
draw_set_color(c_white);
draw_text(16, 12, "PORT CITY");
draw_set_color(c_lime);
draw_text(16, 30, "Ovest " + string(respect_a));
draw_set_color(make_color_rgb(230, 90, 220));
draw_text(100, 30, "Centro " + string(respect_c));
draw_set_color(make_color_rgb(80, 150, 255));
draw_text(200, 30, "Est " + string(respect_b));
draw_set_color(c_yellow);
draw_text(16, 58, mission_text);
if (mission_on && (mission_kind == "deliver" || mission_kind == "steal")) draw_text(110, 78, "Porta l'auto al punto giallo  " + string(round(point_distance(x, y, mission_x, mission_y) / 10)) + " m");
if (mission_on && mission_kind == "survive") draw_text(16, 78, "Resisti  " + string(ceil(max(0, mission_time) / 60)) + "s");
if (mission_on && mission_kind != "survive" && mission_kind != "frenzy") {
    draw_set_color(mission_time < 60 * 10 ? c_red : c_white);
    draw_text(16, 78, "Tempo  " + string(ceil(max(0, mission_time) / 60)) + "s");
}

// Top right: money, lives, multiplier, weapon, wanted stars.
// Clock: a full day and night cycle takes four minutes, starting at noon.
var clock_min = floor(((day_time / (60 * 240)) * 24 * 60 + 12 * 60)) mod (24 * 60);
var clock_h = clock_min div 60;
var clock_m = (clock_min mod 60) div 10 * 10;
var clock_text = (clock_h < 10 ? "0" : "") + string(clock_h) + ":" + (clock_m < 10 ? "0" : "") + string(clock_m);
draw_set_halign(fa_center);
draw_set_alpha(0.6);
draw_set_color(c_black);
draw_rectangle(gw / 2 - 34, 8, gw / 2 + 34, 30, false);
draw_set_alpha(1);
draw_set_color(c_white);
draw_text(gw / 2, 11, clock_text);

draw_set_halign(fa_right);
draw_set_color(c_lime);
if (cash_flash > 0) draw_set_color(c_white);
draw_text_transformed(gw - 16, 12, "$" + string_replace_all(string_format(max(0, cash), 8, 0), " ", "0"), 1.6, 1.6, 0);
draw_set_color(c_lime);
draw_set_color(c_white);
var lifes = "";
for (var l = 0; l < lives; l++) lifes += "*";
draw_text(gw - 16, 46, "Vite " + string(lives) + "  " + lifes);
if (armor > 0) {
    draw_set_color(make_color_rgb(110, 160, 240));
    draw_text(gw - 16, 246, "Giubbotto " + string(ceil(armor)));
}
draw_set_color(c_orange);
draw_text(gw - 16, 66, "x" + string(multiplier));
draw_set_color(c_white);
// Time left before the multiplier resets.
if (multiplier > 1) {
    draw_set_color(c_orange);
    draw_rectangle(gw - 76, 72, gw - 76 + 30 * (1 - mult_timer / 600), 74, false);
    draw_set_color(c_white);
}
draw_text(gw - 70, 66, "Uccisi " + string(kills));
var wname = "Pistola";
// Drive-by shots use the pistol, so show pistol ammo while driving.
var hud_weapon = in_vehicle ? "pistol" : weapon;
var hud_ammo = in_vehicle ? ammo_pistol : ammo;
if (hud_weapon == "smg") wname = "Mitraglietta";
if (hud_weapon == "shotgun") wname = "Fucile";
if (hud_weapon == "flame") wname = "Lanciafiamme";
if (hud_weapon == "rocket") wname = "Lanciarazzi";
draw_set_color(c_white);
if (hud_ammo <= 5) draw_set_color(make_color_rgb(255, 80, 70));
draw_text(gw - 16, 86, wname + "  " + string(hud_ammo));
draw_set_color(c_white);
for (var i = 0; i < 6; i++) {
    var lit = i < wanted_level;
    if (wanted_flash > 0 && (wanted_flash div 6) mod 2 == 0) lit = false;
    draw_sprite(lit ? spr_star : spr_star_off, 0, gw - 150 + i * 24, 124);
}
// Player health bar under the wanted stars.
var hp = clamp(health / 100, 0, 1);
draw_set_color(c_dkgray);
draw_rectangle(gw - 116, 152, gw - 16, 162, false);
draw_set_color(merge_color(c_red, c_lime, hp));
draw_rectangle(gw - 116, 152, gw - 116 + 100 * hp, 162, false);
draw_set_color(c_white);
draw_rectangle(gw - 116, 152, gw - 16, 162, true);

if (in_vehicle && instance_exists(current_vehicle)) {
    var kmh = round(abs(current_vehicle.vel) * 18);
    draw_set_halign(fa_right);
    draw_set_color(c_white);
    draw_text(gw - 16, 176, string(kmh) + " km/h");
    if (current_vehicle.vel < -0.3) {
        draw_set_color(c_yellow);
        draw_text(gw - 16, 212, "R");
        draw_set_color(c_white);
    }
    var dmg = clamp(current_vehicle.health / current_vehicle.max_health, 0, 1);
    draw_set_color(c_dkgray);
    draw_rectangle(gw - 116, 198, gw - 16, 208, false);
    draw_set_color(merge_color(c_red, c_lime, dmg));
    draw_rectangle(gw - 116, 198, gw - 116 + 100 * dmg, 208, false);
    draw_set_color(c_white);
    draw_rectangle(gw - 116, 198, gw - 16, 208, true);
}
if (wanted_flash > 0 && (wanted_flash div 6) mod 2 == 0) {
    draw_set_halign(fa_right);
    draw_set_color(c_red);
    draw_text(gw - 160, 118, "RICERCATO!");
}
if (arrest_timer > 0) {
    draw_set_halign(fa_center);
    draw_set_color(c_red);
    draw_text(gw / 2, 40, "Ti stanno arrestando! Muoviti!");
    draw_set_halign(fa_right);
}

// Bottom left radar: nearby roads, people, cars, police and objectives.
var rr = 80;
var rcx = 16 + rr;
var rcy = gh - 40 - rr;
var rscale = rr / 900;
draw_set_color(c_black);
draw_set_alpha(0.75);
draw_circle(rcx, rcy, rr + 4, false);
draw_set_alpha(1);
draw_set_color(make_color_rgb(30, 34, 40));
draw_circle(rcx, rcy, rr, false);
draw_set_color(make_color_rgb(90, 90, 96));
for (var n = 0; n < 6; n++) {
    var vx = (45 + n * 520 - px) * rscale;
    var hy = (511 + n * 520 - py) * rscale;
    if (abs(vx) < rr) {
        var half = sqrt(rr * rr - vx * vx);
        draw_line_width(rcx + vx, rcy - half, rcx + vx, rcy + half, 4);
    }
    if (abs(hy) < rr) {
        var half2 = sqrt(rr * rr - hy * hy);
        draw_line_width(rcx - half2, rcy + hy, rcx + half2, rcy + hy, 4);
    }
}
var dots = [
    [obj_pedestrian, c_white, 1.5],
    [obj_car, c_silver, 2.5],
    [obj_cop, make_color_rgb(90, 140, 255), 2.5],
    [obj_pickup, c_orange, 2.5],
    [obj_phone, c_lime, 3]
];
for (var d = 0; d < array_length(dots); d++) {
    var obj = dots[d][0];
    for (var k = 0; k < instance_number(obj); k++) {
        var inst = instance_find(obj, k);
        if (obj == obj_car && inst.driver == id) continue;
        if (obj == obj_pickup && !inst.visible) continue;
        var dx = (inst.x - px) * rscale;
        var dy = (inst.y - py) * rscale;
        if (point_distance(0, 0, dx, dy) > rr - 3) continue;
        var col = dots[d][1];
        if (obj == obj_car && inst.is_police) col = (current_time div 200) mod 2 == 0 ? c_red : c_blue;
        if (obj == obj_phone) {
            if (inst.gang == "east") col = make_color_rgb(80, 150, 255);
            if (inst.gang == "centre") col = make_color_rgb(230, 90, 220);
            if (inst.used) col = c_gray;
        }
        if (obj == obj_pedestrian && inst.is_target) col = c_red;
        if (obj == obj_pickup && inst.weapon == "life") col = make_color_rgb(240, 196, 60);
        draw_set_color(col);
        draw_circle(rcx + dx, rcy + dy, dots[d][2], false);
    }
}
// Mission goal on the radar, clamped to the edge.
if (mission_on && (mission_kind == "deliver" || mission_kind == "steal")) {
    var gdx = (mission_x - px) * rscale;
    var gdy = (mission_y - py) * rscale;
    var gd = point_distance(0, 0, gdx, gdy);
    if (gd > rr - 5) { gdx *= (rr - 5) / gd; gdy *= (rr - 5) / gd; }
    draw_set_color(c_yellow);
    draw_circle(rcx + gdx, rcy + gdy, 4, false);
}
if (mission_on && mission_kind == "hit") {
    var rt = noone;
    with (obj_pedestrian) if (is_target) rt = id;
    if (rt != noone) {
        var tdx = (rt.x - px) * rscale;
        var tdy = (rt.y - py) * rscale;
        var td = point_distance(0, 0, tdx, tdy);
        if (td > rr - 5) { tdx *= (rr - 5) / td; tdy *= (rr - 5) / td; }
        draw_set_color((current_time div 200) mod 2 == 0 ? c_red : c_white);
        draw_circle(rcx + tdx, rcy + tdy, 4, false);
    }
}
if (mission_on && mission_kind == "steal" && instance_exists(steal_target) && !(in_vehicle && current_vehicle == steal_target)) {
    var sdx = (steal_target.x - px) * rscale;
    var sdy = (steal_target.y - py) * rscale;
    var sd = point_distance(0, 0, sdx, sdy);
    if (sd > rr - 5) { sdx *= (rr - 5) / sd; sdy *= (rr - 5) / sd; }
    draw_set_color(c_yellow);
    draw_circle(rcx + sdx, rcy + sdy, 4, true);
}
draw_set_color(c_yellow);
var pdir = (in_vehicle && instance_exists(current_vehicle)) ? current_vehicle.image_angle : image_angle;
draw_triangle(rcx + lengthdir_x(6, pdir), rcy + lengthdir_y(6, pdir),
    rcx + lengthdir_x(4, pdir + 140), rcy + lengthdir_y(4, pdir + 140),
    rcx + lengthdir_x(4, pdir - 140), rcy + lengthdir_y(4, pdir - 140), false);
draw_set_color(c_white);
draw_circle(rcx, rcy, rr + 4, true);
draw_set_halign(fa_center);
draw_set_color(c_white);
draw_text(rcx, rcy - rr - 2, "N");
draw_set_halign(fa_left);

// Objective arrow at the edge of the screen, pointing to the goal or the hit target.
var ax_t = undefined;
var ay_t = undefined;
if (mission_on && (mission_kind == "deliver" || mission_kind == "steal")) { ax_t = mission_x; ay_t = mission_y; }
if (mission_on && mission_kind == "hit") {
    var tgt = noone;
    with (obj_pedestrian) if (is_target) tgt = id;
    if (tgt != noone) { ax_t = tgt.x; ay_t = tgt.y; }
}
if (ax_t != undefined) {
    var cam = view_camera[0];
    var sx = (ax_t - camera_get_view_x(cam)) * gw / camera_get_view_width(cam);
    var sy = (ay_t - camera_get_view_y(cam)) * gh / camera_get_view_height(cam);
    if (sx < 30 || sx > gw - 30 || sy < 30 || sy > gh - 30) {
        var dir = point_direction(gw / 2, gh / 2, sx, sy);
        var ex = clamp(sx, 40, gw - 40);
        var ey = clamp(sy, 40, gh - 40);
        draw_set_color(c_yellow);
        draw_triangle(ex + lengthdir_x(16, dir), ey + lengthdir_y(16, dir),
            ex + lengthdir_x(12, dir + 140), ey + lengthdir_y(12, dir + 140),
            ex + lengthdir_x(12, dir - 140), ey + lengthdir_y(12, dir - 140), false);
    }
}

if (district_timer > 0 && !game_over) {
    draw_set_halign(fa_center);
    draw_set_alpha(min(1, district_timer / 30));
    draw_set_color(c_black);
    draw_text_transformed(gw / 2 + 2, gh - 112, district, 2, 2, 0);
    draw_set_color(c_white);
    draw_text_transformed(gw / 2, gh - 114, district, 2, 2, 0);
    draw_set_alpha(1);
}
if (radio_timer > 0 && in_vehicle && !game_over) {
    draw_set_halign(fa_right);
    draw_set_alpha(min(1, radio_timer / 30));
    draw_set_color(c_yellow);
    draw_text_transformed(gw - 16, 222, radio_text, 1.3, 1.3, 0);
    draw_set_alpha(1);
}
if (in_vehicle && instance_exists(current_vehicle) && current_vehicle.burning > 0 && !game_over) {
    draw_set_halign(fa_center);
    draw_set_color((current_time div 200) mod 2 == 0 ? c_red : c_orange);
    draw_text_transformed(gw / 2, 120, "L'auto sta per esplodere! Esci!", 1.5, 1.5, 0);
}
if (alive && health > 0 && health < 25 && !game_over) {
    draw_set_alpha(0.12 + 0.1 * (0.5 + 0.5 * sin(current_time / 150)));
    draw_set_color(c_red);
    draw_rectangle(0, 0, gw, gh, false);
    draw_set_alpha(1);
}
if (game_over) {
    draw_set_halign(fa_center);
    draw_set_color(c_red);
    draw_text_transformed(gw / 2, gh / 2 - 30, "GAME OVER", 3, 3, 0);
    draw_set_color(c_white);
    draw_text_transformed(gw / 2, gh / 2 + 20, "Uccisioni: " + string(kills) + "    Soldi: $" + string(cash) + "    Lavori: " + string(jobs_done), 1.4, 1.4, 0);
    draw_text_transformed(gw / 2, gh / 2 + 50, "Premi R per ricominciare", 1.4, 1.4, 0);
    draw_text(gw / 2, gh / 2 + 78, "Record: $" + string(best_cash));
}
draw_set_halign(fa_left);
draw_set_color(c_white);
draw_text(16, gh - 28, "Frecce muovi/guida   Invio auto   Mouse spara   Tab o 1-5 arma   Ctrl pugno   Spazio freno a mano   F telefono   H clacson   Shift corri   C radio   P pausa   F11 schermo intero   M audio");

// Lightning flash.
if (lightning > 0) {
    draw_set_alpha(0.12 * lightning);
    draw_set_color(c_white);
    draw_rectangle(0, 0, display_get_gui_width(), display_get_gui_height(), false);
    draw_set_alpha(1);
}

// Crosshair at the mouse position.
if (alive && !game_over) {
    var cx = mouse_x - camera_get_view_x(view_camera[0]);
    var cy = mouse_y - camera_get_view_y(view_camera[0]);
    cx *= gw / camera_get_view_width(view_camera[0]);
    cy *= gh / camera_get_view_height(view_camera[0]);
    var over_target = position_meeting(mouse_x, mouse_y, obj_pedestrian) || position_meeting(mouse_x, mouse_y, obj_cop);
    draw_set_color(over_target ? c_red : c_white);
    draw_circle(cx, cy, 9, true);
    draw_line(cx - 13, cy, cx - 5, cy);
    draw_line(cx + 5, cy, cx + 13, cy);
    draw_line(cx, cy - 13, cx, cy - 5);
    draw_line(cx, cy + 5, cx, cy + 13);
}

// Arrest progress while an officer holds the player.
if (arrest_timer > 0 && alive && !game_over) {
    var aw = 160;
    var ax = gw * 0.5 - aw * 0.5;
    var ay = gh - 70;
    draw_set_color(c_black);
    draw_rectangle(ax - 2, ay - 2, ax + aw + 2, ay + 14, false);
    draw_set_color(make_color_rgb(80, 140, 255));
    draw_rectangle(ax, ay, ax + aw * clamp(arrest_timer / 45, 0, 1), ay + 12, false);
    draw_set_halign(fa_center);
    draw_set_color(c_white);
    draw_set_halign(fa_left);
}

// White flash from a nearby explosion.
if (boom_flash > 0) {
    draw_set_alpha(boom_flash / 6 * 0.35);
    draw_set_color(c_white);
    draw_rectangle(0, 0, display_get_gui_width(), display_get_gui_height(), false);
    draw_set_alpha(1);
}

// Grey overlay and message while dead or arrested, before respawning.
if (!alive && !game_over) {
    draw_set_alpha(0.35);
    draw_set_color(c_black);
    draw_rectangle(0, 0, display_get_gui_width(), display_get_gui_height(), false);
    draw_set_alpha(1);
    draw_set_halign(fa_center);
    draw_set_color(c_black);
    draw_text_transformed(gw / 2 + 2, gh / 2 - 28, "SEI A TERRA", 3, 3, 0);
    draw_set_color(make_color_rgb(230, 60, 50));
    draw_text_transformed(gw / 2, gh / 2 - 30, "SEI A TERRA", 3, 3, 0);
    draw_set_halign(fa_left);
    draw_set_color(c_white);
}

if (paused) {
    var pw = display_get_gui_width();
    var ph = display_get_gui_height();
    draw_set_alpha(0.55);
    draw_set_color(c_black);
    draw_rectangle(0, 0, pw, ph, false);
    draw_set_alpha(1);
    draw_set_halign(fa_center);
    draw_set_valign(fa_middle);
    draw_set_color(c_white);
    draw_text_transformed(pw / 2, ph / 2 - 10, "PAUSA", 3, 3, 0);
    draw_text(pw / 2, ph / 2 + 36, "Premi P per riprendere");
    draw_set_halign(fa_left);
    draw_set_valign(fa_top);
}

if (muted) {
    draw_set_halign(fa_center);
    draw_set_color(c_white);
    draw_text(display_get_gui_width() / 2, 34, "Audio disattivato");
    draw_set_halign(fa_left);
}
