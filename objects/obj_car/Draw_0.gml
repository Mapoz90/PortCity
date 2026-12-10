// Shadow, down and to the right like the buildings.
draw_sprite_ext(sprite_index, image_index, x + 5, y + 6, image_xscale, image_yscale, image_angle, c_black, 0.3);
// Damaged cars look darker and dirtier.
var dmg_tint = clamp(health / max_health, 0, 1);
if (dmg_tint < 0.7) image_blend = merge_color(make_color_rgb(120, 105, 95), c_white, dmg_tint / 0.7);
else if (!(instance_exists(obj_player) && obj_player.mission_on && obj_player.mission_kind == "steal" && obj_player.steal_target == id)) image_blend = c_white;
draw_self();
image_blend = c_white;
// Headlights on the car the player is driving, and on moving traffic at night.
var night = false;
if (instance_exists(obj_player)) {
    var phase = obj_player.day_time / (60 * 240);
    night = clamp((0.5 - 0.5 * cos(phase * 2 * pi)) * 1.3 - 0.25, 0, 0.55) > 0.15;
}
if ((driver != noone && instance_exists(obj_player) && driver == obj_player.id) || (night && abs(vel) > 0.3)) {
    var fx = x + lengthdir_x(24, image_angle);
    var fy = y + lengthdir_y(24, image_angle);
    gpu_set_blendmode(bm_add);
    draw_set_alpha(0.18);
    draw_set_color(make_color_rgb(255, 240, 180));
    for (var side = -1; side <= 1; side += 2) {
        var hx = fx + lengthdir_x(6 * side, image_angle + 90);
        var hy = fy + lengthdir_y(6 * side, image_angle + 90);
        draw_triangle(hx, hy,
            hx + lengthdir_x(90, image_angle + 14 * side) + lengthdir_x(18, image_angle + 90 * side),
            hy + lengthdir_y(90, image_angle + 14 * side) + lengthdir_y(18, image_angle + 90 * side),
            hx + lengthdir_x(90, image_angle), hy + lengthdir_y(90, image_angle), false);
    }
    draw_set_alpha(1);
    gpu_set_blendmode(bm_normal);
    draw_set_color(c_white);
}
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

// Red brake lights at the rear.
if (braking) {
    var bx = x - lengthdir_x(22, image_angle);
    var by = y - lengthdir_y(22, image_angle);
    draw_set_color(make_color_rgb(255, 40, 30));
    for (var side = -1; side <= 1; side += 2) {
        draw_circle(bx + lengthdir_x(6 * side, image_angle + 90), by + lengthdir_y(6 * side, image_angle + 90), 2.2, false);
    }
    draw_set_color(c_white);
}

// White reversing lights while backing up.
if (vel < -0.3) {
    var vx = x - lengthdir_x(22, image_angle);
    var vy = y - lengthdir_y(22, image_angle);
    draw_set_color(make_color_rgb(245, 245, 230));
    for (var side = -1; side <= 1; side += 2) {
        draw_circle(vx + lengthdir_x(9 * side, image_angle + 90), vy + lengthdir_y(9 * side, image_angle + 90), 2, false);
    }
    draw_set_color(c_white);
}

// Dim red tail lights on moving traffic at night.
if (night && abs(vel) > 0.3 && !braking) {
    var tx = x - lengthdir_x(22, image_angle);
    var ty = y - lengthdir_y(22, image_angle);
    draw_set_color(make_color_rgb(190, 30, 25));
    for (var side = -1; side <= 1; side += 2) {
        draw_circle(tx + lengthdir_x(6 * side, image_angle + 90), ty + lengthdir_y(6 * side, image_angle + 90), 1.6, false);
    }
    draw_set_color(c_white);
}

// Orange indicators blink on the side the player is steering towards.
if (signal != 0 && driver != noone && (current_time div 250) mod 2 == 0) {
    var ix = x - lengthdir_x(20, image_angle);
    var iy = y - lengthdir_y(20, image_angle);
    draw_set_color(c_orange);
    draw_circle(ix + lengthdir_x(9 * signal, image_angle + 90), iy + lengthdir_y(9 * signal, image_angle + 90), 2.2, false);
    var fx2 = x + lengthdir_x(22, image_angle);
    var fy2 = y + lengthdir_y(22, image_angle);
    draw_circle(fx2 + lengthdir_x(9 * signal, image_angle + 90), fy2 + lengthdir_y(9 * signal, image_angle + 90), 2.2, false);
    draw_set_color(c_white);
}

// Police cars sweep a searchlight at night while chasing.
if (is_police && instance_exists(obj_player) && obj_player.wanted_level > 0) {
    var phase = obj_player.day_time / (60 * 240);
    var dark = clamp((0.5 - 0.5 * cos(phase * 2 * pi)) * 1.3 - 0.25, 0, 0.55);
    if (dark > 0.15) {
        var sweep = image_angle + sin(current_time / 400 + x) * 25;
        var sx = x + lengthdir_x(24, image_angle);
        var sy = y + lengthdir_y(24, image_angle);
        gpu_set_blendmode(bm_add);
        draw_set_alpha(dark * 0.45);
        draw_set_color(make_color_rgb(220, 230, 255));
        draw_triangle(sx, sy,
            sx + lengthdir_x(150, sweep - 10), sy + lengthdir_y(150, sweep - 10),
            sx + lengthdir_x(150, sweep + 10), sy + lengthdir_y(150, sweep + 10), false);
        draw_set_alpha(1);
        gpu_set_blendmode(bm_normal);
        draw_set_color(c_white);
    }
}

// Yellow marker above the car wanted by a steal job.
if (instance_exists(obj_player) && obj_player.mission_on && obj_player.mission_kind == "steal" && obj_player.steal_target == id && obj_player.current_vehicle != id) {
    var bob = sin(current_time / 150) * 3;
    draw_set_color(c_yellow);
    draw_triangle(x - 7, y - 46 + bob, x + 7, y - 46 + bob, x, y - 34 + bob, false);
    draw_set_color(c_white);
}
