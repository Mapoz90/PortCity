if (instance_exists(obj_player) && obj_player.paused) exit;
if (!instance_exists(obj_player) || obj_player.wanted_level < 3) instance_destroy();
