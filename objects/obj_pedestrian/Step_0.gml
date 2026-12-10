if (health <= 0) {
    instance_destroy();
    exit;
}

var flee = false;
if (instance_exists(obj_player) && obj_player.wanted_level > 0 && point_distance(x, y, obj_player.x, obj_player.y) < 180) flee = true;
if (is_target) flee = false;

if (flee && instance_exists(obj_player)) {
    direction = point_direction(obj_player.x, obj_player.y, x, y);
} else if (is_target && instance_exists(obj_player)) {
    direction = point_direction(x, y, obj_player.x, obj_player.y);
    if (point_distance(x, y, obj_player.x, obj_player.y) < 28) obj_player.health -= 0.4;
} else if (irandom(50) == 0) {
    direction += choose(-40, 40);
}

image_angle = direction;
var nx = x + lengthdir_x(flee ? 1.6 : walk, direction);
var ny = y + lengthdir_y(flee ? 1.6 : walk, direction);
if (!place_meeting(nx, ny, obj_building)) {
    x = nx;
    y = ny;
} else direction += 90;

// Hostile gang if respect is bad
if (instance_exists(obj_player)) {
    var rep = (gang == "west") ? obj_player.respect_a : obj_player.respect_b;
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
