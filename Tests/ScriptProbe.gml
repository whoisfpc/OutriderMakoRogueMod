function RogueQaState(_seed) constructor {
    value = _seed;
}

function rogue_qa_probe(_input) {
    var _state = new RogueQaState(_input);
    return _state.value + 1;
}
