// Exercise monitor switches independently of the user's device.
if (room == global.rogue.target && global.rogue.stage == 0 && global.rogue.ticks == 3) {
    _mon.defaultsOK = !_mon.stats && !_mon.inputs && !_mon.recording;
    _statsKey = true;
    _padKey = true;
    _logKey = true;
}
if (global.rogue.stage == 1) {
    switch (global.rogue.ticks - (room == rm_iwato01 ? 65 : 0)) {
        case 10: _statsKey = true; break;
        case 15:
            _mon.independent = !_mon.stats && _mon.inputs && _mon.recording;
            _padKey = true;
            break;
        case 20:
            _mon.independent = _mon.independent && !_mon.stats && !_mon.inputs && _mon.recording;
            _logKey = true;
            break;
        case 25: _statsKey = true; break;
        case 30:
            _mon.independent = _mon.independent && _mon.stats && !_mon.inputs && !_mon.recording;
            _statsKey = true;
            break;
    }
}

// Simulated edges only for smoke builds. Let the real state logic decide each action.
_mon.qaButton = -1;
if (global.rogue.stage == 0 && room == global.rogue.target) {
    if (global.rogue.ticks == 8) _mon.qaButton = 0;
    if (room == rm_iwato01) {
        if (global.rogue.ticks == 18) _mon.qaButton = 0;
        if (global.rogue.ticks == 44) _mon.qaButton = 3;
    }
}

if (global.rogue.stage == 1 && room == rm_iwato01) {
    if (global.rogue.ticks == 8) _mon.qaButton = 0;
    if (global.rogue.ticks == 18) _mon.qaButton = 3;
    if (global.rogue.ticks == 56) _mon.qaButton = 2;
}
if (room == rm_rekishi03 && global.rogue.stage == 0 && global.rogue.ticks == 18) _mon.qaButton = 3;
