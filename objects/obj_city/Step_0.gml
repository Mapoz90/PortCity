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
