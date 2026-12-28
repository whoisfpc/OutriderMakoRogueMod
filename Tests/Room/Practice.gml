var _r = global.rogue;
if (room != _r.target || instance_exists(o_room_transition) || !instance_exists(o_player) || !instance_exists(o_hud)) exit;
if (!global.game.is_playing() || global.pause) exit;
_r.ticks++;
if (_r.ticks == 80) {
    _r.initial = global.inventory.get_item_num(37);
    if (room == rm_tuto04) _r.unchecked = o_tuto.tutorial.pouring.checkmark == 0;
    if (room == rm_tuto04) screen_save("practice.png");
}
if (_r.ticks == 160) {
    var _ok = (room == rm_test) ? instance_exists(o_ene_gyokuro) : instance_exists(o_tuto);
    if (room == rm_tuto04 && _ok) {
        var _left = global.inventory.get_item_num(37);
        show_debug_message("QA practice " + string([_r.initial, _left, o_tuto.tutorial.pouring.checkmark, o_tuto.rogueHint.line_num]));
        _ok = _r.unchecked && o_tuto.tutorial.pouring.checkmark == 1 && _left == _r.initial - 1 && o_tuto.rogueHint.line_num == 0;
    }
    if (_ok) {
        var _out = file_text_open_write("phase1.txt");
        file_text_write_string(_out, room_get_name(room) + "|practice|" + working_directory);
        file_text_close(_out);
    }
    global.rogue_completed = true;
    game_restart();
}
