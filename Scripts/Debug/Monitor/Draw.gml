var _mon = global.rogue.mon;
if (!_mon.stats && !_mon.inputs && !_mon.recording && _mon.notice <= 0) exit;
var _alpha = draw_get_alpha(), _color = draw_get_color(), _oldH = draw_get_halign(), _oldV = draw_get_valign(), _oldFont = draw_get_font();
draw_set_font(-1);
draw_set_halign(0);
draw_set_valign(0);
var _right = display_get_gui_width() - 8;
var _bottom = display_get_gui_height() - 8;
var _left = _right - 212;
var _live = instance_exists(_mon.owner) && _mon.nectar >= 0;
if (_mon.stats) {
    draw_set_alpha(0.86);
    draw_set_color(2169362);
    draw_rectangle(_left,8,_right,_live ? 145 : 49,false);
    draw_set_alpha(1);
    draw_set_color(14546815);
    draw_text_transformed(_left+8,12,"F7 PLAYER  t=" + string(_mon.tick),0.84,0.9,0);
    draw_set_color(16777215);
    if (_live) {
        var _p = _mon.owner;
        var _st = _p.sm;
        var _time = string(_mon.tick - _mon.since) + "f" + (_mon.partial ? "+" : "");
        var _lines = [
            _st.cur_state_name() + " [" + string(_st.current_state) + "]   " + _time,
            "Prev  " + _st.prev_state_name() + "    Z " + string(round(_p.z)),
            "HP " + string(_p.hp.val) + "/" + string(_p.hp.valmax) + "   POW " + string(_p.pow.val) + "   Nectar " + string(_mon.nectar),
            _mon.targetText, _mon.flags, _mon.windowText
        ];
        for (var _row = 0; _row < array_length(_lines); _row++) {
            if (_row == 3) draw_set_color(16765348);
            var _scale = min(1, 194 / max(1, string_width(_lines[_row])));
            draw_text_transformed(_left+8,32+_row*18,_lines[_row],_scale,_scale,0);
        }
    } else draw_text(_left+8,30,"Waiting for player");
    _mon.statusDrawn = true;
}
if (_mon.inputs && _live) {
    draw_set_alpha(0.86);
    draw_set_color(2169362);
    draw_rectangle(_left,_bottom-116,_right,_bottom,false);
    draw_rectangle(193,_bottom-42,416,_bottom,false);
    draw_set_alpha(1);
    draw_set_color(14546815);
    draw_text_transformed(_left+8,_bottom-113,"F8 HISTORY  newest",0.85,0.9,0);
    draw_set_color(16777215);
    var _count = array_length(_mon.actions);
    for (var _j = 0; _j < _count; _j++) {
        var _entry = _mon.actions[_count-1-_j];
        var _ratio = min(1,194 / max(1,string_width(_entry)));
        draw_text_transformed(_left+8,_bottom-92+18*_j,_entry,_ratio,_ratio,0);
    }
    if (_count == 0) draw_text(_left+8,_bottom-92,"Waiting for change");
    // GameMaker stores colours as BGR. A green, B red, X blue, Y yellow.
    var _colors = [7661179,6711039,16756830,5495295];
    draw_text(201,_bottom-39,_mon.connected ? "PAD" : "OFF");
    draw_set_halign(1);
    for (var _k = 0; _k < 4; _k++) {
        var _cx = 253+44*_k;
        var _lit = _mon.down[_k] || _mon.flash[_k] > 0;
        draw_set_color(_colors[_k]);
        draw_rectangle(_cx-15,_bottom-39,_cx+15,_bottom-21,!_lit);
        if (_lit) draw_set_color(2169362);
        draw_text(_cx,_bottom-38,_mon.letters[_k]);
    }
    draw_set_halign(0);
    draw_set_color(16777215);
    var _seq = "";
    for (var _i2 = 0; _i2 < array_length(_mon.presses); _i2++) _seq += _mon.presses[_i2] + "  ";
    draw_text_transformed(202,_bottom-18,_seq,min(1,204/max(1,string_width(_seq))),1,0);
    _mon.padDrawn = true;
}
if (_mon.recording || _mon.notice > 0) {
    draw_set_alpha(0.95);
    draw_set_color(_mon.recording ? 4800692 : 4207396);
    draw_rectangle(_right-86,149,_right,170,false);
    draw_set_color(16777215);
    draw_text(_right-80,151,_mon.recording ? "F9  REC" : "F9  OFF");
}
draw_set_alpha(_alpha);
draw_set_color(_color);
draw_set_halign(_oldH);
draw_set_valign(_oldV);
draw_set_font(_oldFont);
