driver = noone;
max_speed = 5.5;
accel = 0.12;
handling = 2.4;
health = 80;
is_police = false;
ai = true;
vel = 0;
image_angle = irandom(360);
direction = image_angle;

// Driving feel and damage state.
move_dir = image_angle;
move_ready = false;
max_health = health;
burning = 0;
smoke_cd = 0;
hit_cd = 0;
panic = 0;
skid = 0;
prev_mark_x = x;
prev_mark_y = y;
engine_snd = -1;
siren_snd = -1;
prev_vel = 0;
braking = false;
tyre_smoke_cd = 0;
exhaust_cd = 0;
