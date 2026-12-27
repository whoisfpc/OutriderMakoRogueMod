if (_r.stage == 0 && _r.ticks == 1) {
    _r.qaFrames = 0;
    instance_create_depth(0, 0, -15000, o_rogue_qa);
}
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

// Swap in a test reticle only during the predicate call, before and after destruction.
if (_r.stage == 1 && room == rm_iwato01 && (_r.ticks == 107 || _r.ticks == 108)) {
    if (_r.ticks == 107) {
        _r.qaAim = instance_create_depth(0, 0, -15000, o_dash_aim);
        _r.aimOK = true;
    }
    var _enemyQA = instance_find(o_ene_gyokuro, 0);
    var _savedAim = o_player.dash_aim;
    o_player.dash_aim = _r.qaAim;
    _r.aimOK = _r.aimOK && instance_exists(_enemyQA) && (instance_exists(_r.qaAim) == (_r.ticks == 107))
        && !should_return_to_patrol_if_player_aim_to_me(_enemyQA, 100);
    o_player.dash_aim = _savedAim;
    if (_r.ticks == 107) instance_destroy(_r.qaAim);
    else show_debug_message("QA destroyed aim check " + string(_r.aimOK));
}
