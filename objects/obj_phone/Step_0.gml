var gang_col = c_lime;
if (gang == "east") gang_col = make_color_rgb(80, 150, 255);
if (gang == "centre") gang_col = make_color_rgb(230, 90, 220);
if (!used) image_blend = merge_color(gang_col, c_white, 0.5 + 0.5 * sin(current_time / 180));
else image_blend = c_gray;
