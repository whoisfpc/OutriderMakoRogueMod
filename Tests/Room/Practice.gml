var _r = global.rogue;
if (room != _r.target || instance_exists(o_room_transition) || !instance_exists(o_player) || !instance_exists(o_hud)) exit;
if (!global.game.is_playing() || global.pause) exit;
_r.ticks++;
if (room == rm_tuto04) {
    if (_r.ticks == 10) {
        _r.stock = global.inventory.get_item_num(37);
        global.inventory.set_item_num(37, 0);
        o_hud.player.update();
        _r.emptyOK = true;
    }
    if (_r.ticks >= 22 && _r.ticks <= 65) {
        _r.emptyOK = _r.emptyOK && !o_player.sm.is_current(74) && !o_player.sm.is_current(112)
            && !o_tuto.tutorial.pouring.checkmark && !o_tuto.tutorial.rogueQuickDone
            && global.inventory.get_item_num(37) == 0;
    }
    if (_r.ticks == 60) {
        var _messages = o_sys_messagebox_mgr.entries;
        var _warnings = 0;
        for (var _i = 0; _i < array_length(_messages); _i++) {
            if (_messages[_i].text == scr_text_get(2035)) _warnings++;
        }
        show_debug_message("QA empty nectar warnings " + string(_warnings));
        _r.emptyOK = _r.emptyOK && _warnings == 1;
        screen_save("practice-empty.png");
    }
    if (_r.ticks == 70) {
        global.inventory.set_item_num(37, _r.stock);
        o_hud.player.update();
    }
}
if (_r.ticks == 80) {
    _r.initial = global.inventory.get_item_num(37);
    if (room == rm_tuto04) {
        var _lesson = o_tuto.tutorial;
        _r.practiceOK = _r.emptyOK && !_lesson.pouring.checkmark && !_lesson.rogueQuickDone && o_tuto.rogueHint.line_num == 0;
        screen_save("practice.png");
    }
}
if (room == rm_tuto04 && (_r.ticks == 145 || _r.ticks == 185 || _r.ticks == 225)) {
    var _lesson4 = o_tuto.tutorial;
    var _spent = _r.initial - global.inventory.get_item_num(37);
    show_debug_message("QA pour tasks " + string([_r.ticks, _spent, _lesson4.pouring.checkmark, _lesson4.rogueQuickDone]));
    _r.practiceOK = _r.practiceOK && !_lesson4.tenchu.checkmark
        && _lesson4.pouring.checkmark == (_r.ticks != 145)
        && _lesson4.rogueQuickDone == (_r.ticks != 225)
        && _spent == (1 + (_r.ticks - 145) div 40);
    if (_r.ticks == 145) screen_save("practice-quick.png");
    if (_r.ticks == 185) {
        _lesson4.init();
        _r.practiceOK = _r.practiceOK && !_lesson4.pouring.checkmark && !_lesson4.rogueQuickDone;
    }
    if (_r.ticks == 225) screen_save("practice-manual.png");
}
if (_r.ticks == (room == rm_tuto04 ? 230 : 160)) {
    var _ok = (room == rm_test) ? instance_exists(o_ene_gyokuro) : instance_exists(o_tuto);
    if (room == rm_tuto04) _ok = _ok && _r.practiceOK;
    if (_ok) {
        var _out = file_text_open_write("phase1.txt");
        file_text_write_string(_out, room_get_name(room) + "|practice|" + working_directory);
        file_text_close(_out);
    }
    global.rogue_completed = true;
    game_restart();
}
