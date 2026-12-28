if (room == rm_tuto04 && text_id == 13140 && !instance_exists(o_speechbar)) {
    draw_sprite_stretched_ext(spr_dot_black, 0, 0, 269, 640, 28, 16777215, bg_alpha);
    rogueHint.draw();
}
