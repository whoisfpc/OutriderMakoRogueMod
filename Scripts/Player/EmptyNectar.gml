if (global.inventory.get_item_num(37) <= 0)
{
    // Consume only this failed shortcut, including the second buffered frame.
    if (o_player.sm.is_current(14)) o_input.interact = o_input.buffer_time;
    scr_show_messagebox(scr_text_get(2035));
}
else