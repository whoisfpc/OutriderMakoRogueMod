// Begin Step: observe physical face buttons, independent of gameplay bindings.
var _mon = global.rogue.mon;
var _statsKey = keyboard_check_pressed(118);
var _padKey = keyboard_check_pressed(119);
var _logKey = keyboard_check_pressed(120);
__QA_KEYS__
if (_statsKey) _mon.stats = !_mon.stats;
if (_padKey) _mon.inputs = !_mon.inputs;
if (_mon.notice > 0) _mon.notice--;
if (_logKey) {
    _mon.recording = !_mon.recording;
    _mon.notice = 75;
    show_debug_message("MAKO_EVT|" + string(_mon.tick) + "|" + room_get_name(room) + (_mon.recording ? "|START" : "|STOP"));
}
if (!_mon.stats && !_mon.inputs && !_mon.recording) {
    _mon.owner = noone;
    exit;
}
if (!global.pause) _mon.tick++;
_mon.tag = "MAKO_EVT|" + string(_mon.tick) + "|" + room_get_name(room) + "|";
if (!instance_exists(o_player) || instance_exists(o_room_transition)) {
    _mon.owner = noone;
    exit;
}
var _actor = o_player.id;
var _fresh = _mon.owner != _actor;
if (_fresh) {
    _mon.owner = _actor;
    _mon.since = _mon.tick;
    _mon.actions = [];
    _mon.presses = [];
    _mon.flash = array_create(4,0);
    _mon.partial = true;
    _mon.focus = "";
    _mon.lastWindow = "-";
    _mon.nectar = -1;
}
if (_mon.recording && (_fresh || _logKey)) {
    show_debug_message(_mon.tag + "STATE|" + _actor.sm.cur_state_name() + "|snapshot");
    _mon.focus = "";
    _mon.lastWindow = "-";
    _mon.nectar = -1;
}
if (!_mon.inputs && !_mon.recording) {
    if (_padKey || _logKey) _mon.flash = array_create(4,0);
    exit;
}
var _slot = o_input.gpslot;
_mon.connected = _slot >= 0 && gamepad_is_connected(_slot);
var _keys = [o_input.key_jump,o_input.key_attack_sub,o_input.key_attack_main,o_input.key_interact];
var _labels = ["Jump","Sub","Main","Use"];
for (var _n = 0; _n < 4; _n++) {
    var _btn = 32769 + _n;
    _mon.down[_n] = _mon.connected && gamepad_button_check(_slot, _btn);
    _mon.flash[_n] = max(0, _mon.flash[_n] - 1);
    var _hit = _mon.connected && gamepad_button_check_pressed(_slot, _btn);
    __QA_PRESS__
    if (_hit) _mon.flash[_n] = 5;
    var _keyHit = keyboard_check_pressed(_keys[_n]);
    if (!_hit && !_keyHit) continue;
    var _label = _hit ? _mon.letters[_n] : "";
    if (_keyHit) _label += " K:" + _labels[_n];
    array_push(_mon.presses, _label);
    if (array_length(_mon.presses) > 4) array_delete(_mon.presses, 0, 1);
    if (_mon.recording) show_debug_message(_mon.tag + "PRESS|" + _label);
}
