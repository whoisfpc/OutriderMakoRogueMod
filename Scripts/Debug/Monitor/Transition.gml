// Inside StateMachine.change_state, after assignment and before onEnter.
// Only the monitored player's machine may publish transitions.
if (variable_global_exists("rogue") && struct_exists(global.rogue, "mon")) {
    var _mon = global.rogue.mon;
    if (_mon.owner != noone && !is_struct(obj) && obj == _mon.owner && self == obj.sm) {
        var _elapsed = string(_mon.tick - _mon.since) + "f" + (_mon.partial ? "+" : "");
        var _from = prev_state_name();
        array_push(_mon.actions, _from + "  " + _elapsed);
        if (array_length(_mon.actions) > 5) array_delete(_mon.actions, 0, 1);
        if (_mon.recording) show_debug_message(_mon.tag + "STATE|" + _from + "|" + cur_state_name() + "|" + _elapsed);
        _mon.since = _mon.tick;
        _mon.partial = false;
    }
}
