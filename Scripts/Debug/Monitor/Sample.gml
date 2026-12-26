// Player Step, after the original state update.
var _mon = global.rogue.mon;
if (_mon.owner != id) exit;
var _nectar = global.inventory.get_item_num(37);
if (_mon.recording && _nectar != _mon.nectar) show_debug_message(_mon.tag + "NECTAR|" + string(_nectar));
_mon.nectar = _nectar;
var _aim = noone;
if (dash_aim && instance_exists(dash_aim)) _aim = dash_aim.target;
if (sm.current_state == 74 && struct_exists(sm.state.dash_data,"target")) _aim = sm.state.dash_data.target;
if (_aim == 0 || !instance_exists(_aim)) _aim = noone;
var _attached = sm.current_state == 80 || sm.current_state == 112;
var _tgt = _attached ? clingobj : _aim;
_mon.targetText = _attached ? "ON  " : "AIM  ";
_mon.targetText += instance_exists(_tgt) ? object_get_name(_tgt.object_index) : "-";
var _focus = _mon.targetText + "|" + string(_tgt);
if (_attached && instance_exists(_aim) && _aim != _tgt) {
    _focus += "|aim=" + object_get_name(_aim.object_index) + ":" + string(_aim);
}
if (_mon.recording && _mon.focus != _focus) show_debug_message(_mon.tag + "TARGET|" + _focus);
_mon.focus = _focus;
_mon.flags = "Cling -    Pour -    Coats -";
var _window = "-";
if (instance_exists(_tgt) && variable_instance_exists(_tgt,"condition") && is_struct(_tgt.condition) && struct_exists(_tgt.condition,"poured_cnt")) {
    var _cond = _tgt.condition;
    _mon.flags = "Cling " + (_cond.is_clingable ? "Y" : "N") + "   Pour " + (_cond.is_pourable ? "Y" : "N") + "   Coats " + string(_cond.poured_cnt);
    if (sm.current_state == 80 && _cond.is_clingable && variable_instance_exists(_tgt,"sm")) {
        var _ready = image_index >= 1.2 && !_tgt.sm.is_current(26) && _tgt.object_index != o_boss_bonza && global.inventory.equip.main_wep != 2;
        _window = _ready ? "OPEN" : "WAIT";
    }
}
if (_mon.recording && _mon.lastWindow != _window) show_debug_message(_mon.tag + "WINDOW|" + _window);
_mon.lastWindow = _window;
_mon.windowText = "Pour window   " + _window;
