/// @function scr_explode(x, y, radius)
/// Explosion: visual, damages pedestrians, cars and the player nearby.
function scr_explode(_x, _y, _r) {
    // Scorch mark left on the road.
    if (instance_exists(obj_city) && surface_exists(obj_city.skid_surface)) {
        surface_set_target(obj_city.skid_surface);
        draw_set_alpha(0.55);
        draw_set_color(make_color_rgb(18, 16, 15));
        draw_circle(_x, _y, 26, false);
        draw_set_alpha(0.35);
        draw_circle(_x, _y, 36, false);
        draw_set_alpha(1);
        draw_set_color(c_white);
        surface_reset_target();
    }
    audio_play_sound(snd_explosion, 5, false);
    for (var db = 0; db < 7; db++) {
        var bit = instance_create_layer(_x, _y, "Instances", obj_fx);
        bit.sprite_index = spr_spark;
        bit.image_blend = choose(make_color_rgb(60, 55, 50), make_color_rgb(120, 110, 100), c_orange);
        bit.image_angle = irandom(360);
        bit.direction = irandom(360);
        bit.speed = 2 + random(3);
        bit.fx_life = 18 + irandom(12);
        bit.fx_fade = true;
    }
    var boom = instance_create_layer(_x, _y, "Instances", obj_fx);
    boom.sprite_index = spr_explosion;
    boom.image_angle = irandom(360);
    boom.image_xscale = _r / 40;
    boom.image_yscale = _r / 40;
    boom.fx_life = 28;
    for (var sm = 0; sm < 4; sm++) {
        var puff = instance_create_layer(_x + irandom_range(-14, 14), _y + irandom_range(-14, 14), "Instances", obj_fx);
        puff.sprite_index = spr_smoke;
        puff.fx_life = 40 + irandom(20);
        puff.fx_rise = 0.3;
        puff.fx_grow = 0.02;
        puff.fx_fade = true;
        puff.depth = -40;
    }
    with (obj_pedestrian) {
        if (point_distance(x, y, _x, _y) < _r) health -= 80;
        else if (point_distance(x, y, _x, _y) < _r * 4) scared = max(scared, 150);
    }
    with (obj_cop) {
        if (point_distance(x, y, _x, _y) < _r) health -= 80;
    }
    with (obj_car) {
        if (point_distance(x, y, _x, _y) < _r + 10) health -= 70;
    }
    if (instance_exists(obj_player)) {
        var ppx = obj_player.x;
        var ppy = obj_player.y;
        var pd = point_distance(ppx, ppy, _x, _y);
        if (pd < _r) obj_player.health -= 50 * (1 - pd / _r) + 10;
        obj_player.shake = 14;
        if (pd < _r * 2) obj_player.boom_flash = 6;
        obj_player.wanted_level = min(6, obj_player.wanted_level + 1);
        obj_player.wanted_cool = 0;
    }
}
