// In Cling.onStep with (obj), after the original early exits.
if (other.roguePending && _can_pour)
{
    other.roguePending = false;
    if (clingobj.condition.is_pourable && global.inventory.equip.main_wep != 2
        __STOCK_GUARD__)
    {
        __EMPTY_FEEDBACK__
        {
            sm.change_state(112__TUTORIAL_TARGET__);
            exit;
        }
    }
}
