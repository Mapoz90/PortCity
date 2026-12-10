// District grid: blocks of buildings, streets between them.
var origin = 180;
var stride = 520;
var cols = 5;
var rows = 5;

for (var c = 0; c < cols; c++) {
    for (var r = 0; r < rows; r++) {
        var bx = origin + c * stride;
        var by = origin + r * stride;
        var b1 = instance_create_layer(bx, by, "Instances", obj_building);
        var b2 = instance_create_layer(bx + 140, by + 20, "Instances", obj_building);
        var b3 = instance_create_layer(bx + 30, by + 150, "Instances", obj_building);
        b1.image_xscale = 1.1;
        b2.image_xscale = 0.9;
        b3.image_yscale = 0.85;

        // Roof style by district: west industrial, centre downtown, east docks.
        var roofs;
        if (c <= 1) roofs = [spr_roof_brick, spr_roof_warehouse, spr_roof_tar];
        else if (c == 2) roofs = [spr_roof_tower, spr_roof_concrete, spr_roof_tar];
        else roofs = [spr_roof_warehouse, spr_roof_garden, spr_roof_concrete];
        b1.sprite_index = roofs[(c + r) mod 3];
        b2.sprite_index = roofs[(c + r + 1) mod 3];
        b3.sprite_index = roofs[(c + r + 2) mod 3];

        // Rooftop signs in the downtown district.
        if (c == 2 && r == 1) { b1.sign_text = "PORT CITY"; b1.sign_col = make_color_rgb(255, 80, 120); }
        if (c == 2 && r == 3) { b2.sign_text = "HOTEL"; b2.sign_col = make_color_rgb(80, 220, 255); }
        if (c == 1 && r == 2) { b3.sign_text = "BAR"; b3.sign_col = make_color_rgb(255, 210, 60); }
        if (c == 3 && r == 2) { b1.sign_text = "DOCKS"; b1.sign_col = make_color_rgb(120, 255, 140); }
    }
}

// Ground: roads, sidewalks, markings, props and building shadows.
instance_create_layer(0, 0, "Instances", obj_city);

// Traffic on the streets (the gaps between blocks).
for (var i = 0; i < 26; i++) {
    var street_c = irandom(cols);
    var street_r = irandom(rows - 1);
    var horizontal = (i mod 2 == 0);
    var cx, cy, ang;
    // Road centres: vertical roads at 45 + n*520, horizontal roads at 511 + n*520.
    // Each direction keeps to its right lane.
    if (horizontal) {
        cx = origin + street_c * stride + irandom(200);
        cy = 511 + street_r * stride + 26;
        ang = 0;
    } else {
        cx = 45 + street_c * stride - 26;
        cy = origin + street_r * stride + irandom(200);
        ang = 90;
    }
    var car = instance_create_layer(cx, cy, "Instances", obj_car);
    car.image_angle = ang;
    car.direction = ang;
    // Traffic mix: sedans in three colours, sports cars, taxis, vans, trucks and buses.
    var kind = i mod 9;
    if (kind == 0) {
        car.sprite_index = spr_car_sports;
        car.max_speed = 7;
    } else if (kind == 1 || kind == 6) {
        car.sprite_index = spr_car_taxi;
        car.max_speed = 6;
    } else if (kind == 2) {
        car.sprite_index = spr_car_van;
        car.max_speed = 5;
    } else if (kind == 4) {
        car.sprite_index = spr_car_truck;
        car.max_speed = 4.4;
    } else if (kind == 7) {
        car.sprite_index = spr_car_bus;
        car.max_speed = 4.2;
    } else if (kind == 3) {
        car.sprite_index = spr_car_sedan_blue;
    } else if (kind == 5) {
        car.sprite_index = spr_car_sedan_white;
    }
}

// A few parked police cars. More spawn when you are wanted.
for (var p = 0; p < 4; p++) {
    var cop = instance_create_layer(45 + irandom(cols) * stride + 70, 511 + irandom(rows) * stride - 60, "Instances", obj_car);
    cop.sprite_index = spr_police;
    cop.is_police = true;
    cop.ai = false;
    cop.max_speed = 6.4;
    cop.image_angle = 90;
}

// Pedestrians on sidewalks.
var by1 = 371; // south edge of the first block row
for (var n = 0; n < 60; n++) {
    var pc = irandom(cols - 1);
    var pr = irandom(rows - 1);
    // Spread people over the four sidewalks around each block.
    var side = n mod 4;
    var pedx, pedy;
    if (side == 0) { pedx = origin + pc * stride + irandom(230); pedy = by1 + pr * stride + 18; }
    else if (side == 1) { pedx = origin + pc * stride + irandom(230); pedy = by1 + pr * stride - 258; }
    else if (side == 2) { pedx = origin + pc * stride - 72; pedy = by1 + pr * stride - 240 + irandom(240); }
    else { pedx = origin + pc * stride + 202; pedy = by1 + pr * stride - 240 + irandom(240); }
    instance_create_layer(pedx, pedy, "Instances", obj_pedestrian);
}

// Three phone jobs.
var phones = [
    {xx: origin + 0 * stride - 70, yy: origin + 240, kind: "deliver", gang: "west", text: "Ovest: ruba un'auto e portala al punto giallo.", gx: origin + 4 * stride - 40, gy: origin + 3 * stride + 250, limit: 60 * 50},
    {xx: origin + 4 * stride - 70, yy: origin + 2 * stride + 240, kind: "hit", gang: "east", text: "Est: elimina il bersaglio rosso.", gx: 0, gy: 0, limit: 60 * 40},
    {xx: origin + 2 * stride - 70, yy: origin + 4 * stride + 40, kind: "survive", gang: "west", text: "Ovest: resta vivo mentre la polizia ti cerca.", gx: 0, gy: 0, limit: 60 * 25},
    {xx: origin + 2 * stride - 70, yy: origin + 1 * stride + 240, kind: "frenzy", gang: "centre", text: "Centro: Kill Frenzy! Elimina 10 persone prima dello scadere.", gx: 0, gy: 0, limit: 60 * 45},
    {xx: origin + 3 * stride - 70, yy: origin + 3 * stride + 240, kind: "steal", gang: "centre", text: "Centro: ruba l'auto gialla e portala al punto.", gx: origin + 0 * stride + 40, gy: origin + 4 * stride + 250, limit: 60 * 55},
    {xx: origin + 4 * stride - 70, yy: origin + 0 * stride + 240, kind: "deliver", gang: "east", text: "Est: porta un'auto al punto giallo.", gx: origin + 1 * stride - 40, gy: origin + 0 * stride + 250, limit: 60 * 45},
    {xx: origin + 0 * stride - 70, yy: origin + 3 * stride + 240, kind: "hit", gang: "west", text: "Ovest: elimina il bersaglio rosso.", gx: 0, gy: 0, limit: 60 * 40},
    {xx: origin + 3 * stride - 70, yy: origin + 0 * stride + 240, kind: "survive", gang: "centre", text: "Centro: resta vivo mentre la polizia ti cerca.", gx: 0, gy: 0, limit: 60 * 30},
    {xx: origin + 1 * stride - 70, yy: origin + 2 * stride + 240, kind: "frenzy", gang: "east", text: "Est: Kill Frenzy! Elimina 8 persone prima dello scadere.", gx: 0, gy: 0, limit: 60 * 40},
    {xx: origin + 1 * stride - 70, yy: origin + 4 * stride + 240, kind: "steal", gang: "west", text: "Ovest: ruba l'auto gialla e portala al punto.", gx: origin + 4 * stride + 40, gy: origin + 1 * stride + 250, limit: 60 * 60}
];

for (var i = 0; i < array_length(phones); i++) {
    var spec = phones[i];
    var phone = instance_create_layer(spec.xx, spec.yy, "Instances", obj_phone);
    phone.kind = spec.kind;
    phone.gang = spec.gang;
    phone.blurb = spec.text;
    phone.goal_x = spec.gx;
    phone.goal_y = spec.gy;
    phone.limit = spec.limit;
    if (spec.kind == "frenzy" && spec.gang == "east") phone.frenzy_count = 8;
    if (spec.kind == "hit") {
        var mark;
        if (spec.gang == "west") mark = instance_create_layer(origin + 1 * stride + 90, origin + 4 * stride + 300, "Instances", obj_pedestrian);
        else mark = instance_create_layer(origin + 3 * stride + 90, origin + 1 * stride + 300, "Instances", obj_pedestrian);
        mark.gang = (spec.gang == "west") ? "east" : "west";
        phone.target = mark;
    }
}

if (!instance_exists(obj_player)) {
    var hero = instance_create_layer(140, 260, "Instances", obj_player);
    hero.respawn_x = hero.x;
    hero.respawn_y = hero.y;
} else {
    obj_player.respawn_x = obj_player.x;
    obj_player.respawn_y = obj_player.y;
}

// Weapon pickups on sidewalks.
var picks = [
    ["smg", 1, 0], ["shotgun", 3, 1], ["flame", 0, 3], ["rocket", 4, 4],
    ["smg", 2, 2], ["shotgun", 1, 4], ["pistol", 4, 0], ["rocket", 2, 0]
];
for (var i = 0; i < array_length(picks); i++) {
    var pk = picks[i];
    var pick = instance_create_layer(127 + pk[1] * stride - 18, 371 + pk[2] * stride + 18, "Instances", obj_pickup);
    pick.weapon = pk[0];
    if (pk[0] == "smg") pick.sprite_index = spr_pick_smg;
    if (pk[0] == "shotgun") pick.sprite_index = spr_pick_shotgun;
    if (pk[0] == "flame") pick.sprite_index = spr_pick_flame;
    if (pk[0] == "rocket") pick.sprite_index = spr_pick_rocket;
}

// Health kits on sidewalks.
var kits = [[0, 1], [2, 3], [4, 2], [3, 4], [1, 2]];
for (var k = 0; k < array_length(kits); k++) {
    var kit = instance_create_layer(127 + kits[k][0] * stride + 200, 371 + kits[k][1] * stride + 18, "Instances", obj_pickup);
    kit.weapon = "health";
    kit.sprite_index = spr_pick_health;
}

// Extra lives, one per district.
var life_spots = [[0, 4], [2, 0], [4, 4]];
for (var lf = 0; lf < array_length(life_spots); lf++) {
    var life = instance_create_layer(127 + life_spots[lf][0] * stride + 30, 371 + life_spots[lf][1] * stride + 18, "Instances", obj_pickup);
    life.weapon = "life";
    life.sprite_index = spr_pick_life;
}

// Parked cars along the kerbs, empty so they can be taken freely.
var parked = [[spr_car_sedan_white, 0], [spr_car_van, 1], [spr_car_taxi, 0], [spr_car_sports, 2], [spr_car_sedan_blue, 1], [spr_car_truck, 0]];
for (var q = 0; q < 12; q++) {
    var pc2 = q mod cols;
    var pr2 = (q * 2) mod rows;
    var pk_car = instance_create_layer(127 + pc2 * stride - 16, 150 + pr2 * stride + (q mod 3) * 60, "Instances", obj_car);
    pk_car.sprite_index = parked[q mod array_length(parked)][0];
    pk_car.ai = false;
    pk_car.vel = 0;
    pk_car.image_angle = 90;
    pk_car.direction = 90;
}

// Armor vests.
var vests = [[1, 1], [3, 2], [0, 4], [4, 3]];
for (var v = 0; v < array_length(vests); v++) {
    var vest = instance_create_layer(127 + vests[v][0] * stride + 110, 132 + vests[v][1] * stride - 16, "Instances", obj_pickup);
    vest.weapon = "armor";
    vest.sprite_index = spr_pick_armor;
}

// Repair pickups on the roads, useful while driving.
var reps = [[0, 0], [2, 1], [4, 2], [1, 3], [3, 4]];
for (var rp = 0; rp < array_length(reps); rp++) {
    var rep_pick = instance_create_layer(45 + reps[rp][0] * stride + 26, 511 + reps[rp][1] * stride, "Instances", obj_pickup);
    rep_pick.weapon = "repair";
    rep_pick.sprite_index = spr_pick_repair;
}

// Bribes: pay $500 to clear the wanted level.
var bribes = [[1, 0], [3, 1], [0, 3], [4, 4]];
for (var br = 0; br < array_length(bribes); br++) {
    var bribe = instance_create_layer(127 + bribes[br][0] * stride + 60, 371 + bribes[br][1] * stride + 18, "Instances", obj_pickup);
    bribe.weapon = "bribe";
    bribe.sprite_index = spr_star;
}
