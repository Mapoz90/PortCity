if (health <= 0) {
    if (instance_exists(obj_player) && driver == obj_player.id && obj_player.in_vehicle) {
        obj_player.health -= 30;
        obj_player.in_vehicle = false;
        obj_player.visible = true;
        obj_player.x = x;
        obj_player.y = y;
        obj_player.current_vehicle = noone;
    }
    audio_play_sound(snd_explosion, 5, false);
    if (instance_exists(obj_player)) { obj_player.shake = max(obj_player.shake, 10); if (point_distance(obj_player.x, obj_player.y, x, y) < 300) obj_player.boom_flash = 6; }
    if (engine_snd != -1) audio_stop_sound(engine_snd);
    if (siren_snd != -1) audio_stop_sound(siren_snd);
    // Blowing up a police car is a crime if the player is close enough to be blamed.
    if (is_police && instance_exists(obj_player) && obj_player.alive && point_distance(obj_player.x, obj_player.y, x, y) < 400) {
        obj_player.wanted_level = min(6, obj_player.wanted_level + 1);
        obj_player.wanted_cool = 0;
    }
    // Scorch mark left on the road.
    if (instance_exists(obj_city) && surface_exists(obj_city.skid_surface)) {
        surface_set_target(obj_city.skid_surface);
        draw_set_alpha(0.55);
        draw_set_color(make_color_rgb(18, 16, 15));
        draw_circle(x, y, 26, false);
        draw_set_alpha(0.35);
        draw_circle(x, y, 36, false);
        draw_set_alpha(1);
        draw_set_color(c_white);
        surface_reset_target();
    }
    // Debris and flames thrown out by the blast.
    for (var db = 0; db < 7; db++) {
        var bit = instance_create_layer(x, y, "Instances", obj_fx);
        bit.sprite_index = spr_spark;
        bit.image_blend = choose(make_color_rgb(60, 55, 50), make_color_rgb(120, 110, 100), c_orange);
        bit.image_angle = irandom(360);
        bit.direction = irandom(360);
        bit.speed = 2 + random(3);
        bit.fx_life = 18 + irandom(12);
        bit.fx_fade = true;
    }
    var boom = instance_create_layer(x, y, "Instances", obj_fx);
    boom.sprite_index = spr_explosion;
    boom.image_angle = irandom(360);
    boom.fx_life = 28;
    for (var sm = 0; sm < 4; sm++) {
        var puff = instance_create_layer(x + irandom_range(-14, 14), y + irandom_range(-14, 14), "Instances", obj_fx);
        puff.sprite_index = spr_smoke;
        puff.fx_life = 40 + irandom(20);
        puff.fx_rise = 0.3;
        puff.fx_grow = 0.02;
        puff.fx_fade = true;
        puff.depth = -40;
    }
    // The blast hurts people, officers and other cars nearby.
    var ex = x, ey = y;
    with (obj_pedestrian) if (point_distance(x, y, ex, ey) < 70) health -= 80;
    with (obj_pedestrian) if (point_distance(x, y, ex, ey) >= 70 && point_distance(x, y, ex, ey) < 280) scared = max(scared, 150);
    with (obj_cop) if (point_distance(x, y, ex, ey) < 70) health -= 80;
    with (obj_car) if (id != other.id && point_distance(x, y, ex, ey) < 80) health -= 50;
    if (instance_exists(obj_player) && !obj_player.in_vehicle && point_distance(obj_player.x, obj_player.y, x, y) < 70 && !(driver == obj_player.id)) {
        obj_player.health -= 30;
    }
    // Burnt-out wreck stays for a while.
    var wreck = instance_create_layer(x, y, "Instances", obj_fx);
    wreck.sprite_index = sprite_index;
    wreck.image_angle = image_angle;
    wreck.image_blend = make_color_rgb(55, 50, 48);
    wreck.image_speed = 0;
    wreck.depth = 80;
    wreck.fx_life = 60 * 20;
    wreck.fx_fade = true;
    instance_destroy();
    exit;
}

var driven = (instance_exists(obj_player) && driver == obj_player.id && obj_player.in_vehicle && obj_player.current_vehicle == id);

if (driven) {
    var accel_input = keyboard_check(vk_up) - keyboard_check(vk_down);
    var turn_input = keyboard_check(vk_right) - keyboard_check(vk_left);
    signal = turn_input;
    var handbrake = keyboard_check(vk_space);
    if (accel_input != 0) vel = clamp(vel + accel_input * accel, -max_speed * 0.45, max_speed);
    else vel *= handbrake ? 0.93 : 0.96;
    // Handbrake: sharper steering, the car keeps sliding along its old direction.
    if (abs(vel) > 0.2) image_angle += turn_input * handling * (handbrake ? 1.7 : 1) * sign(vel);
    skid = handbrake && abs(vel) > 2.5;
} else if (is_police && instance_exists(obj_player) && obj_player.wanted_level > 0 && obj_player.alive) {
    var want = point_direction(x, y, obj_player.x, obj_player.y);
    var diff = angle_difference(want, image_angle);
    image_angle += clamp(diff, -3.2, 3.2);
    vel = min(max_speed + 1.2, vel + 0.2);
    if (point_distance(x, y, obj_player.x, obj_player.y) < 40) obj_player.health -= 0.45;
} else if (ai) {
    if (panic > 0) {
        // Hit or shot: the driver speeds away for a while.
        panic--;
        vel = min(max_speed + 1.5, vel + 0.15);
    } else if (vel < 2.2) vel += 0.05;
    var ahead = instance_place(x + lengthdir_x(50, image_angle), y + lengthdir_y(50, image_angle), obj_car);
    if (ahead != noone && ahead != id) {
        vel *= 0.8; // keep distance from the car in front
    }
    // Brake for someone crossing in front.
    var ped_ahead = instance_place(x + lengthdir_x(40, image_angle), y + lengthdir_y(40, image_angle), obj_pedestrian);
    if (ped_ahead != noone && panic <= 0) vel *= 0.6;
    // Stay on the road grid: drive straight along the lane, turn only at junctions.
    var head = (round(image_angle / 90) * 90 + 360) mod 360;
    image_angle = head;
    var horiz = (head == 0 || head == 180);
    var lane_pos = horiz ? y : x;
    var lane_base = horiz ? 511 : 45;
    var lane_n = clamp(round((lane_pos - lane_base) / 520), 0, 5);
    var lane_c = lane_base + lane_n * 520;
    // Right-hand traffic: keep to the right side of the road centre.
    var side = (head == 0 || head == 270) ? 26 : -26;
    var target = lane_c + side;
    if (abs(lane_pos - target) > 1.5) {
        var fix = clamp(target - lane_pos, -1.2, 1.2);
        if (horiz) y += fix; else x += fix;
    }
    var cross_base = horiz ? 45 : 511;
    var cross_pos = horiz ? x : y;
    var cross_n = clamp(round((cross_pos - cross_base) / 520), 0, 5);
    var cross_c = cross_base + cross_n * 520;
    var step_len = max(abs(vel), 1);
    var passed = (head == 0 || head == 90) ? (cross_pos >= cross_c - step_len && cross_pos - step_len < cross_c) : (cross_pos <= cross_c + step_len && cross_pos + step_len > cross_c);
    if (passed && irandom(2) == 0) {
        var turn = choose(-90, 90);
        var nh = (head + turn + 360) mod 360;
        // Don't turn into the edge of the map.
        var tx = cross_c;
        var ty = lane_c;
        var ok_turn = true;
        if (horiz && ((nh == 90 && ty < 300) || (nh == 270 && ty > room_height - 300))) ok_turn = false;
        if (!horiz && ((nh == 0 && tx < 300) || (nh == 180 && tx > room_width - 300))) ok_turn = false;
        if (ok_turn) {
            image_angle = nh;
            move_dir = nh;
            if (horiz) x = cross_c; else y = cross_c;
            vel *= 0.7;
        }
    }
    // Leaving the map: turn back.
    if (x < -40 || y < -40 || x > room_width + 40 || y > room_height + 40) {
        image_angle = (head + 180) mod 360;
        move_dir = image_angle;
        x = clamp(x, 0, room_width);
        y = clamp(y, 0, room_height);
    }
} else {
    vel *= 0.97;
}

// Slide: travel direction follows the facing, slowly while the handbrake is held.
// The spawn code sets image_angle after Create, so sync the travel direction once.
if (!move_ready) {
    move_dir = image_angle;
    move_ready = true;
}
var grip = skid ? 0.07 : 0.3;
// Wet roads are a bit more slippery.
if (instance_exists(obj_player) && obj_player.raining) grip *= 0.7;
move_dir += angle_difference(image_angle, move_dir) * grip;
if (abs(angle_difference(image_angle, move_dir)) > 70) move_dir = image_angle + 70 * sign(angle_difference(move_dir, image_angle));
direction = move_dir;
var nx = x + lengthdir_x(vel, direction);
var ny = y + lengthdir_y(vel, direction);
var wall_hit = false;
if (place_meeting(nx, y, obj_building)) { if (abs(vel) > 4) wall_hit = true; vel *= -0.4; }
else x = nx;
if (place_meeting(x, ny, obj_building)) { if (abs(vel) > 4) wall_hit = true; vel *= -0.4; }
else y = ny;
// Hard crashes into buildings damage the car.
if (wall_hit && hit_cd <= 0) {
    hit_cd = 15;
    health -= 6;
    if (!audio_is_playing(snd_crash)) audio_play_sound(snd_crash, 3, false);
    var ws = instance_create_layer(x + lengthdir_x(20, image_angle), y + lengthdir_y(20, image_angle), "Instances", obj_fx);
    ws.sprite_index = spr_spark;
    ws.fx_life = 8;
    if (driven && instance_exists(obj_player)) obj_player.shake = max(obj_player.shake, 5);
}

// Car against car: push apart, bounce, damage both.
if (hit_cd > 0) hit_cd--;
var other = instance_place(x, y, obj_car);
if (other != noone && other != id) {
    var away = point_direction(other.x, other.y, x, y);
    if (other.x == x && other.y == y) away = image_angle + 90;
    var impact = abs(vel) + abs(other.vel);
    var push = 1.5 + min(3, impact * 0.3);
    if (!place_meeting(x + lengthdir_x(push, away), y, obj_building)) x += lengthdir_x(push, away);
    if (!place_meeting(x, y + lengthdir_y(push, away), obj_building)) y += lengthdir_y(push, away);
    if (!place_meeting(other.x - lengthdir_x(push, away), other.y, obj_building)) other.x -= lengthdir_x(push, away);
    if (!place_meeting(other.x, other.y - lengthdir_y(push, away), obj_building)) other.y -= lengthdir_y(push, away);
    if (hit_cd <= 0 && impact > 1.5) {
        hit_cd = 12;
        other.hit_cd = 12;
        var dmg = (impact - 1.5) * 3;
        health -= dmg;
        other.health -= dmg * 0.8;
        if (ai) panic = 60 * 6;
        if (other.ai) other.panic = 60 * 6;
        for (var sp = 0; sp < 3; sp++) {
            var spark = instance_create_layer((x + other.x) * 0.5, (y + other.y) * 0.5, "Instances", obj_fx);
            spark.sprite_index = spr_spark;
            spark.image_angle = irandom(360);
            spark.fx_life = 8;
            if (!audio_is_playing(snd_crash)) audio_play_sound(snd_crash, 3, false);
            if (instance_exists(obj_player) && (driven || other.driver == obj_player.id)) obj_player.shake = max(obj_player.shake, min(8, impact));
        }
        // Ramming someone is a crime.
        if (driven && instance_exists(obj_player)) {
            obj_player.wanted_level = min(6, obj_player.wanted_level + (impact > 5 ? 1 : 0));
        }
    }
    vel *= 0.5;
    other.vel *= 0.5;
}

// Damage: smoke when hurt, fire when nearly destroyed, then it explodes.
if (smoke_cd > 0) smoke_cd--;
if (health < max_health * 0.5 && smoke_cd <= 0) {
    smoke_cd = (health < max_health * 0.25) ? 5 : 12;
    var puff = instance_create_layer(x + lengthdir_x(18, image_angle), y + lengthdir_y(18, image_angle), "Instances", obj_fx);
    puff.sprite_index = (health < max_health * 0.25) ? spr_fire : spr_smoke;
    puff.depth = -20;
    puff.fx_life = (health < max_health * 0.25) ? 14 : 30;
    puff.fx_rise = 0.4;
    puff.fx_fade = true;
}
if (health < max_health * 0.2) {
    burning++;
    if (burning > 60 * 4) health = 0;
} else burning = 0;
var wear = clamp(1 - health / max_health, 0, 1);
image_blend = merge_color(c_white, make_color_rgb(70, 60, 55), wear * 0.75);

// Run over pedestrians at speed.
if (abs(vel) > 2) {
    var ped_hit = instance_place(x + lengthdir_x(vel, direction), y + lengthdir_y(vel, direction), obj_pedestrian);
    if (ped_hit != noone) {
        ped_hit.health = 0;
        if (driven && !audio_is_playing(snd_punch)) audio_play_sound(snd_punch, 3, false);
        var stain = instance_create_layer(ped_hit.x, ped_hit.y, "Instances", obj_fx);
        stain.sprite_index = spr_blood;
        stain.image_angle = irandom(360);
        stain.depth = 80;
        stain.fx_life = 60 * 12;
        stain.fx_fade = true;
        if (driven && instance_exists(obj_player)) {
            obj_player.wanted_level = min(6, obj_player.wanted_level + 1);
            obj_player.wanted_cool = 0;
        }
    }
}

// Run over officers at speed.
if (abs(vel) > 2) {
    var cop_run = instance_place(x + lengthdir_x(vel, direction), y + lengthdir_y(vel, direction), obj_cop);
    if (cop_run != noone) {
        cop_run.health = 0;
        if (driven && instance_exists(obj_player)) {
            obj_player.wanted_level = min(6, obj_player.wanted_level + 2);
            obj_player.wanted_cool = 0;
        }
    }
}

// Tyre marks behind the rear wheels while skidding or after a hard hit.
if (skid && instance_exists(obj_city) && surface_exists(obj_city.skid_surface)) {
    surface_set_target(obj_city.skid_surface);
    draw_set_alpha(0.45);
    draw_set_color(c_black);
    for (var side = -1; side <= 1; side += 2) {
        var ox = lengthdir_x(-12, move_dir) + lengthdir_x(7 * side, move_dir + 90);
        var oy = lengthdir_y(-12, move_dir) + lengthdir_y(7 * side, move_dir + 90);
        var px0 = prev_mark_x + lengthdir_x(-12, move_dir) + lengthdir_x(7 * side, move_dir + 90);
        var py0 = prev_mark_y + lengthdir_y(-12, move_dir) + lengthdir_y(7 * side, move_dir + 90);
        if (point_distance(prev_mark_x, prev_mark_y, x, y) < 40) draw_line_width(px0, py0, x + ox, y + oy, 3);
    }
    draw_set_alpha(1);
    draw_set_color(c_white);
    surface_reset_target();
    if (driver != noone && driver == obj_player.id && !audio_is_playing(snd_skid)) audio_play_sound(snd_skid, 2, false);
}
prev_mark_x = x;
prev_mark_y = y;

// Engine sound while the player drives, pitched by speed.
if (driver != noone && instance_exists(obj_player) && driver == obj_player.id) {
    if (engine_snd == -1 || !audio_is_playing(engine_snd)) engine_snd = audio_play_sound(snd_engine, 1, true);
    audio_sound_pitch(engine_snd, 0.7 + min(1.2, abs(vel) * 0.14));
} else if (engine_snd != -1) {
    audio_stop_sound(engine_snd);
    engine_snd = -1;
}
// Siren on chasing police cars.
if (is_police && instance_exists(obj_player) && obj_player.wanted_level > 0 && point_distance(x, y, obj_player.x, obj_player.y) < 900) {
    if (siren_snd == -1 || !audio_is_playing(siren_snd)) siren_snd = audio_play_sound(snd_siren, 1, true);
} else if (siren_snd != -1) {
    audio_stop_sound(siren_snd);
    siren_snd = -1;
}

// Brake lights: slowing down, reversing, or the handbrake.
var vel_before = prev_vel;
braking = (vel < prev_vel - 0.02 && vel > 0) || vel < -0.3 || (driven && keyboard_check(vk_space));
prev_vel = vel;

// Tyre smoke while skidding.
if (tyre_smoke_cd > 0) tyre_smoke_cd--;
if (skid && tyre_smoke_cd <= 0) {
    tyre_smoke_cd = 4;
    var puff = instance_create_layer(x - lengthdir_x(14, move_dir), y - lengthdir_y(14, move_dir), "Instances", obj_fx);
    puff.sprite_index = spr_smoke;
    puff.image_xscale = 0.45;
    puff.image_yscale = 0.45;
    puff.image_alpha = 0.6;
    puff.fx_life = 22;
    puff.fx_grow = 0.03;
    puff.fx_fade = true;
    puff.depth = 60;
}

// Exhaust puffs while accelerating.
if (exhaust_cd > 0) exhaust_cd--;
if (vel > vel_before + 0.02 && abs(vel) > 0.5 && exhaust_cd <= 0) {
    exhaust_cd = 10;
    var ex = instance_create_layer(x - lengthdir_x(24, image_angle), y - lengthdir_y(24, image_angle), "Instances", obj_fx);
    ex.sprite_index = spr_smoke;
    ex.image_xscale = 0.3;
    ex.image_yscale = 0.3;
    ex.image_alpha = 0.45;
    ex.fx_life = 18;
    ex.fx_grow = 0.02;
    ex.fx_fade = true;
    ex.depth = 60;
}


// Spray kicked up from wet roads while it rains.
if (instance_exists(obj_player) && obj_player.raining && abs(vel) > 3 && irandom(2) == 0) {
    var spray = instance_create_layer(x - lengthdir_x(20, image_angle) + irandom_range(-8, 8), y - lengthdir_y(20, image_angle) + irandom_range(-8, 8), "Instances", obj_fx);
    spray.sprite_index = spr_smoke;
    spray.image_blend = make_color_rgb(170, 190, 210);
    spray.image_xscale = 0.25;
    spray.image_yscale = 0.25;
    spray.image_alpha = 0.5;
    spray.fx_life = 12;
    spray.fx_grow = 0.03;
    spray.fx_fade = true;
    spray.depth = 70;
}

// Traffic honks at the player standing in front of it.
if (honk_cd > 0) honk_cd--;
if (ai && instance_exists(obj_player) && obj_player.alive && !obj_player.in_vehicle && honk_cd <= 0) {
    if (point_distance(x, y, obj_player.x, obj_player.y) < 70 && abs(angle_difference(point_direction(x, y, obj_player.x, obj_player.y), image_angle)) < 40) {
        honk_cd = 60 * 4;
        if (!audio_is_playing(snd_horn)) audio_play_sound(snd_horn, 2, false);
    }
}

// Running over the player on foot: damage and a knock away from the car.
if (abs(vel) > 1.5 && instance_exists(obj_player) && obj_player.alive && !obj_player.in_vehicle && obj_player.runover_cd <= 0 && point_distance(x, y, obj_player.x, obj_player.y) < 24) {
    obj_player.runover_cd = 30;
    obj_player.health -= abs(vel) * 3;
    var kdir = point_direction(x, y, obj_player.x, obj_player.y);
    var kx = obj_player.x + lengthdir_x(18, kdir);
    var ky = obj_player.y + lengthdir_y(18, kdir);
    if (!obj_player.place_meeting(kx, ky, obj_building)) {
        obj_player.x = kx;
        obj_player.y = ky;
    }
    obj_player.shake = max(obj_player.shake, 6);
    if (!audio_is_playing(snd_crash)) audio_play_sound(snd_crash, 3, false);
    vel *= 0.6;
}
