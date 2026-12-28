if (room == rm_tuto04) {
    if (global.rogue.ticks == 12 || global.rogue.ticks == 90) o_input.jump = 0;
    if (global.rogue.ticks == 22 || global.rogue.ticks == 100) {
        var _dummy = instance_nearest(x, y, o_ene_tuto);
        _dummy.x = x;
        _dummy.y = y - 55;
        _dummy.fl = fl;
        dash_aim.target = _dummy;
        o_input.interact = 0;
    }
    // Manual pours from the same perch, before and after the lesson reset.
    if (global.rogue.ticks == 155 || global.rogue.ticks == 195) o_input.interact = 0;
}
