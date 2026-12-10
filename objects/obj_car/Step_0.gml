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
    if (accel_input != 0) vel = clamp(vel + accel_input * accel, -max_speed * 0.45, max_speed);
    else vel *= 0.96;
    if (abs(vel) > 0.2) image_angle += turn_input * handling * sign(vel);
} else if (is_police && instance_exists(obj_player) && obj_player.wanted_level > 0 && obj_player.alive) {
    var want = point_direction(x, y, obj_player.x, obj_player.y);
    var diff = angle_difference(want, image_angle);
    image_angle += clamp(diff, -3.2, 3.2);
    vel = min(max_speed + 1.2, vel + 0.2);
    if (point_distance(x, y, obj_player.x, obj_player.y) < 40) obj_player.health -= 0.45;
} else if (ai) {
    if (vel < 2.2) vel += 0.05;
    if (place_meeting(x + lengthdir_x(56, image_angle), y + lengthdir_y(56, image_angle), obj_building) || irandom(160) == 0) {
        image_angle += choose(-90, 90);
        vel *= 0.5;
    }
} else {
    vel *= 0.97;
}

direction = image_angle;
var nx = x + lengthdir_x(vel, direction);
var ny = y + lengthdir_y(vel, direction);
if (place_meeting(nx, y, obj_building)) vel *= -0.4;
else x = nx;
if (place_meeting(x, ny, obj_building)) vel *= -0.4;
else y = ny;
