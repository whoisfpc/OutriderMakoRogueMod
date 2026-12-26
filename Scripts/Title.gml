var _r = global.rogue;
if (_r.test && variable_global_exists("rogue_completed")) {
    if (++_r.ticks == 120) game_end();
    exit;
}
if (_r.target != -1 && !_r.started && !instance_exists(o_room_transition)) {
    _r.started = true;
    global.system_setting.save_slot = 1;
    scr_dev_setup();
}
if (_r.started) exit;
