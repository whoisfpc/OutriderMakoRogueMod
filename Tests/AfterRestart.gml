if (variable_global_exists("rogue_completed")) {
    if (++global.rogue.ticks == 120) {
        if (rogue_qa_probe(120) == 121) {
            var _probeFile = file_text_open_write("probe.txt");
            file_text_write_string(_probeFile, "restart|121");
            file_text_close(_probeFile);
        }
        game_end();
    }
    exit;
}
