#include "\x\tmf\addons\spectator\script_component.hpp"
/*
 * Author: Head, Snippers
 * Updates the name and icon of a group in the unit list
 *
 * Arguments:
 * 0: _grp <Group>
 * 1: _index <NUMBER>
 *
 * Return Value:
 * nil
 *
 * Example:
 * [_grp, 0] call tmf_spectator_fnc_updateGroupNode
 *
 * Public: No
 */
params ["_grp", "_index"];
disableSerialization;

private _icon = "\A3\ui_f\data\map\markers\nato\b_unknown.paa";
private _color = (side _grp) call CFUNC(sideToColor);

private _twGrpMkr = [_grp] call EFUNC(orbat,getGroupMarkerData);
if (count _twGrpMkr >= 3) then {
    _icon = _twGrpMkr select 0;
    _color = [1,1,1,1];
};

private _unitListControl = (uiNamespace getVariable [QGVAR(unitlist),controlNull]);
_unitListControl tvSetText [[_index], groupId _grp];
_unitListControl tvSetPicture [[_index], _icon];
_unitListControl tvSetPictureColor [[_index], _color];
