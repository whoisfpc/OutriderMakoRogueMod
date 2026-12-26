if (++t < 120) exit;
var _probe = function(_delay) {
    var _f = file_text_open_write("phase0.txt");
    file_text_write_string(_f, room_get_name(room) + "|" + string(_delay) + "|" + working_directory);
    file_text_close(_f);
};
_probe(global.rogue_boot_delay);
game_end();
