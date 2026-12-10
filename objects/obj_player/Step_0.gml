if (boom_flash > 0) boom_flash--;

// Pause (P). Other instances are deactivated while paused, so the player must stay active to read the key.
if (keyboard_check_pressed(ord("P")) && !game_over) {
    paused = !paused;
    if (paused) {
        instance_deactivate_all(true);
        instance_activate_object(obj_city);
        instance_activate_object(obj_building);
        instance_activate_object(obj_barrier);
        audio_pause_all();
    } else {
        instance_activate_all();
        audio_resume_all();
    }
}

// F11 switches between window and fullscreen.
if (keyboard_check_pressed(vk_f11)) window_set_fullscreen(!window_get_fullscreen());

// M mutes or unmutes all sound.
if (keyboard_check_pressed(ord("M"))) {
    muted = !muted;
    audio_master_gain(muted ? 0 : 1);
}

if (paused) exit;
if (runover_cd > 0) runover_cd--;
if (!alive) {
    if (game_over && keyboard_check_pressed(ord("R"))) room_restart();
    exit;
}
if (scare_timer > 0) scare_timer--;

if (fire_cd > 0) fire_cd--;

// Wanted decays if you stay quiet
if (wanted_level < 5) swat_seen = false;
// Police nearby keep the wanted level from dropping.
var seen = false;
var sx0 = in_vehicle && instance_exists(current_vehicle) ? current_vehicle.x : x;
var sy0 = in_vehicle && instance_exists(current_vehicle) ? current_vehicle.y : y;
with (obj_cop) if (point_distance(x, y, sx0, sy0) < 320) seen = true;
with (obj_car) if (is_police && point_distance(x, y, sx0, sy0) < 360) seen = true;
if (wanted_level > 0 && !seen) {
    wanted_cool++;
    if (wanted_cool > 60 * (8 + wanted_level * 4)) {
        wanted_level--;
        wanted_cool = 0;
        if (wanted_level == 0 && !mission_on) mission_text = "La polizia ti ha perso di vista.";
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
        // Shift: sprint.
        var spd = keyboard_check(vk_shift) ? move_speed * 1.7 : move_speed;
        nx = x + lengthdir_x(spd, dir);
        ny = y + lengthdir_y(spd, dir);
    }
    if (!place_meeting(nx, y, obj_building)) x = nx;
    if (!place_meeting(x, ny, obj_building)) y = ny;
    speed = 0;

    if (keyboard_check_pressed(vk_enter)) {
        var car = instance_nearest(x, y, obj_car);
        if (car != noone && point_distance(x, y, car.x, car.y) < 48 && car.driver == noone && car.health > 0) {
            in_vehicle = true;
            audio_play_sound(snd_door, 3, false);
            current_vehicle = car;
            car.driver = id;
            // Carjacking: a moving traffic car has a driver, who is pulled out and runs away.
            if (car.ai) {
                var victim = instance_create_layer(car.x + lengthdir_x(34, car.image_angle - 90), car.y + lengthdir_y(34, car.image_angle - 90), "Instances", obj_pedestrian);
                victim.scared = 60 * 5;
                victim.direction = point_direction(x, y, victim.x, victim.y);
                wanted_level = min(6, wanted_level + 1);
                wanted_cool = 0;
                if (!mission_on) mission_text = "Furto d'auto!";
            }
            // Stealing a police car is a serious crime.
            if (car.is_police) {
                wanted_level = min(6, max(wanted_level + 1, 3));
                wanted_cool = 0;
            }
            car.ai = false;
            car.vel = 0;
            radio_text = choose("Porto Beats", "Futuro FM", "Molo Radio", "Banchina FM", "Lo-Fi Docks") ;
            radio_timer = 150;
            visible = false;
        }
    }

    // Punch (Ctrl): hits the closest pedestrian in front.
    if (punch_cd > 0) punch_cd--;
    if (keyboard_check_pressed(vk_control) && punch_cd <= 0) {
        punch_cd = 20;
        audio_play_sound(snd_punch, 4, false);
        var aim = point_direction(x, y, mouse_x, mouse_y);
        var best = noone;
        var best_d = 40;
        with (obj_pedestrian) {
            var dd = point_distance(other.x, other.y, x, y);
            if (dd < best_d && abs(angle_difference(point_direction(other.x, other.y, x, y), aim)) < 70) {
                best = id;
                best_d = dd;
            }
        }
        if (best != noone) {
            best.health -= 15;
            best.knock = 10;
            best.knock_dir = point_direction(x, y, best.x, best.y);
            best.scared = 60 * 4;
            var pf = instance_create_layer(best.x, best.y, "Instances", obj_fx);
            pf.sprite_index = spr_spark;
            pf.fx_life = 6;
        }
        // Punches also hit officers.
        var best_cop = noone;
        var best_cd = 40;
        with (obj_cop) {
            var dc = point_distance(other.x, other.y, x, y);
            if (dc < best_cd && abs(angle_difference(point_direction(other.x, other.y, x, y), aim)) < 70) {
                best_cop = id;
                best_cd = dc;
            }
        }
        if (best_cop != noone) {
            best_cop.health -= 15;
            wanted_level = min(6, wanted_level + 1);
            wanted_cool = 0;
            var cf = instance_create_layer(best_cop.x, best_cop.y, "Instances", obj_fx);
            cf.sprite_index = spr_spark;
            cf.fx_life = 6;
        }
        if (best != noone) {
            if (best.health <= 0) {
                var stain = instance_create_layer(best.x, best.y, "Instances", obj_fx);
                stain.sprite_index = spr_blood;
                stain.image_angle = irandom(360);
                stain.depth = 80;
                stain.fx_life = 60 * 12;
                stain.fx_fade = true;
                wanted_level = min(6, wanted_level + 1);
                wanted_cool = 0;
            }
        }
    }

    // Switch weapon: Tab cycles through the weapons you own.
    if (keyboard_check_pressed(vk_tab)) {
        var order = ["pistol", "smg", "shotgun", "flame", "rocket"];
        var idx = 0;
        for (var w = 0; w < 5; w++) if (order[w] == weapon) idx = w;
        for (var k = 1; k <= 5; k++) {
            var cand = order[(idx + k) mod 5];
            var owned = (cand == "pistol") || (cand == "smg" && have_smg) || (cand == "shotgun" && have_shotgun) || (cand == "flame" && have_flame) || (cand == "rocket" && have_rocket);
            if (owned) { if (cand != weapon) { var wsnd = audio_play_sound(snd_pickup, 2, false); audio_sound_pitch(wsnd, 1.5); } weapon = cand; break; }
        }
    }
    // Number keys 1-5 pick a weapon directly, if you own it.
    var pick = -1;
    if (keyboard_check_pressed(ord("1"))) pick = 0;
    if (keyboard_check_pressed(ord("2"))) pick = 1;
    if (keyboard_check_pressed(ord("3"))) pick = 2;
    if (keyboard_check_pressed(ord("4"))) pick = 3;
    if (keyboard_check_pressed(ord("5"))) pick = 4;
    if (pick >= 0) {
        var keys = ["pistol", "smg", "shotgun", "flame", "rocket"];
        var want = keys[pick];
        var owns = (want == "pistol") || (want == "smg" && have_smg) || (want == "shotgun" && have_shotgun) || (want == "flame" && have_flame) || (want == "rocket" && have_rocket);
        if (owns && want != weapon) { var ksnd = audio_play_sound(snd_pickup, 2, false); audio_sound_pitch(ksnd, 1.5); }
        if (owns) weapon = want;
    }
    // Out of ammo: fall back to the pistol.
    if ((weapon == "smg" && ammo_smg <= 0) || (weapon == "shotgun" && ammo_shotgun <= 0) || (weapon == "flame" && ammo_flame <= 0) || (weapon == "rocket" && ammo_rocket <= 0)) weapon = "pistol";
    ammo = ammo_pistol;
    if (weapon == "smg") ammo = ammo_smg;
    if (weapon == "shotgun") ammo = ammo_shotgun;
    if (weapon == "flame") ammo = ammo_flame;
    if (weapon == "rocket") ammo = ammo_rocket;

    // Empty click when pulling the trigger with no ammo.
    if (mouse_check_button_pressed(mb_left) && ammo <= 0 && dry_cd <= 0) {
        dry_cd = 20;
        var dry = audio_play_sound(snd_punch, 2, false);
        audio_sound_pitch(dry, 2.2);
    }
    if (dry_cd > 0) dry_cd--;
    if (mouse_check_button(mb_left) && fire_cd <= 0 && ammo > 0) {
        var aim = point_direction(x, y, mouse_x, mouse_y);
        var mx = x + lengthdir_x(16, aim);
        var my = y + lengthdir_y(16, aim);
        if (weapon == "shotgun") {
            for (var p = -2; p <= 2; p++) {
                var b = instance_create_layer(mx, my, "Instances", obj_bullet);
                b.direction = aim + p * 6 + random_range(-1.5, 1.5);
                b.image_angle = b.direction;
                b.owner = id;
                b.kind = "pellet";
                b.damage = 14;
                b.life = 16;
            }
            ammo_shotgun--;
            fire_cd = 32;
        } else if (weapon == "flame") {
            var f = instance_create_layer(mx, my, "Instances", obj_bullet);
            f.direction = aim + random_range(-8, 8);
            f.image_angle = f.direction;
            f.owner = id;
            f.kind = "flame";
            f.sprite_index = spr_fire;
            f.spd = 6;
            f.damage = 3;
            f.life = 22;
            ammo_flame--;
            fire_cd = 3;
        } else if (weapon == "rocket") {
            var r = instance_create_layer(mx, my, "Instances", obj_bullet);
            r.direction = aim;
            r.image_angle = aim;
            r.owner = id;
            r.kind = "rocket";
            r.sprite_index = spr_rocket;
            r.spd = 9;
            r.life = 70;
            ammo_rocket--;
            fire_cd = 45;
        } else {
            var b = instance_create_layer(mx, my, "Instances", obj_bullet);
            b.direction = aim + (weapon == "smg" ? random_range(-4, 4) : 0);
            b.image_angle = b.direction;
            b.owner = id;
            if (weapon == "smg") {
                b.damage = 14;
                ammo_smg--;
                fire_cd = 4;
            } else {
                ammo_pistol--;
                fire_cd = 8;
            }
        }
        if (weapon == "shotgun") audio_play_sound(snd_shotgun, 4, false);
        else if (weapon == "flame") { if (!audio_is_playing(snd_flame)) audio_play_sound(snd_flame, 4, false); }
        else if (weapon == "rocket") audio_play_sound(snd_smg, 4, false);
        else if (weapon == "smg") audio_play_sound(snd_smg, 4, false);
        else audio_play_sound(snd_pistol, 4, false);
        // Muzzle flash and a casing.
        var flash = instance_create_layer(mx, my, "Instances", obj_fx);
        flash.sprite_index = (weapon == "flame") ? spr_fire : spr_spark;
        flash.image_angle = aim;
        flash.fx_life = 3;
        if (weapon != "flame" && weapon != "rocket") {
            var shell = instance_create_layer(x, y, "Instances", obj_fx);
            shell.sprite_index = spr_spark;
            shell.image_blend = make_color_rgb(220, 180, 70);
            shell.image_xscale = 0.4;
            shell.image_yscale = 0.4;
            shell.depth = 80;
            shell.fx_life = 60 * 3;
            shell.fx_fade = true;
        }
        wanted_level = min(6, wanted_level + (weapon == "rocket" ? 0 : 1));
        wanted_cool = 0;
        scare_timer = 30;
    }
} else {
    // Drive-by: shoot the pistol out of the car window towards the mouse.
    if (alive && instance_exists(current_vehicle) && mouse_check_button(mb_left) && fire_cd <= 0 && ammo_pistol > 0) {
        var daim = point_direction(px, py, mouse_x, mouse_y);
        var db = instance_create_layer(px + lengthdir_x(22, daim), py + lengthdir_y(22, daim), "Instances", obj_bullet);
        db.direction = daim + random_range(-4, 4);
        db.image_angle = db.direction;
        db.owner = id;
        db.kind = "bullet";
        ammo_pistol--;
        fire_cd = 9;
        audio_play_sound(snd_pistol, 4, false);
        var dflash = instance_create_layer(db.x, db.y, "Instances", obj_fx);
        dflash.sprite_index = spr_spark;
        dflash.image_angle = daim;
        dflash.fx_life = 3;
        wanted_level = min(6, wanted_level + 1);
        wanted_cool = 0;
    }
    // C: next radio station.
    if (keyboard_check_pressed(ord("C")) && instance_exists(current_vehicle)) {
        var stations = ["Porto Beats", "Futuro FM", "Molo Radio", "Banchina FM", "Lo-Fi Docks"];
        var si = 0;
        for (var st = 0; st < 5; st++) if (stations[st] == radio_text) si = st;
        radio_text = stations[(si + 1) mod 5];
        radio_timer = 150;
        var click = audio_play_sound(snd_pickup, 2, false);
        audio_sound_pitch(click, 2.4);
    }
    if (keyboard_check_pressed(vk_enter) && instance_exists(current_vehicle)) {
        var leave = current_vehicle;
        in_vehicle = false;
        audio_play_sound(snd_door, 3, false);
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
    var refused = false;
    if (phone != noone && point_distance(px, py, phone.x, phone.y) < 56 && !phone.used) {
        var prep = (phone.gang == "west") ? respect_a : ((phone.gang == "centre") ? respect_c : respect_b);
        if (prep <= -30) {
            mission_text = "Questa gang non si fida piu' di te.";
            refused = true;
        }
    }
    if (!refused && phone != noone && point_distance(px, py, phone.x, phone.y) < 56 && !phone.used) {
        phone.used = true;
        mission_on = true;
        var ring = audio_play_sound(snd_pickup, 3, false);
        audio_sound_pitch(ring, 0.8);
        mission_kind = phone.kind;
        mission_gang = phone.gang;
        mission_text = phone.blurb;
        mission_x = phone.goal_x;
        mission_y = phone.goal_y;
        mission_time = phone.limit;
        if (phone.kind == "hit" && !instance_exists(phone.target)) {
            var fresh = instance_create_layer(phone.x + 300, phone.y + 200, "Instances", obj_pedestrian);
            if (fresh.place_meeting(fresh.x, fresh.y, obj_building)) { fresh.x = phone.x; fresh.y = phone.y + 60; }
            phone.target = fresh;
        }
        if (phone.kind == "hit" && instance_exists(phone.target)) {
            phone.target.is_target = true;
            phone.target.image_blend = c_red;
        }
        if (phone.kind == "frenzy") frenzy_left = phone.frenzy_count;
        if (phone.kind == "survive") {
            wanted_level = max(wanted_level, 3);
            wanted_cool = 0;
        }
        if (phone.kind == "steal") {
            // Mark the nearest traffic car: get in it and bring it to the goal.
            var loot = noone;
            var loot_d = 100000;
            with (obj_car) {
                if (!is_police && driver == noone) {
                    var dd = point_distance(x, y, other.x, other.y);
                    if (dd < loot_d) { loot_d = dd; loot = id; }
                }
            }
            steal_target = loot;
        }
    }
}

// Short protection after respawning: undo damage taken during it.
if (invuln > 0) {
    invuln--;
    if (health < prev_health) health = prev_health;
}

// Armor absorbs half of the damage taken since the previous frame.
if (armor > 0 && health < prev_health) {
    var lost = prev_health - health;
    var absorbed = min(armor, lost * 0.5);
    armor -= absorbed;
    health += absorbed;
    if (armor <= 0 && !mission_on) mission_text = "Giubbotto distrutto!";
}

if (mission_on) {
    mission_time--;
    // Tick during the last 5 seconds of a timed job.
    if (mission_on && mission_time > 0 && mission_time <= 60 * 5 && mission_time mod 60 == 0) {
        var tick = audio_play_sound(snd_pickup, 3, false);
        audio_sound_pitch(tick, 1.8);
    }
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
    if (mission_kind == "frenzy") {
        mission_text = "Kill Frenzy: ancora " + string(max(0, frenzy_left)) + "  " + string(ceil(max(0, mission_time) / 60)) + "s";
        if (frenzy_left <= 0) done = true;
    }
    if (mission_kind == "steal") {
        if (instance_exists(steal_target)) steal_target.image_blend = merge_color(c_white, c_yellow, 0.5 + 0.5 * sin(current_time / 120));
        if (in_vehicle && current_vehicle == steal_target && point_distance(px, py, mission_x, mission_y) < 70) done = true;
        if (!instance_exists(steal_target)) failed = true;
    }
    if (mission_kind == "survive") {
        if (wanted_level < 2) { wanted_level = 2; wanted_cool = 0; }
        if (health <= 0) failed = true;
        else if (mission_time <= 0) done = true;
    }
    if (done || failed) {
        if (done) {
            var pay = 500;
            if (mission_kind == "hit") pay = 800;
            if (mission_kind == "survive") pay = 400;
            if (mission_kind == "frenzy") pay = 1000;
            if (mission_kind == "steal") pay = 700;
            var bonus_rep = (mission_gang == "west") ? respect_a : ((mission_gang == "centre") ? respect_c : respect_b);
            if (bonus_rep >= 50) pay = round(pay * 1.5);
            cash += pay * multiplier;
            pay = pay * multiplier;
            if (mission_gang == "west") { respect_a = min(100, respect_a + 12); respect_b = max(-100, respect_b - 6); }
            if (mission_gang == "east") { respect_b = min(100, respect_b + 12); respect_a = max(-100, respect_a - 6); }
            if (mission_gang == "centre") { respect_c = min(100, respect_c + 12); }
            mission_text = "Lavoro chiuso. +$" + string(pay);
            jobs_done++;
            var pay_pop = instance_create_layer(px, py - 20, "Instances", obj_fx);
            pay_pop.fx_text = "+$" + string(pay);
            pay_pop.fx_life = 70;
            pay_pop.fx_rise = 0.5;
            pay_pop.fx_fade = true;
            var rep_pop = instance_create_layer(px, py - 40, "Instances", obj_fx);
            rep_pop.fx_text = "Rispetto +12";
            rep_pop.fx_life = 80;
            rep_pop.fx_rise = 0.4;
            rep_pop.fx_fade = true;
            audio_play_sound(snd_pickup, 4, false);
        } else {
            var fail_pop = instance_create_layer(px, py - 30, "Instances", obj_fx);
            fail_pop.fx_text = "Rispetto -8";
            fail_pop.fx_life = 80;
            fail_pop.fx_rise = 0.4;
            fail_pop.fx_fade = true;
            if (mission_gang == "west") respect_a = max(-100, respect_a - 8);
            if (mission_gang == "east") respect_b = max(-100, respect_b - 8);
            if (mission_gang == "centre") respect_c = max(-100, respect_c - 8);
            mission_text = "Lavoro fallito.";
        }
        mission_on = false;
        with (obj_pedestrian) {
            is_target = false;
            image_blend = c_white;
        }
        if (instance_exists(steal_target)) steal_target.image_blend = c_white;
        steal_target = noone;
        with (obj_phone) if (used && point_distance(x, y, other.x, other.y) < 4000) used = false;
    }
}

// Arrest / death
if (health <= 0) {
    alive = false;
    alarm[0] = 90;
    var lost_cash = cash - floor(cash * 0.5);
    cash = floor(cash * 0.5);
    // The lost money stays on the ground and can be picked up again.
    if (lost_cash > 0) {
        var lost = instance_create_layer(px, py, "Instances", obj_pickup);
        lost.weapon = "cash";
        lost.sprite_index = spr_pick_cash;
        lost.cash_value = lost_cash;
    }
    lives = max(0, lives - 1);
    if (lives <= 0) {
        alarm[0] = -1;
        game_over = true;
    }
    multiplier = 1;
    wanted_level = 0;
    mission_on = false;
    mission_text = arrested ? "Arrestato! Respawnerai tra un attimo." : "Sei a terra. Respawnerai tra un attimo.";
    if (game_over) mission_text = "GAME OVER. Premi R per ricominciare.";
    arrested = false;
    if (in_vehicle && instance_exists(current_vehicle)) {
        current_vehicle.driver = noone;
        current_vehicle = noone;
        in_vehicle = false;
    }
    visible = true;
    speed = 0;
}

// Officers on foot leave their cars: from wanted 2, more at higher levels.
if (wanted_level >= 2 && alive) {
    var foot = instance_number(obj_cop);
    if (foot < wanted_level * 2 && irandom(50) == 0) {
        var fang = irandom(360);
        var fx = clamp(px + lengthdir_x(460, fang), 40, room_width - 40);
        var fy = clamp(py + lengthdir_y(460, fang), 40, room_height - 40);
        if (!place_meeting(fx, fy, obj_building)) {
            var officer = instance_create_layer(fx, fy, "Instances", obj_cop);
            if (wanted_level >= 5) {
                officer.swat = true;
                officer.sprite_index = spr_swat_guy;
                officer.health = 70;
            }
        }
    }
}

// Roadblocks from wanted 3: barriers across a vertical road, with two police cars.
if (roadblock_cd > 0) roadblock_cd--;
if (wanted_level >= 3 && alive && roadblock_cd <= 0 && instance_number(obj_barrier) == 0) {
    roadblock_cd = 60 * 12;
    var vertical_roads = [565, 1085, 1605, 2125];
    var best_v = vertical_roads[0];
    for (var i = 1; i < array_length(vertical_roads); i++) if (abs(vertical_roads[i] - px) < abs(best_v - px)) best_v = vertical_roads[i];
    // Middle of a road segment, away from intersections.
    var seg = [770, 1290, 1810, 2330];
    var ry = -1;
    for (var j = 0; j < array_length(seg); j++) {
        if (abs(seg[j] - py) > 380 && abs(seg[j] - py) < 1000) ry = seg[j];
    }
    if (ry > 0) {
        if (!mission_on) mission_text = "Posto di blocco in arrivo!";
        for (var k = -2; k <= 2; k++) {
            var bar = instance_create_layer(best_v + k * 20, ry, "Instances", obj_barrier);
            bar.image_angle = 90;
        }
        for (var side = -1; side <= 1; side += 2) {
            var blk = instance_create_layer(best_v + side * 40, ry + 70, "Instances", obj_car);
            blk.sprite_index = spr_police;
            blk.is_police = true;
            blk.ai = false;
            blk.image_angle = 90 + side * 30;
            blk.max_speed = 6.4;
        }
    }
}

// Arrest: held by an officer for a moment.
if (arrest_timer >= 45 && alive) {
    health = 0;
    arrested = true;
    // The money loss happens once, in the death block below.
}
if (arrest_timer > 0 && !keyboard_check(vk_left) && !keyboard_check(vk_right) && !keyboard_check(vk_up) && !keyboard_check(vk_down)) {
    // stays counting while still
} else if (arrest_timer > 0) arrest_timer = max(0, arrest_timer - 2);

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
            // Wanted 5+: SWAT vans, tougher and faster.
            if (wanted_level >= 5) {
                cop.sprite_index = spr_car_swat;
                cop.max_speed = 7;
                cop.health = 160;
                cop.max_health = 160;
                if (!swat_seen && !mission_on) { mission_text = "Arriva la SWAT!"; swat_seen = true; }
            }
            cop.image_angle = point_direction(sx, sy, x, y);
        }
    }
}

var shx = 0, shy = 0;
if (shake > 0) {
    shake--;
    shx = random_range(-shake, shake) * 0.5;
    shy = random_range(-shake, shake) * 0.5;
}
// Camera looks ahead: toward the mouse on foot, along the road while driving fast.
var lead_x = 0;
var lead_y = 0;
if (in_vehicle && instance_exists(current_vehicle)) {
    lead_x = lengthdir_x(current_vehicle.vel * 22, current_vehicle.direction);
    lead_y = lengthdir_y(current_vehicle.vel * 22, current_vehicle.direction);
} else {
    lead_x = clamp((mouse_x - px) * 0.25, -140, 140);
    lead_y = clamp((mouse_y - py) * 0.25, -110, 110);
}
cam_lead_x += (lead_x - cam_lead_x) * 0.08;
cam_lead_y += (lead_y - cam_lead_y) * 0.08;
// Zoom out a little at speed while driving.
var zoom_target = 1;
if (in_vehicle && instance_exists(current_vehicle)) zoom_target = 1 + min(0.25, abs(current_vehicle.vel) * 0.03);
cam_zoom += (zoom_target - cam_zoom) * 0.05;
camera_set_view_size(view_camera[0], 1280 * cam_zoom, 720 * cam_zoom);
var cam_w = camera_get_view_width(view_camera[0]);
var cam_h = camera_get_view_height(view_camera[0]);
var cam_x = clamp(px + cam_lead_x - cam_w / 2 + shx, 0, max(0, room_width - cam_w));
var cam_y = clamp(py + cam_lead_y - cam_h / 2 + shy, 0, max(0, room_height - cam_h));
camera_set_view_pos(view_camera[0], cam_x, cam_y);

// Walk animation only while walking on foot.
image_speed = (!in_vehicle && point_distance(prev_x, prev_y, x, y) > 0.1) ? 1 : 0;
prev_x = x;
prev_y = y;

// Multiplier drops back to x1 after 10 seconds without a kill.
if (multiplier > 1) {
    mult_timer++;
    if (mult_timer > 600) {
        if (multiplier >= 3) {
            var mr = instance_create_layer(px, py - 30, "Instances", obj_fx);
            mr.fx_text = "Moltiplicatore perso";
            mr.fx_life = 50;
            mr.fx_rise = 0.4;
            mr.fx_fade = true;
        }
        multiplier = 1;
        mult_timer = 0;
    }
}

// Horn (H) while driving.
if (in_vehicle && keyboard_check_pressed(ord("H"))) {
    audio_play_sound(snd_horn, 3, false);
    // Nearby pedestrians and traffic react to the horn.
    var hx = in_vehicle && instance_exists(current_vehicle) ? current_vehicle.x : x;
    var hy = in_vehicle && instance_exists(current_vehicle) ? current_vehicle.y : y;
    with (obj_pedestrian) if (point_distance(x, y, hx, hy) < 160) scared = max(scared, 60);
    with (obj_car) if (ai && point_distance(x, y, hx, hy) < 140) panic = max(panic, 60);
}

// District name banner when the player crosses into another district.
var dpx = in_vehicle && instance_exists(current_vehicle) ? current_vehicle.x : x;
var dname = (dpx < 1100) ? "Zona Industriale" : ((dpx < 2150) ? "Centro" : "Porto");
if (dname != district) {
    district = dname;
    district_timer = 150;
}
if (district_timer > 0) district_timer--;

if (radio_timer > 0) radio_timer--;

rain_timer--;
if (rain_timer <= 0) {
    raining = !raining;
    rain_timer = raining ? 60 * irandom_range(20, 40) : 60 * irandom_range(40, 80);
}
if (raining) {
    for (var i = 0; i < array_length(rain_drops); i++) {
        rain_drops[i][0] -= 2;
        rain_drops[i][1] += rain_drops[i][2];
        if (rain_drops[i][1] > 720) { rain_drops[i][1] = -10; rain_drops[i][0] = irandom(1280); }
        if (rain_drops[i][0] < 0) rain_drops[i][0] += 1280;
    }
}
day_time = (day_time + 1) mod (60 * 240);
if (raining) {
    if (rain_snd == -1 || !audio_is_playing(rain_snd)) rain_snd = audio_play_sound(snd_rain, 0, true);
} else if (rain_snd != -1) {
    audio_stop_sound(rain_snd);
    rain_snd = -1;
}

if (wanted_level > prev_wanted) wanted_flash = 40;
prev_wanted = wanted_level;
if (wanted_flash > 0) wanted_flash--;
if (health < prev_health) hurt_flash = 12;
prev_health = health;
if (hurt_flash > 0) hurt_flash--;

// Occasional lightning during rain.
if (lightning > 0) lightning--;
if (raining && irandom(500) == 0) {
    lightning = 8;
    var thunder = audio_play_sound(snd_explosion, 1, false);
    audio_sound_pitch(thunder, 0.45);
}

// Dust puffs while sprinting on foot.
if (!in_vehicle && alive && keyboard_check(vk_shift) && (keyboard_check(vk_left) || keyboard_check(vk_right) || keyboard_check(vk_up) || keyboard_check(vk_down)) && irandom(5) == 0) {
    var dust = instance_create_layer(x - lengthdir_x(8, image_angle), y - lengthdir_y(8, image_angle), "Instances", obj_fx);
    dust.sprite_index = spr_smoke;
    dust.image_blend = raining ? make_color_rgb(170, 195, 225) : make_color_rgb(190, 180, 165);
    dust.image_xscale = 0.2;
    dust.image_yscale = 0.2;
    dust.image_alpha = 0.45;
    dust.fx_life = 14;
    dust.fx_grow = 0.02;
    dust.fx_fade = true;
    dust.depth = 60;
}

// Flash the money counter when cash changes.
if (cash != prev_cash) { cash_flash = 20; prev_cash = cash; }
if (cash_flash > 0) cash_flash--;

// Save the best amount of money reached.
if (cash > best_cash) {
    best_cash = cash;
    ini_open("portcity_best.ini");
    ini_write_real("record", "cash", best_cash);
    ini_close();
}
