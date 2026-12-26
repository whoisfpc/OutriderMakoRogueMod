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
if (_r.stage == 0 && _r.ticks == 12) {
    _r.monitorOK = _r.mon.defaultsOK && _r.mon.statusDrawn && _r.mon.padDrawn
        && array_length(_r.mon.actions) > 0 && array_length(_r.mon.presses) > 0;
}
if (_r.stage == 0 && _r.ticks == 46) screen_save("monitor.png");
