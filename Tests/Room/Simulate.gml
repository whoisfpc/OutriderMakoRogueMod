// QA fixture injected before the original player update. Never shipped in interactive builds.
if (global.rogue.mon.qaButton == 0) o_input.jump = 0;
if (global.rogue.mon.qaButton == 3) o_input.interact = 0;
if (global.rogue.mon.qaButton == 2) o_input.attack_main = 0;
if (global.rogue.stage == 1 && room == rm_iwato01 && global.rogue.mon.qaButton == 3) {
    var _fixture = instance_nearest(x,y,o_ene_kulala);
    if (instance_exists(_fixture)) {
        _fixture.x = x;
        _fixture.y = y - 55;
        _fixture.fl = fl;
        dash_aim.target = _fixture;
        show_debug_message("QA target " + string(_fixture.condition.is_clingable) + " " + string(_fixture.condition.is_pourable));
    }
}
if (room == rm_rekishi03 && global.rogue.stage == 0 && global.rogue.ticks >= 18 && global.rogue.ticks <= 20) {
    dash_aim.target = noone;
}
