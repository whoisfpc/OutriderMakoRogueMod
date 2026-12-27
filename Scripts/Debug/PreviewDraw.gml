var _frame = floor(image_index);
draw_sprite_ext(sprite_index, _frame, 12, display_get_gui_height() - 76, 4, 4, 0, c_white, 1);
if (global.rogue.previewFrames != 3) {
    global.rogue.previewFrames |= 1 << _frame;
    if (global.rogue.previewFrames == 3) show_debug_message("Asset preview: drew both frames at 4x");
}
