if (!struct_exists(global.rogue, "qaTitle")) {
    global.rogue.qaTitle = true;
    show_debug_message("QA title marker | " + working_directory + " | " + game_save_id);
}
draw_text_transformed(10, 345, "ROGUE QA 2.6A", 0.5, 0.5, 0);
