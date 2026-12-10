var lift = dsin(bob) * 2;
draw_set_alpha(0.3);
draw_set_color(c_black);
draw_ellipse(x - 12, y + 8, x + 12, y + 14, false);
draw_set_alpha(0.35 + 0.15 * dsin(bob));
draw_set_color(c_white);
draw_circle(x, y + lift, 17, false);
draw_set_alpha(1);
draw_sprite(sprite_index, 0, x, y + lift);
