// Burning from the flamethrower.
if (on_fire > 0 && health > 0) {
    on_fire--;
    if (on_fire mod 20 == 0) health -= 3;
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
    var stain = instance_create_layer(x, y, "Instances", obj_fx);
    stain.sprite_index = spr_blood;
    stain.image_angle = irandom(360);
    stain.depth = 80;
    stain.fx_life = 60 * 12;
    stain.fx_fade = true;
    if (instance_exists(obj_player)) {
        obj_player.wanted_level = min(6, obj_player.wanted_level + 1);
        obj_player.wanted_cool = 0;
    }
    // Officers sometimes drop pistol ammo.
    if (irandom(1) == 0) {
        var ammo_drop = instance_create_layer(x + 10, y, "Instances", obj_pickup);
        ammo_drop.weapon = "pistol";
        ammo_drop.sprite_index = spr_pick_pistol;
        ammo_drop.is_drop = true;
    }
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
if (!instance_exists(obj_player)) exit;

// Not wanted any more: officers leave.
if (obj_player.wanted_level <= 0 || !obj_player.alive) {
    if (point_distance(x, y, obj_player.x, obj_player.y) > 400) instance_destroy();
    image_speed = 0;
    exit;
}

var tx = obj_player.x;
var ty = obj_player.y;
if (obj_player.in_vehicle && instance_exists(obj_player.current_vehicle)) {
    tx = obj_player.current_vehicle.x;
    ty = obj_player.current_vehicle.y;
}
var dist = point_distance(x, y, tx, ty);
var to_player = point_direction(x, y, tx, ty);
image_angle = to_player;

var spd = swat ? walk_speed + 0.4 : walk_speed;
if (dist > 26 && !(dist < 190 && obj_player.wanted_level >= 3 && !obj_player.in_vehicle)) {
    var nx = x + lengthdir_x(spd, to_player);
    var ny = y + lengthdir_y(spd, to_player);
    if (!place_meeting(nx, y, obj_building)) x = nx;
    if (!place_meeting(x, ny, obj_building)) y = ny;
}

// Arrest: officer touches the player on foot while the player is almost still.
if (!obj_player.in_vehicle && dist < 22 && point_distance(obj_player.prev_x, obj_player.prev_y, obj_player.x, obj_player.y) < 0.5) {
    obj_player.arrest_timer++;
} 

// Shoot at wanted level 3 or more.
if (shoot_cd > 0) shoot_cd--;
if (obj_player.wanted_level >= 3 && dist < 260 && shoot_cd <= 0 && !collision_line(x, y, tx, ty, obj_building, false, true)) {
    var b = instance_create_layer(x + lengthdir_x(14, to_player), y + lengthdir_y(14, to_player), "Instances", obj_bullet);
    b.direction = to_player + random_range(-6, 6);
    b.image_angle = b.direction;
    b.owner = id;
    audio_play_sound(snd_pistol, 4, false);
    b.damage = swat ? 8 : 5;
    var cflash = instance_create_layer(b.x, b.y, "Instances", obj_fx);
    cflash.sprite_index = spr_spark;
    cflash.image_angle = b.direction;
    cflash.fx_life = 3;
    b.life = 22;
    shoot_cd = swat ? 14 : 34;
}

image_speed = (point_distance(prev_x, prev_y, x, y) > 0.1) ? 1 : 0;
prev_x = x;
prev_y = y;
