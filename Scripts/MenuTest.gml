if (instance_exists(o_load_menu)) {
    var _menuFile = file_text_open_write("phase1.txt");
    file_text_write_string(_menuFile, "rm_title|menu|" + working_directory);
    file_text_close(_menuFile);
    game_end();
    exit;
}
if (show_menus && image_alpha >= 1 && o_input.is_target(id)) o_input.enter = true;
