var _frame = floor(image_index);
draw_sprite(sprite_index, _frame, 8, display_get_gui_height() - 24);
if (image_number == 2 && global.rogue.qaFrames != 3) {
    var _surface = surface_create(16, 16);
    if (surface_exists(_surface)) {
        surface_set_target(_surface);
        draw_clear_alpha(c_black, 0);
        draw_sprite(sprite_index, _frame, 0, 0);
        surface_reset_target();
        var _pixel = surface_getpixel(_surface, 8, 8);
        surface_free(_surface);
        if (_frame == 0 && _pixel == c_red) global.rogue.qaFrames |= 1;
        if (_frame == 1 && _pixel == c_lime) global.rogue.qaFrames |= 2;
        if (global.rogue.qaFrames == 3) show_debug_message("QA sprite red + green");
    }
}
