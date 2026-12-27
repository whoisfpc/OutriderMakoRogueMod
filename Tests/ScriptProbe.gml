function RogueQaState() constructor {
    value = 0;
    onEnter = function(_seed) {
        value = _seed;
    };
    onStep = function() {
        value++;
    };
}

function rogue_qa_probe(_input) {
    var _state = new RogueQaState();
    _state.onEnter(_input);
    _state.onStep();
    return _state.value;
}
