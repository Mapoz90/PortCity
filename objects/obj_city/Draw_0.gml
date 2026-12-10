if (!surface_exists(city_surface)) {
    city_surface = surface_create(room_width, room_height);
    surface_set_target(city_surface);
    draw_clear_alpha(c_black, 0);

    var stride = 520;
    var cols = 5;
    var rows = 5;
    var walk = 36; // sidewalk width

    // Pavement colour per district: west (industrial), downtown, east (docks).
    var pave_w = make_color_rgb(104, 92, 80);
    var pave_c = make_color_rgb(112, 110, 108);
    var pave_e = make_color_rgb(86, 98, 92);
    var asphalt = make_color_rgb(44, 44, 48);
    var asphalt_grain = make_color_rgb(58, 58, 62);
    var curb = make_color_rgb(168, 164, 154);
    var curb_dark = make_color_rgb(70, 68, 66);
    var lane = make_color_rgb(214, 186, 72);
    var white = make_color_rgb(214, 214, 206);

    // Blocks occupy these spans; the gaps between them are the streets.
    // x: block c spans 127..363 + c*520 ; y: block r spans 132..371 + r*520
    var bx0 = 127, bx1 = 363, by0 = 132, by1 = 371;

    // Base: pavement everywhere, tinted by district.
    draw_set_color(pave_c);
    draw_rectangle(0, 0, room_width, room_height, false);
    draw_set_color(pave_w);
    draw_rectangle(0, 0, bx1 + 1 * stride + walk + 120, room_height, false);
    draw_set_color(pave_e);
    draw_rectangle(bx0 + 3 * stride - walk - 120, 0, room_width, room_height, false);

    // Pavement tiles.
    draw_set_color(c_black);
    draw_set_alpha(0.10);
    for (var tx = 0; tx < room_width; tx += 32) draw_line(tx, 0, tx, room_height);
    for (var ty = 0; ty < room_height; ty += 32) draw_line(0, ty, room_width, ty);
    draw_set_alpha(1);

    // Courtyards inside blocks, slightly darker, with cracks.
    for (var c = 0; c < cols; c++) {
        for (var r = 0; r < rows; r++) {
            var x0 = bx0 + c * stride, x1 = bx1 + c * stride;
            var y0 = by0 + r * stride, y1 = by1 + r * stride;
            draw_set_color(c_black);
            draw_set_alpha(0.12);
            draw_rectangle(x0, y0, x1, y1, false);
            draw_set_alpha(0.25);
            var sd = (c * 7 + r * 13) mod 5;
            draw_line(x0 + 20 + sd * 9, y0 + 30, x0 + 70 + sd * 9, y0 + 52);
            draw_line(x0 + 70 + sd * 9, y0 + 52, x0 + 96 + sd * 9, y0 + 110);
            draw_set_alpha(1);
        }
    }

    // Road spans. Vertical roads: left margin, gaps, right side. Horizontal: top margin, gaps, bottom.
    var vx = [];
    array_push(vx, [0, bx0 - walk]);
    for (var c = 0; c < cols - 1; c++) array_push(vx, [bx1 + c * stride + walk, bx0 + (c + 1) * stride - walk]);
    array_push(vx, [bx1 + (cols - 1) * stride + walk, room_width]);
    var hy = [];
    array_push(hy, [0, by0 - walk]);
    for (var r = 0; r < rows - 1; r++) array_push(hy, [by1 + r * stride + walk, by0 + (r + 1) * stride - walk]);
    array_push(hy, [by1 + (rows - 1) * stride + walk, room_height]);

    // Asphalt.
    draw_set_color(asphalt);
    for (var i = 0; i < array_length(vx); i++) draw_rectangle(vx[i][0], 0, vx[i][1], room_height, false);
    for (var j = 0; j < array_length(hy); j++) draw_rectangle(0, hy[j][0], room_width, hy[j][1], false);

    // Asphalt grain.
    draw_set_color(asphalt_grain);
    for (var g = 0; g < 2600; g++) {
        var gx = (g * 7919) mod room_width;
        var gy = (g * 104729) mod room_height;
        draw_point(gx, gy);
    }

    // Kerbs along every road edge.
    for (var i = 0; i < array_length(vx); i++) {
        draw_set_color(curb_dark);
        draw_rectangle(vx[i][0] - 4, 0, vx[i][0] - 1, room_height, false);
        draw_rectangle(vx[i][1] + 1, 0, vx[i][1] + 4, room_height, false);
        draw_set_color(curb);
        draw_rectangle(vx[i][0] - 3, 0, vx[i][0] - 1, room_height, false);
        draw_rectangle(vx[i][1] + 1, 0, vx[i][1] + 3, room_height, false);
    }
    for (var j = 0; j < array_length(hy); j++) {
        draw_set_color(curb_dark);
        draw_rectangle(0, hy[j][0] - 4, room_width, hy[j][0] - 1, false);
        draw_rectangle(0, hy[j][1] + 1, room_width, hy[j][1] + 4, false);
        draw_set_color(curb);
        draw_rectangle(0, hy[j][0] - 3, room_width, hy[j][0] - 1, false);
        draw_rectangle(0, hy[j][1] + 1, room_width, hy[j][1] + 3, false);
    }
    // Crossings: the crossing road covers the kerbs of the other road.
    draw_set_color(asphalt);
    for (var i = 0; i < array_length(vx); i++) {
        for (var j = 0; j < array_length(hy); j++) {
            draw_rectangle(vx[i][0] - 4, hy[j][0], vx[i][1] + 4, hy[j][1], false);
        }
    }

    // Dashed centre lines, skipped inside intersections.
    draw_set_color(lane);
    for (var i = 0; i < array_length(vx); i++) {
        var cx = (vx[i][0] + vx[i][1]) * 0.5;
        for (var yy = 0; yy < room_height; yy += 48) {
            var inside = false;
            for (var j = 0; j < array_length(hy); j++) if (yy + 26 > hy[j][0] - 10 && yy < hy[j][1] + 10) inside = true;
            if (!inside) draw_rectangle(cx - 2, yy, cx + 2, yy + 26, false);
        }
    }
    for (var j = 0; j < array_length(hy); j++) {
        var cy = (hy[j][0] + hy[j][1]) * 0.5;
        for (var xx = 0; xx < room_width; xx += 48) {
            var inside_h = false;
            for (var i = 0; i < array_length(vx); i++) if (xx + 26 > vx[i][0] - 10 && xx < vx[i][1] + 10) inside_h = true;
            if (!inside_h) draw_rectangle(xx, cy - 2, xx + 26, cy + 2, false);
        }
    }

    // Zebra crossings on each side of every intersection.
    draw_set_color(white);
    for (var i = 0; i < array_length(vx); i++) {
        for (var j = 0; j < array_length(hy); j++) {
            var a = vx[i][0], b = vx[i][1], t = hy[j][0], u = hy[j][1];
            for (var s = a + 6; s < b - 8; s += 16) {
                if (t - 22 > 0) draw_rectangle(s, t - 22, s + 8, t - 6, false);
                if (u + 22 < room_height) draw_rectangle(s, u + 6, s + 8, u + 22, false);
            }
            for (var s2 = t + 6; s2 < u - 8; s2 += 16) {
                if (a - 22 > 0) draw_rectangle(a - 22, s2, a - 6, s2 + 8, false);
                if (b + 22 < room_width) draw_rectangle(b + 6, s2, b + 22, s2 + 8, false);
            }
        }
    }

    // Manholes on the asphalt.
    for (var m = 0; m < 70; m++) {
        var mi = m mod array_length(vx);
        var mx = vx[mi][0] + 18 + ((m * 37) mod max(1, vx[mi][1] - vx[mi][0] - 36));
        var my = (m * 311) mod room_height;
        draw_set_color(make_color_rgb(30, 30, 34));
        draw_circle(mx, my, 6, false);
        draw_set_color(make_color_rgb(78, 78, 82));
        draw_circle(mx, my, 6, true);
        if (m mod 6 == 0) array_push(manholes, [mx, my]);
    }

    // Puddles on the roads.
    var puddle = make_color_rgb(70, 84, 104);
    for (var q = 0; q < 70; q++) {
        var qx = (q * 457) mod room_width;
        var qy = (q * 811 + 130) mod room_height;
        var on_v = false;
        var on_h = false;
        for (var n = 0; n < 6; n++) {
            if (abs(qx - (45 + n * stride)) < 70) on_v = true;
            if (abs(qy - (511 + n * stride)) < 70) on_h = true;
        }
        if (!on_v && !on_h) continue;
        draw_set_alpha(0.45);
        draw_set_color(puddle);
        draw_ellipse(qx - 14 - (q mod 9), qy - 7, qx + 14 + (q mod 9), qy + 7, false);
        draw_set_alpha(0.35);
        draw_set_color(make_color_rgb(150, 170, 190));
        draw_ellipse(qx - 6, qy - 3, qx + 2, qy, false);
        draw_set_alpha(1);
    }

    // Street props on the sidewalks: lamps at corners, dumpsters, hydrants, benches, crates.
    var props = [];
    for (var c = 0; c < cols; c++) {
        for (var r = 0; r < rows; r++) {
            var px0 = bx0 + c * stride, px1 = bx1 + c * stride;
            var py0 = by0 + r * stride, py1 = by1 + r * stride;
            var k = (c * 3 + r * 5) mod 4;
            array_push(props, [spr_lamp, px0 - 18, py1 + 18]);
            array_push(props, [spr_lamp, px1 + 18, py0 - 18]);
            array_push(lamps, [px0 - 18, py1 + 18]);
            array_push(lamps, [px1 + 18, py0 - 18]);
            if (k != 2) array_push(props, [spr_dumpster, px1 + 18, py1 - 70]);
            if (k == 0 || k == 3) array_push(props, [spr_hydrant, px0 - 18, py0 + 60]);
            if (k == 1) array_push(props, [spr_bench, px0 + 118, py1 + 18]);
            if (c <= 1 && k != 1) array_push(props, [spr_crate, px0 - 18, py1 - 60]);
            if (c >= 3 && k == 2) array_push(props, [spr_crate, px1 + 18, py0 + 80]);
        }
    }
    for (var p = 0; p < array_length(props); p++) {
        draw_set_color(c_black);
        draw_set_alpha(0.28);
        draw_ellipse(props[p][1] - 8 + 3, props[p][2] - 4 + 4, props[p][1] + 8 + 3, props[p][2] + 5 + 4, false);
        draw_set_alpha(1);
    }
    for (var p = 0; p < array_length(props); p++) {
        draw_sprite(props[p][0], 0, props[p][1], props[p][2]);
    }

    // Building shadows, down and to the right.
    with (obj_building) {
        var hw = sprite_width * 0.5;
        var hh = sprite_height * 0.5;
        draw_set_color(c_black);
        draw_set_alpha(0.38);
        draw_rectangle(x - hw + 14, y - hh + 14, x + hw + 14, y + hh + 14, false);
        draw_set_alpha(1);
    }

    surface_reset_target();
}
draw_surface(city_surface, 0, 0);
if (!surface_exists(skid_surface)) {
    skid_surface = surface_create(room_width, room_height);
    surface_set_target(skid_surface);
    draw_clear_alpha(c_black, 0);
    surface_reset_target();
}
draw_surface(skid_surface, 0, 0);

// Street lamps glow at night, drawn above the ground but under the night tint.
if (instance_exists(obj_player)) {
    var phase = obj_player.day_time / (60 * 240);
    var dark = clamp((0.5 - 0.5 * cos(phase * 2 * pi)) * 1.3 - 0.25, 0, 0.55);
    if (dark > 0.05) {
        gpu_set_blendmode(bm_add);
        draw_set_color(make_color_rgb(255, 220, 140));
        for (var l = 0; l < array_length(lamps); l++) {
            draw_set_alpha(dark * 0.5);
            draw_circle(lamps[l][0], lamps[l][1], 46, false);
            draw_set_alpha(dark * 0.6);
            draw_circle(lamps[l][0], lamps[l][1], 22, false);
        }
        draw_set_alpha(1);
        gpu_set_blendmode(bm_normal);
        draw_set_color(c_white);
    }
}
