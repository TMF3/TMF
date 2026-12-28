#include "\x\tmf\addons\spectator\script_component.hpp"
/*
 * Author: Head, Snippers
 * Creates a group node for units tree node
 *
 * Arguments:
 * 0: _grp <Group>
 *
 * Return Value:
 * Index <NUMBER>
 *
 * Example:
 * [group player] call tmf_spectator_fnc_createGroupNode
 *
 * Public: Not really
 */
params ["_grp"];

disableSerialization;

private _unitListControl = (uiNamespace getVariable [QGVAR(unitlist),controlNull]);

private _index = _unitListControl tvAdd [[],groupId _grp];
_unitListControl tvSetData [[_index], _grp call BIS_fnc_netId];
[_grp, _index] call FUNC(updateGroupNode);

{
    if (alive _x) then {
        [_x, _index] call FUNC(createUnitNode);
    };
} forEach (units _grp);

if((units _grp) findIf {isPlayer _x} != -1) then {
    _unitListControl tvExpand [_index];
};

_index
