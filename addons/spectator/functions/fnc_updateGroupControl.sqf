#include "\x\tmf\addons\spectator\script_component.hpp"
/*
 * Author: Head, Snippers
 * Updates the picture and name of the 3D tag of a group
 *
 * Arguments:
 * 0: _grp <Group>
 * 1: _control <Control>
 *
 * Return Value:
 * nil
 *
 * Example:
 * [_grp, _control] call tmf_spectator_fnc_updateGroupControl
 *
 * Public: No
 */
params ["_grp", "_control"];
disableSerialization;

private _twGrpMkr = [_grp] call EFUNC(orbat,getGroupMarkerData);
if (count _twGrpMkr == 3) then {
    _twGrpMkr params ["_grpTexture","_gname"];
    [_control,_grpTexture,[1,1,1,1]] call FUNC(controlSetPicture);
    [_control,_gname] call FUNC(controlSetText);
}
else {
    private _color = (side _grp) call CFUNC(sideToColor);
    [_control,"\A3\ui_f\data\map\markers\nato\b_unknown.paa", _color] call FUNC(controlSetPicture);
    [_control,groupId _grp] call FUNC(controlSetText);
};
