bob = (bob + 4) mod 360;
if (taken) {
    respawn--;
    if (respawn <= 0) { taken = false; visible = true; }
    exit;
}
if (!instance_exists(obj_player) || !obj_player.alive) exit;
var px = obj_player.x;
var py = obj_player.y;
if (obj_player.in_vehicle && instance_exists(obj_player.current_vehicle)) {
    px = obj_player.current_vehicle.x;
    py = obj_player.current_vehicle.y;
}
// Repair only helps while driving a damaged car.
// A bribe only matters while wanted, and costs $500.
if (weapon == "bribe" && (obj_player.wanted_level <= 0 || obj_player.cash < 500)) exit;
if (weapon == "repair" && !(obj_player.in_vehicle && instance_exists(obj_player.current_vehicle) && obj_player.current_vehicle.health < obj_player.current_vehicle.max_health)) exit;
if (point_distance(x, y, px, py) < 26) {
    audio_play_sound(snd_pickup, 4, false);
    with (obj_player) {
        switch (other.weapon) {
            case "pistol": ammo_pistol += 24; break;
            case "smg": ammo_smg += 60; have_smg = true; weapon = "smg"; break;
            case "shotgun": ammo_shotgun += 16; have_shotgun = true; weapon = "shotgun"; break;
            case "flame": ammo_flame += 150; have_flame = true; weapon = "flame"; break;
            case "rocket": ammo_rocket += 5; have_rocket = true; weapon = "rocket"; break;
            case "health": health = min(100, health + 50); break;
            case "cash": cash += other.cash_value; break;
            case "armor": armor = 100; break;
            case "bribe":
                cash -= 500;
                wanted_level = 0;
                wanted_cool = 0;
                var paid = instance_create_layer(other.x, other.y - 12, "Instances", obj_fx);
                paid.fx_text = "-$500";
                paid.image_blend = c_white;
                paid.fx_life = 50;
                paid.fx_rise = 0.6;
                paid.fx_fade = true;
                break;
            case "life": lives++; break;
            case "repair": if (in_vehicle && instance_exists(current_vehicle)) current_vehicle.health = current_vehicle.max_health; break;
        }
    }
    if (weapon == "cash") {
        var pop = instance_create_layer(x, y - 12, "Instances", obj_fx);
        pop.fx_text = "+$" + string(cash_value);
        pop.fx_life = 45;
        pop.fx_rise = 0.6;
        pop.fx_fade = true;
        instance_destroy();
        exit;
    }
    if (weapon != "cash" && weapon != "bribe") {
        var names = { pistol: "Munizioni pistola", smg: "Mitraglietta", shotgun: "Fucile", flame: "Lanciafiamme", rocket: "Lanciarazzi", health: "Salute +50", armor: "Giubbotto", repair: "Auto riparata", life: "Vita extra" };
        if (variable_struct_exists(names, weapon)) {
            var np = instance_create_layer(x, y - 16, "Instances", obj_fx);
            np.fx_text = variable_struct_get(names, weapon);
            np.fx_life = 50;
            np.fx_rise = 0.6;
            np.fx_fade = true;
        }
    }
    if (is_drop) { instance_destroy(); exit; }
    taken = true;
    visible = false;
    respawn = 60 * 30;
}
