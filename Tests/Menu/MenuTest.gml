if (instance_exists(o_load_menu)) {
    if (rogue_qa_probe(41) != 42) {
        game_end();
        exit;
    }
    var _menuFile = file_text_open_write("phase1.txt");
    file_text_write_string(_menuFile, "rm_title|menu|" + working_directory);
    file_text_close(_menuFile);
    global.rogue_completed = true;
    game_restart();
    exit;
}
// Let the title settle before entering the save menu and exiting.
if (show_menus && image_alpha >= 1 && o_input.is_target(id)) {
    if (++_r.ticks >= 120) o_input.enter = true;
}
