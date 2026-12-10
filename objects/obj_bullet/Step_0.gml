life--;
speed = 0;
if (life <= 0) { instance_destroy(); exit; }

x += lengthdir_x(14, direction);
y += lengthdir_y(14, direction);

if (place_meeting(x, y, obj_building) || x < 0 || y < 0 || x > room_width || y > room_height) {
    instance_destroy();
    exit;
}

var ped = instance_place(x, y, obj_pedestrian);
if (ped != noone) {
    ped.health -= damage;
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
    if (instance_exists(obj_player) && !car.is_police) {
        obj_player.wanted_level = min(6, obj_player.wanted_level + 1);
        obj_player.wanted_cool = 0;
    }
    instance_destroy();
}
