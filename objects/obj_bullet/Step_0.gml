// Gunshots scare nearby pedestrians, once per shot. Owner is set right after creation.
if (!scared_done && kind != "flame") {
    scared_done = true;
    var sx = x, sy = y;
    with (obj_pedestrian) if (point_distance(x, y, sx, sy) < 220) scared = max(scared, 90);
}
life--;
speed = 0;
if (life <= 0) {
    if (kind == "rocket") scr_explode(x, y, 70);
    instance_destroy();
    exit;
}

if (kind == "flame") {
    spd *= 0.94;
    image_xscale += 0.05;
    image_yscale += 0.05;
    image_alpha = min(1, life / 10);
}
if (kind == "rocket") {
    trail_cd--;
    if (trail_cd <= 0) {
        trail_cd = 3;
        var trail = instance_create_layer(x - lengthdir_x(10, direction), y - lengthdir_y(10, direction), "Instances", obj_fx);
        trail.sprite_index = spr_smoke;
        trail.image_xscale = 0.3;
        trail.image_yscale = 0.3;
        trail.fx_life = 16;
        trail.fx_grow = 0.02;
        trail.fx_fade = true;
    }
}
x += lengthdir_x(spd, direction);
y += lengthdir_y(spd, direction);

var solid_hit = place_meeting(x, y, obj_building) || x < 0 || y < 0 || x > room_width || y > room_height;
var ped = solid_hit ? noone : instance_place(x, y, obj_pedestrian);
var car = (solid_hit || ped != noone) ? noone : instance_place(x, y, obj_car);
if (car != noone && car == owner) car = noone;
if (car != noone && instance_exists(obj_player) && owner == obj_player.id && obj_player.current_vehicle == car) car = noone;

if (solid_hit || ped != noone || car != noone) {
    if (kind == "rocket") {
        scr_explode(x, y, 70);
        instance_destroy();
        exit;
    }
    if (kind == "flame") {
        // Flames pass through and keep burning what they touch.
        if (ped != noone) { ped.health -= damage; ped.on_fire = 150; }
        if (car != noone) car.health -= damage;
        if (solid_hit) { instance_destroy(); exit; }
    } else {
        if (ped != noone) {
            ped.health -= damage;
            if (ped.health <= 0) {
                var stain = instance_create_layer(ped.x, ped.y, "Instances", obj_fx);
                stain.sprite_index = spr_blood;
                stain.image_angle = irandom(360);
                stain.depth = 80;
                stain.fx_life = 60 * 12;
                stain.fx_fade = true;
            }
            if (instance_exists(obj_player)) {
                obj_player.wanted_level = min(6, obj_player.wanted_level + 1);
                obj_player.wanted_cool = 0;
            }
        }
        if (car != noone) {
            car.health -= damage;
            if (car.ai) car.panic = 60 * 6;
            if (instance_exists(obj_player) && !car.is_police) {
                obj_player.wanted_level = min(6, obj_player.wanted_level + 1);
                obj_player.wanted_cool = 0;
            }
        }
        if (solid_hit || car != noone) {
            var spark = instance_create_layer(x, y, "Instances", obj_fx);
            spark.sprite_index = spr_spark;
            spark.image_angle = irandom(360);
            spark.fx_life = 8;
        }
        instance_destroy();
        exit;
    }
}

// Flame burns people standing in it.
if (kind == "flame" && instance_exists(obj_player) && owner != obj_player.id) {
    if (point_distance(x, y, obj_player.x, obj_player.y) < 16 && !obj_player.in_vehicle) obj_player.health -= damage;
}

// Police bullets hurt the player; player bullets hurt officers.
// Police bullets also damage the car the player is driving.
if (instance_exists(obj_player) && owner != obj_player.id && kind != "flame" && obj_player.in_vehicle && instance_exists(obj_player.current_vehicle)) {
    if (point_distance(x, y, obj_player.current_vehicle.x, obj_player.current_vehicle.y) < 22) {
        obj_player.current_vehicle.health -= damage;
        var spark = instance_create_layer(x, y, "Instances", obj_fx);
        spark.sprite_index = spr_spark;
        spark.fx_life = 6;
        instance_destroy();
        exit;
    }
}
if (instance_exists(obj_player) && owner != obj_player.id && kind != "flame") {
    var ppx = obj_player.x;
    var ppy = obj_player.y;
    if (!obj_player.in_vehicle && obj_player.alive && point_distance(x, y, ppx, ppy) < 16) {
        obj_player.health -= damage;
        instance_destroy();
        exit;
    }
}
if (owner != obj_player.id) {
    // officer fire: handled above
} else {
    var cop_hit = instance_place(x, y, obj_cop);
    if (cop_hit != noone) {
        cop_hit.health -= damage;
        if (kind == "flame") cop_hit.on_fire = 150;
        instance_destroy();
        exit;
    }
}
