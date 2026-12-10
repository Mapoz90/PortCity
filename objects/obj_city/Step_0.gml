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
