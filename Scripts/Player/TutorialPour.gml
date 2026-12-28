// Inside with (o_tuto), after the original pour and inventory deduction.
if (is_undefined(other.rogueQuickTarget)) {
    pour_syrup(other.obj.clingobj);
} else if (room == rm_tuto04 && other.rogueQuickTarget == other.obj.clingobj
    && other.obj.clingobj.object_index == o_ene_tuto) {
    tutorial.rogueQuickDone = 1;
    guifx_make_tuto_done(25, 210);
    scr_show_messagebox(rogueQuickSuccess);
}
