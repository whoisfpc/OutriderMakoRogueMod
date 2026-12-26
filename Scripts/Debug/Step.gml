var _r = global.rogue;
if (keyboard_check_pressed(112)) _r.panel = !_r.panel;
if (_r.reload || keyboard_check_pressed(116)) {
    _r.reload = false;
    __RELOAD__
}
if (instance_exists(o_room_transition) || !instance_exists(o_player) || !instance_exists(o_hud)) exit;
if (!global.game.is_playing() || global.pause) exit;
if (_r.god) o_player.condition.is_damageable = false;
_r.ticks++;
var _auto = _r.test && _r.stage == 0;
if (keyboard_check_pressed(113) || (_auto && _r.ticks == 2)) {
    _r.god = !_r.god;
    with (o_player) condition.set_muteki(condition.is_muteki);
}
if (keyboard_check_pressed(114) || (_auto && _r.ticks == 25)) {
    with (o_player) {
        hp.all_recover();
        repeat (max(0, pow.valmax - pow.val)) pow.add();
    }
    _r.msg = "HP + POW restored";
}
if (_r.target != -1 && (keyboard_check_pressed(117) || (_auto && _r.ticks == 60))) {
    if (!instance_exists(oDev_start_loc) || scr_is_hoko_room(room) || instance_exists(o_hoko)) {
        _r.msg = "Reset unavailable here";
    } else {
        if (_auto && (!_r.god || o_player.condition.is_damageable || o_player.hp.val != o_player.hp.valmax || o_player.pow.val != o_player.pow.valmax)) {
            _r.msg = "Recovery check failed";
        } else {
            _r.stage++;
            _r.ticks = 0;
            global.carry_over.backup(new CarryOverSet_Dev(json_parse(@'{"x":-1,"y":-1}')));
            scr_room_change(room, 0, 3, 8, 3, 0, false);
            _r.msg = "Room reloaded";
        }
    }
}
