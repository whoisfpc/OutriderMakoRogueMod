// Run only under the disposable QA profile. Exercise the same reload path as F5.
if (_r.stage == 0 && (_r.ticks == 4 || _r.ticks == 10)) {
    var _qa = file_text_open_write("qa.json");
    file_text_write_string(_qa, _r.ticks == 4 ? @'{"dash_multiplier":1.25}' : @'{"dash_multiplier":42}');
    file_text_close(_qa);
    _r.reload = true;
}
if (_r.stage == 0 && _r.ticks == 15) {
    _r.configOK = _r.dash == 1.25 && string_pos("Invalid",_r.msg) == 1;
    o_player.hp.set_val(5);
}
if (_r.stage == 1 && _r.ticks == 60 && room == _r.target) {
    global.game.restart_room = room;
    global.game.restart_x = o_player.x;
    global.game.restart_y = o_player.y;
    scr_save_game();
    global.game.restart_x = -999;
    scr_load_game(1, false);
    if (_r.drawn && _r.configOK && global.game.restart_x == o_player.x && global.game.restart_room == room) {
        var _out = file_text_open_write("phase1.txt");
        file_text_write_string(_out,room_get_name(room) + "|" + string(_r.dash) + "|" + working_directory);
        file_text_close(_out);
    }
    _r.stage = 2;
}
if (_r.stage == 2 && _r.ticks >= 100) {
    global.rogue_completed = true;
    game_restart();
}
