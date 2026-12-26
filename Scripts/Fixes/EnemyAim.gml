// process_player_dead destroys the reticle before all enemies stop updating.
if (!instance_exists(o_player.dash_aim))
{
    return false;
}
