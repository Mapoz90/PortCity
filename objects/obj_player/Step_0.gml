if (!alive) exit;

if (fire_cd > 0) fire_cd--;

// Wanted decays if you stay quiet
if (wanted_level > 0) {
    wanted_cool++;
    if (wanted_cool > 60 * (8 + wanted_level * 4)) {
        wanted_level--;
        wanted_cool = 0;
    }
} else wanted_cool = 0;

var px = x;
var py = y;
if (in_vehicle && instance_exists(current_vehicle)) {
    px = current_vehicle.x;
    py = current_vehicle.y;
    x = px;
    y = py;
}

if (!in_vehicle) {
    var h = keyboard_check(vk_right) - keyboard_check(vk_left);
    var v = keyboard_check(vk_down) - keyboard_check(vk_up);
    var nx = x;
    var ny = y;
    if (h != 0 || v != 0) {
        var dir = point_direction(0, 0, h, v);
        image_angle = dir;
        direction = dir;
        nx = x + lengthdir_x(move_speed, dir);
        ny = y + lengthdir_y(move_speed, dir);
    }
    if (!place_meeting(nx, y, obj_building)) x = nx;
    if (!place_meeting(x, ny, obj_building)) y = ny;
    speed = 0;

    if (keyboard_check_pressed(vk_enter)) {
        var car = instance_nearest(x, y, obj_car);
        if (car != noone && point_distance(x, y, car.x, car.y) < 48 && car.driver == noone && car.health > 0) {
            in_vehicle = true;
            current_vehicle = car;
            car.driver = id;
            car.ai = false;
            visible = false;
        }
    }

    if (mouse_check_button(mb_left) && fire_cd <= 0 && ammo > 0) {
        var b = instance_create_layer(x, y, "Instances", obj_bullet);
        b.direction = point_direction(x, y, mouse_x, mouse_y);
        b.image_angle = b.direction;
        b.owner = id;
        ammo--;
        fire_cd = 8;
        wanted_level = min(6, wanted_level + 1);
        wanted_cool = 0;
    }
} else {
    if (keyboard_check_pressed(vk_enter) && instance_exists(current_vehicle)) {
        var leave = current_vehicle;
        in_vehicle = false;
        leave.driver = noone;
        leave.ai = !leave.is_police;
        x = leave.x + lengthdir_x(36, leave.image_angle + 90);
        y = leave.y + lengthdir_y(36, leave.image_angle + 90);
        visible = true;
        current_vehicle = noone;
    }
}

// Phone
if (keyboard_check_pressed(ord("F")) && !mission_on) {
    var phone = instance_nearest(px, py, obj_phone);
    if (phone != noone && point_distance(px, py, phone.x, phone.y) < 56 && !phone.used) {
        phone.used = true;
        mission_on = true;
        mission_kind = phone.kind;
        mission_gang = phone.gang;
        mission_text = phone.blurb;
        mission_x = phone.goal_x;
        mission_y = phone.goal_y;
        mission_time = phone.limit;
        if (phone.kind == "hit" && instance_exists(phone.target)) {
            phone.target.is_target = true;
            phone.target.image_blend = c_red;
        }
    }
}

if (mission_on) {
    mission_time--;
    var done = false;
    var failed = false;
    if (mission_time <= 0 && mission_kind != "survive") failed = true;
    if (mission_kind == "deliver") {
        if (in_vehicle && point_distance(px, py, mission_x, mission_y) < 70) done = true;
    }
    if (mission_kind == "hit") {
        var still = false;
        with (obj_pedestrian) if (is_target) still = true;
        if (!still) done = true;
    }
    if (mission_kind == "survive") {
        if (health <= 0) failed = true;
        else if (mission_time <= 0) done = true;
    }
    if (done || failed) {
        if (done) {
            var pay = 500;
            if (mission_kind == "hit") pay = 800;
            if (mission_kind == "survive") pay = 400;
            cash += pay;
            if (mission_gang == "west") { respect_a = min(100, respect_a + 12); respect_b = max(-100, respect_b - 6); }
            if (mission_gang == "east") { respect_b = min(100, respect_b + 12); respect_a = max(-100, respect_a - 6); }
            mission_text = "Lavoro chiuso. +$" + string(pay);
        } else {
            if (mission_gang == "west") respect_a = max(-100, respect_a - 8);
            if (mission_gang == "east") respect_b = max(-100, respect_b - 8);
            mission_text = "Lavoro fallito.";
        }
        mission_on = false;
        with (obj_pedestrian) {
            is_target = false;
            image_blend = c_white;
        }
        with (obj_phone) if (used && point_distance(x, y, other.x, other.y) < 4000) used = false;
    }
}

// Arrest / death
if (health <= 0) {
    alive = false;
    alarm[0] = 90;
    cash = floor(cash * 0.5);
    wanted_level = 0;
    mission_on = false;
    mission_text = "Sei a terra. Respawnerai tra un attimo.";
    if (in_vehicle && instance_exists(current_vehicle)) {
        current_vehicle.driver = noone;
        current_vehicle = noone;
        in_vehicle = false;
    }
    visible = true;
    speed = 0;
}

// Reinforcements
if (wanted_level > 0 && alive) {
    var cops = 0;
    with (obj_car) if (is_police) cops++;
    if (cops < wanted_level + 1 && irandom(40) == 0) {
        var ang = irandom(360);
        var sx = x + lengthdir_x(520, ang);
        var sy = y + lengthdir_y(520, ang);
        sx = clamp(sx, 80, room_width - 80);
        sy = clamp(sy, 80, room_height - 80);
        if (!place_meeting(sx, sy, obj_building)) {
            var cop = instance_create_layer(sx, sy, "Instances", obj_car);
            cop.sprite_index = spr_police;
            cop.is_police = true;
            cop.ai = false;
            cop.max_speed = 6.5;
            cop.image_angle = point_direction(sx, sy, x, y);
        }
    }
}

camera_set_view_pos(view_camera[0], px - camera_get_view_width(view_camera[0]) / 2, py - camera_get_view_height(view_camera[0]) / 2);

// Walk animation only while walking on foot.
image_speed = (!in_vehicle && point_distance(prev_x, prev_y, x, y) > 0.1) ? 1 : 0;
prev_x = x;
prev_y = y;
