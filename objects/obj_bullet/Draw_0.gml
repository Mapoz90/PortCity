if (kind == "rocket" || kind == "flame") {
    draw_self();
    exit;
}
draw_set_color(c_yellow);
draw_line_width(x, y, x - lengthdir_x(kind == "pellet" ? 6 : 10, direction), y - lengthdir_y(kind == "pellet" ? 6 : 10, direction), 2);
