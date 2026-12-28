// In Jump.jumping, after the original jump and primary attack branches.
else if (o_input.interact <= 1 && global.inventory.equip.main_wep != 2)
{
    var _enemy = obj.dash_aim.target;
    if (_enemy != obj.avoid_normal_dash_obj && object_is_ancestor(_enemy.object_index, p_enemy)
        && !_enemy.condition.is_boss && _enemy.condition.is_pourable
        __STOCK_GUARD__)
    {
        __EMPTY_FEEDBACK__
        {
            var _quick = new DashData(obj, _enemy, noone, 0, false, 0);
            _quick.roguePour = true;
            obj.sm.change_state(74, _quick);
            exit;
        }
    }
}
