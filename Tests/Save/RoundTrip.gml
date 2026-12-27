if (_r.stage == 1 && _r.ticks == (room == rm_iwato01 ? 110 : 60) && room == _r.target) {
    global.game.restart_room = room;
    global.game.restart_x = o_player.x;
    global.game.restart_y = o_player.y;
    scr_save_game();
    global.game.restart_x = -999;
    scr_load_game(1, false);
    var _probeOK = rogue_qa_probe(_r.ticks) == _r.ticks + 1;
    if (_r.qaFrames == 3 && _probeOK && (room != rm_iwato01 || _r.aimOK) && _r.monitorOK && _r.mon.independent && !_r.mon.inputs && !_r.mon.stats && !_r.mon.recording && _r.drawn && _r.configOK && global.game.restart_x == o_player.x && global.game.restart_room == room) {
        var _out = file_text_open_write("phase1.txt");
        file_text_write_string(_out,room_get_name(room) + "|" + string(_r.dash) + "|" + working_directory);
        file_text_close(_out);
    }
    _r.stage = 2;
}
if (_r.stage == 2 && _r.ticks >= (room == rm_iwato01 ? 150 : 100)) {
    global.rogue_completed = true;
    game_restart();
}
