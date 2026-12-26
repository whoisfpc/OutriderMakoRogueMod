// Cling.onEnter. Only a direct arrival from this specific Dash can arm the shortcut.
roguePending = false;
if (arg0 == 74)
{
    var _arrival = obj.sm.get(74).dash_data;
    if (struct_exists(_arrival, "roguePour") && _arrival.roguePour)
    {
        _arrival.roguePour = false;
        roguePending = _arrival.target == arg1;
    }
}
