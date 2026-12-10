// Burning from the flamethrower: keeps hurting and makes the victim run.
if (on_fire > 0 && health > 0) {
    on_fire--;
    if (on_fire mod 20 == 0) health -= 3;
    scared = max(scared, 30);
    if (on_fire mod 8 == 0) {
        var fl = instance_create_layer(x + irandom_range(-5, 5), y + irandom_range(-5, 5), "Instances", obj_fx);
        fl.sprite_index = spr_fire;
        fl.image_xscale = 0.5;
        fl.image_yscale = 0.5;
        fl.fx_life = 12;
        fl.fx_rise = 0.6;
        fl.fx_fade = true;
        fl.depth = depth - 1;
    }
}
if (health <= 0) {
    if (instance_exists(obj_player)) {
        if (obj_player.mission_on && obj_player.mission_kind == "frenzy") obj_player.frenzy_left--;
        obj_player.multiplier = min(10, obj_player.multiplier + 1);
        if (obj_player.multiplier == 5 || obj_player.multiplier == 10) {
            var mp = instance_create_layer(obj_player.x, obj_player.y - 30, "Instances", obj_fx);
            mp.fx_text = "x" + string(obj_player.multiplier) + "!";
            mp.fx_life = 60;
            mp.fx_rise = 0.5;
            mp.fx_fade = true;
        }
        obj_player.mult_timer = 0;
        obj_player.kills++;
        // Killing gang members lowers that gang's respect.
        if (!is_target) {
            if (gang == "west") obj_player.respect_a = max(-100, obj_player.respect_a - 2);
            else if (gang == "centre") obj_player.respect_c = max(-100, obj_player.respect_c - 2);
            else obj_player.respect_b = max(-100, obj_player.respect_b - 2);
        }
    }
    // Some victims drop money.
    if (irandom(2) == 0) {
        var drop = instance_create_layer(x, y, "Instances", obj_pickup);
        drop.weapon = "cash";
        drop.sprite_index = spr_pick_cash;
        drop.cash_value = 10 * (instance_exists(obj_player) ? obj_player.multiplier : 1);
    }
    // Blood spray.
    for (var bs = 0; bs < 4; bs++) {
        var drop = instance_create_layer(x, y, "Instances", obj_fx);
        drop.sprite_index = spr_spark;
        drop.image_blend = make_color_rgb(150, 10, 10);
        drop.image_xscale = 0.5;
        drop.image_yscale = 0.5;
        drop.direction = irandom(360);
        drop.speed = 1.5 + random(2);
        drop.fx_life = 12;
        drop.fx_fade = true;
        drop.depth = 75;
    }
    // Leave the body on the ground for a while.
    var body = instance_create_layer(x, y, "Instances", obj_fx);
    body.sprite_index = sprite_index;
    body.image_index = image_index;
    body.image_speed = 0;
    body.image_angle = image_angle;
    body.image_blend = merge_color(c_white, c_black, 0.35);
    body.depth = 80;
    body.fx_life = 60 * 10;
    body.fx_fade = true;
    instance_destroy();
    exit;
}

var flee = false;
if (instance_exists(obj_player) && obj_player.wanted_level > 0 && point_distance(x, y, obj_player.x, obj_player.y) < 180) flee = true;
// Scared by a punch, a carjacking, or gunfire nearby.
if (scared > 0) {
    scared--;
    flee = true;
}
if (instance_exists(obj_player) && obj_player.scare_timer > 0 && point_distance(x, y, obj_player.x, obj_player.y) < 260) flee = true;
// Run from a fast car coming towards us.
var threat = instance_nearest(x, y, obj_car);
if (threat != noone && abs(threat.vel) > 2.5 && point_distance(x, y, threat.x, threat.y) < 90) {
    flee = true;
    direction = point_direction(threat.x, threat.y, x, y);
}
if (is_target) flee = false;

// Knocked back by a punch.
if (knock > 0) {
    knock--;
    var kx = x + lengthdir_x(3, knock_dir);
    var ky = y + lengthdir_y(3, knock_dir);
    if (!place_meeting(kx, ky, obj_building)) {
        x = kx;
        y = ky;
    }
}

if (flee && instance_exists(obj_player)) {
    direction = point_direction(obj_player.x, obj_player.y, x, y);
} else if (is_target && instance_exists(obj_player)) {
    direction = point_direction(x, y, obj_player.x, obj_player.y);
    if (point_distance(x, y, obj_player.x, obj_player.y) < 28) obj_player.health -= 0.4;
} else if (irandom(50) == 0) {
    // Stroll along the pavements: mostly straight, with right-angle turns at corners.
    direction = (round(direction / 90) * 90 + choose(0, 0, 0, 90, -90) + 360) mod 360;
}

image_angle = direction;
// Pedestrians hurry a little in the rain.
var pace = walk;
if (!flee && instance_exists(obj_player) && obj_player.raining) pace = walk * 1.35;
var nx = x + lengthdir_x(flee ? 1.6 : pace, direction);
var ny = y + lengthdir_y(flee ? 1.6 : pace, direction);
if (!place_meeting(nx, ny, obj_building)) {
    x = nx;
    y = ny;
} else direction += 90;

// Hostile gang if respect is bad
if (!is_target) image_blend = c_white;
if (instance_exists(obj_player)) {
    var rep = (gang == "west") ? obj_player.respect_a : ((gang == "centre") ? obj_player.respect_c : obj_player.respect_b);
    if (rep <= -20 && point_distance(x, y, obj_player.x, obj_player.y) < 220 && !is_target) {
        direction = point_direction(x, y, obj_player.x, obj_player.y);
        if (point_distance(x, y, obj_player.x, obj_player.y) < 26) obj_player.health -= 0.25;
        image_blend = c_orange;
    }
}

// Walk animation only while moving.
image_speed = (point_distance(prev_x, prev_y, x, y) > 0.1) ? 1 : 0;
prev_x = x;
prev_y = y;

// Very hostile gangs shoot at the player.
if (shoot_cd > 0) shoot_cd--;
if (instance_exists(obj_player) && obj_player.alive && !is_target) {
    var grep_ = (gang == "west") ? obj_player.respect_a : ((gang == "centre") ? obj_player.respect_c : obj_player.respect_b);
    var gpx = obj_player.x;
    var gpy = obj_player.y;
    if (obj_player.in_vehicle && instance_exists(obj_player.current_vehicle)) {
        gpx = obj_player.current_vehicle.x;
        gpy = obj_player.current_vehicle.y;
    }
    var gd = point_distance(x, y, gpx, gpy);
    if (grep_ <= -50 && gd < 240 && shoot_cd <= 0 && !collision_line(x, y, gpx, gpy, obj_building, false, true)) {
        var gdir = point_direction(x, y, gpx, gpy);
        var gb = instance_create_layer(x + lengthdir_x(12, gdir), y + lengthdir_y(12, gdir), "Instances", obj_bullet);
        gb.direction = gdir + random_range(-8, 8);
        gb.image_angle = gb.direction;
        gb.owner = id;
        gb.damage = 6;
        var gflash = instance_create_layer(gb.x, gb.y, "Instances", obj_fx);
        gflash.sprite_index = spr_spark;
        gflash.image_angle = gb.direction;
        gflash.fx_life = 3;
        shoot_cd = 70 + irandom(40);
        audio_play_sound(snd_pistol, 2, false);
    }
}
