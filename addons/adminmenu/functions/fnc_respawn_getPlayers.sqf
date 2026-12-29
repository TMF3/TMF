#include "\x\tmf\addons\adminmenu\script_component.hpp"
/*
 * Name: TMF_adminmenu_fnc_respawn_getPlayers
 *
 * Arguments:
 * None
 *
 * Return:
 * Array of [side, faction] for each player, the faction is lower case and "" if there is none
 *
 * Description:
 * Players in spectator are listed with the side and faction they had before they died.
 */

allPlayers apply {
    private _unitData = _x getVariable [QEGVAR(spectator,unitData), []];
    if (_unitData isNotEqualTo []) then {
        [_unitData select 3, toLower (_unitData select 1)]
    } else {
        [side group _x, toLower (_x getVariable [QEGVAR(assignGear,faction), ""])]
    };
}
