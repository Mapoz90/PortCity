direction = irandom(3) * 90;
walk = 0.7 + random(0.5);
health = 40;
is_target = false;
// Three districts: west gang, centre gang, east gang.
gang = (x < 1100) ? "west" : ((x < 2150) ? "centre" : "east");
image_angle = direction;

sprite_index = choose(spr_pedestrian, spr_ped_2, spr_ped_3, spr_ped_4, spr_ped_5, spr_ped_6);
image_speed = 1;
prev_x = x;
prev_y = y;
scared = 0;
knock = 0;
knock_dir = 0;
shoot_cd = irandom(60);
choose_col = choose(c_red, c_blue, make_color_rgb(240, 200, 40), make_color_rgb(40, 160, 90), make_color_rgb(150, 60, 180));
on_fire = 0;
