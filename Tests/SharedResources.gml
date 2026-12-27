// End Step runs in both the menu and the field. Track changes within a single run.
if (cur_bgm_asset >= 0 && cur_bgm_instance >= 0 && audio_is_playing(cur_bgm_instance)
    && (!struct_exists(global.rogue, "qaTrack") || global.rogue.qaTrack != cur_bgm_asset)
    && variable_global_exists("master_sys_text") && variable_global_exists("master_sentence")
    && audio_group_is_loaded(se_notice) && audio_group_is_loaded(se_footstep_water2)) {
    global.rogue.qaTrack = cur_bgm_asset;
    show_debug_message("QA resources | " + string(array_length(global.master_sys_text)) + " | "
        + string(array_length(global.master_sentence)) + " | " + audio_get_name(cur_bgm_asset));
}
