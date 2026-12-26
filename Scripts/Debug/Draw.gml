var _r = global.rogue;
if (_r.panel) {
    _r.drawn = true;
    var _a = draw_get_alpha(), _c = draw_get_color(), _h = draw_get_halign(), _v = draw_get_valign(), _font = draw_get_font();
    draw_set_font(-1);
    draw_set_halign(0);
    draw_set_valign(0);
    draw_set_alpha(0.8);
    draw_set_color($281B17);
    draw_rectangle(8, 8, 348, 96, false);
    draw_set_alpha(1);
    draw_set_color($B5F7A4);
    draw_text(15, 12, "ROGUE DEV   " + room_get_name(room) + "   F1 hide");
    draw_set_color($FFFFFF);
    draw_text(15, 32, "F2 God " + (_r.god ? "ON" : "OFF") + "    F3 HP + POW    F5 Reload");
    draw_text(15, 52, "Dash x" + string(_r.dash) + (_r.target != -1 ? "    F6 Reset room" : "    Story sandbox"));
    draw_text_transformed(15, 72, _r.msg, min(1,325/max(1,string_width(_r.msg))),1,0);
    draw_set_color(_c);
    draw_set_alpha(_a);
    draw_set_halign(_h);
    draw_set_valign(_v);
    draw_set_font(_font);
}
