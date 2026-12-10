life--;
speed = 0;
if (life <= 0) { instance_destroy(); exit; }

x += lengthdir_x(14, direction);
y += lengthdir_y(14, direction);

if (place_meeting(x, y, obj_building) || x < 0 || y < 0 || x > room_width || y > room_height) {
    var spark = instance_create_layer(x, y, "Instances", obj_fx);
    spark.sprite_index = spr_spark;
    spark.image_angle = irandom(360);
    spark.fx_life = 8;
    instance_destroy();
    exit;
}

var ped = instance_place(x, y, obj_pedestrian);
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
    instance_destroy();
    exit;
}

var car = instance_place(x, y, obj_car);
if (car != noone && car != owner) {
    car.health -= damage;
    if (car.ai) car.panic = 60 * 6;
    var spark = instance_create_layer(x, y, "Instances", obj_fx);
    spark.sprite_index = spr_spark;
    spark.image_angle = irandom(360);
    spark.fx_life = 8;

    if (instance_exists(obj_player) && !car.is_police) {
        obj_player.wanted_level = min(6, obj_player.wanted_level + 1);
        obj_player.wanted_cool = 0;
    }
    instance_destroy();
}
