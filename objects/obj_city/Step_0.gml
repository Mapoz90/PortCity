if (instance_exists(obj_player) && obj_player.paused) exit;
// Steam rising from some manholes.
steam_cd--;
if (steam_cd <= 0 && array_length(manholes) > 0) {
    steam_cd = 14;
    var m = manholes[irandom(array_length(manholes) - 1)];
    var puff = instance_create_layer(m[0], m[1], "Instances", obj_fx);
    puff.sprite_index = spr_smoke;
    puff.image_xscale = 0.35;
    puff.image_yscale = 0.35;
    puff.image_alpha = 0.4;
    puff.fx_life = 50;
    puff.fx_rise = 0.35;
    puff.fx_grow = 0.015;
    puff.fx_fade = true;
    puff.depth = 70;
}

// Litter blown along the streets now and then.
litter_cd--;
if (litter_cd <= 0) {
    litter_cd = 25 + irandom(30);
    var cam = view_camera[0];
    var lx = camera_get_view_x(cam) + irandom(camera_get_view_width(cam));
    var ly = camera_get_view_y(cam) + irandom(camera_get_view_height(cam));
    var litter = instance_create_layer(lx, ly, "Instances", obj_fx);
    litter.sprite_index = spr_spark;
    litter.image_blend = choose(make_color_rgb(220, 220, 210), make_color_rgb(180, 150, 90), make_color_rgb(150, 150, 150));
    litter.image_xscale = 0.35;
    litter.image_yscale = 0.25;
    litter.direction = 200 + irandom(20);
    litter.speed = 1 + random(1.5);
    litter.fx_life = 90;
    litter.fx_fade = true;
    litter.depth = 75;
}

// Rain splashes on the ground.
if (instance_exists(obj_player) && obj_player.raining && irandom(1) == 0) {
    var cam = view_camera[0];
    var rx = camera_get_view_x(cam) + irandom(camera_get_view_width(cam));
    var ry = camera_get_view_y(cam) + irandom(camera_get_view_height(cam));
    var splash = instance_create_layer(rx, ry, "Instances", obj_fx);
    splash.sprite_index = spr_spark;
    splash.image_blend = make_color_rgb(180, 200, 230);
    splash.image_xscale = 0.25;
    splash.image_yscale = 0.25;
    splash.image_alpha = 0.6;
    splash.fx_life = 8;
    splash.fx_grow = 0.06;
    splash.fx_fade = true;
    splash.depth = 75;
}

// Keep the streets populated: replace pedestrians who died, away from the player's view.
if (instance_exists(obj_player) && obj_player.alive && instance_number(obj_pedestrian) < 60 && irandom(90) == 0) {
    var origin = 180;
    var stride = 520;
    var pc = irandom(4);
    var pr = irandom(4);
    var side = irandom(3);
    var pedx, pedy;
    if (side == 0) { pedx = origin + pc * stride + irandom(230); pedy = 371 + pr * stride + 18; }
    else if (side == 1) { pedx = origin + pc * stride + irandom(230); pedy = 371 + pr * stride - 258; }
    else if (side == 2) { pedx = origin + pc * stride - 72; pedy = 371 + pr * stride - 240 + irandom(240); }
    else { pedx = origin + pc * stride + 202; pedy = 371 + pr * stride - 240 + irandom(240); }
    var vcam = view_camera[0];
    var on_screen = pedx > camera_get_view_x(vcam) - 40 && pedx < camera_get_view_x(vcam) + camera_get_view_width(vcam) + 40 && pedy > camera_get_view_y(vcam) - 40 && pedy < camera_get_view_y(vcam) + camera_get_view_height(vcam) + 40;
    if (!on_screen && !position_meeting(pedx, pedy, obj_building)) instance_create_layer(pedx, pedy, "Instances", obj_pedestrian);
}

// Replace destroyed traffic with new cars on the roads, away from the player's view.
if (instance_exists(obj_player) && obj_player.alive && irandom(120) == 0) {
    var traffic = 0;
    with (obj_car) if (!is_police) traffic++;
    if (traffic < 38) {
        var stride = 520;
        var origin = 180;
        var street_c = irandom(5);
        var street_r = irandom(4);
        var horizontal = irandom(1) == 0;
        var cx, cy, ang;
        if (horizontal) {
            cx = origin + street_c * stride + irandom(200);
            cy = 511 + street_r * stride + 26;
            ang = 0;
        } else {
            cx = 45 + street_c * stride - 26;
            cy = origin + street_r * stride + irandom(200);
            ang = 90;
        }
        var vcam = view_camera[0];
        var on_screen = cx > camera_get_view_x(vcam) - 80 && cx < camera_get_view_x(vcam) + camera_get_view_width(vcam) + 80 && cy > camera_get_view_y(vcam) - 80 && cy < camera_get_view_y(vcam) + camera_get_view_height(vcam) + 80;
        if (!on_screen && cx > 20 && cy > 20 && cx < room_width - 20 && cy < room_height - 20 && !position_meeting(cx, cy, obj_car) && !position_meeting(cx, cy, obj_building)) {
            var car = instance_create_layer(cx, cy, "Instances", obj_car);
            car.image_angle = ang;
            car.direction = ang;
            var kind = irandom(8);
            if (kind == 0) { car.sprite_index = spr_car_sports; car.max_speed = 7; }
            else if (kind == 1 || kind == 6) { car.sprite_index = spr_car_taxi; car.max_speed = 6; }
            else if (kind == 2) { car.sprite_index = spr_car_van; car.max_speed = 5; }
            else if (kind == 4) { car.sprite_index = spr_car_truck; car.max_speed = 4.4; }
            else if (kind == 7) { car.sprite_index = spr_car_bus; car.max_speed = 4.2; }
            else if (kind == 3) car.sprite_index = spr_car_sedan_blue;
            else if (kind == 5) car.sprite_index = spr_car_sedan_white;
        }
    }
}
