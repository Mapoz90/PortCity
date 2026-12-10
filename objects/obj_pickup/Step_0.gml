bob = (bob + 4) mod 360;
if (!instance_exists(obj_player) || !obj_player.alive) exit;
var px = obj_player.x;
var py = obj_player.y;
if (obj_player.in_vehicle && instance_exists(obj_player.current_vehicle)) {
    px = obj_player.current_vehicle.x;
    py = obj_player.current_vehicle.y;
}
if (point_distance(x, y, px, py) < 26) {
    audio_play_sound(snd_pickup, 4, false);
    with (obj_player) {
        switch (other.weapon) {
            case "pistol": ammo_pistol += 24; break;
            case "smg": ammo_smg += 60; have_smg = true; weapon = "smg"; break;
            case "shotgun": ammo_shotgun += 16; have_shotgun = true; weapon = "shotgun"; break;
            case "flame": ammo_flame += 150; have_flame = true; weapon = "flame"; break;
            case "rocket": ammo_rocket += 5; have_rocket = true; weapon = "rocket"; break;
        }
    }
    instance_destroy();
}
