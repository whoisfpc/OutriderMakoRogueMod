    try {
        var _f = file_text_open_read(_r.test && _r.ticks > 0 ? "qa.json" : "rogue.json");
        if (_f < 0) throw "missing";
        var _text = "";
        while (!file_text_eof(_f)) {
            _text += file_text_read_string(_f);
            file_text_readln(_f);
        }
        file_text_close(_f);
        var _cfg = json_parse(_text);
        var _v = _cfg.dash_multiplier;
        if (!is_real(_v) || is_bool(_v) || !(_v >= 0.5 && _v <= 2)) throw "range";
        global.rogue.dash = _v;
        global.rogue.msg = "Config loaded";
    } catch (_err) {
        global.rogue.msg = "Invalid rogue.json - previous value kept";
    }
