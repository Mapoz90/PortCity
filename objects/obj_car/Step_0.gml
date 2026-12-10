if (health <= 0) {
    if (instance_exists(obj_player) && driver == obj_player.id && obj_player.in_vehicle) {
        obj_player.health -= 30;
        obj_player.in_vehicle = false;
        obj_player.visible = true;
        obj_player.x = x;
        obj_player.y = y;
        obj_player.current_vehicle = noone;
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
    instance_destroy();
    exit;
}

var driven = (instance_exists(obj_player) && driver == obj_player.id && obj_player.in_vehicle && obj_player.current_vehicle == id);

if (driven) {
    var accel_input = keyboard_check(vk_up) - keyboard_check(vk_down);
    var turn_input = keyboard_check(vk_right) - keyboard_check(vk_left);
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
    if (place_meeting(x + lengthdir_x(56, image_angle), y + lengthdir_y(56, image_angle), obj_building) || irandom(160) == 0) {
        image_angle += choose(-90, 90);
        vel *= 0.5;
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
move_dir += angle_difference(image_angle, move_dir) * grip;
if (abs(angle_difference(image_angle, move_dir)) > 70) move_dir = image_angle + 70 * sign(angle_difference(move_dir, image_angle));
direction = move_dir;
var nx = x + lengthdir_x(vel, direction);
var ny = y + lengthdir_y(vel, direction);
if (place_meeting(nx, y, obj_building)) vel *= -0.4;
else x = nx;
if (place_meeting(x, ny, obj_building)) vel *= -0.4;
else y = ny;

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
