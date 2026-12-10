direction = irandom(360);
walk = 0.7 + random(0.5);
health = 40;
is_target = false;
gang = (x < room_width * 0.5) ? "west" : "east";
image_angle = direction;
