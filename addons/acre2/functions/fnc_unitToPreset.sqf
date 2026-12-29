#include "\x\tmf\addons\acre2\script_component.hpp"
/*
 * Name: TMF_acre2_fnc_unitToPreset
 * Author: Snippers
 *
 * Arguments:
 * 0: The Unit <OBJECT>
 *
 * Return:
 * Preset Index (-1 if not found) <NUMBER>
 *
 * Description:
 * Returns the radio network (preset) number of the unit. The most specific setting wins:
 * the unit's own network, then its group's, then a network that lists its faction, then one that lists its side.
 * The radio window in Eden uses the same order.
 */
params [["_unit", objNull]];

private _unitGroup = group _unit;

private _networks = getMissionConfigValue ["TMF_AcreSettings", []];
if (_networks isEqualType "") then { _networks = call compile _networks; };
private _count = count _networks;

private _fnc_getNetwork = {
    params ["_entity"];
    private _value = if (is3DEN) then {
        (_entity get3DENAttribute "TMF_Network") param [0, -1]
    } else {
        _entity getVariable ["TMF_Network", -1]
    };
    if (_value isEqualType "") then { _value = parseNumber _value; };
    [-1, _value] select (_value >= 0 && {_value < _count})
};

private _network = [_unit] call _fnc_getNetwork;
if (_network == -1) then {
    _network = [_unitGroup] call _fnc_getNetwork;
};
if (_network == -1) then {
    private _faction = faction leader _unitGroup;
    _network = _networks findIf {((_x select 0) findIf {_x isEqualType "" && {_x == _faction}}) != -1};
};
if (_network == -1) then {
    _network = _networks findIf {[_unit, (_x select 0) select {!(_x isEqualType "")}] call EFUNC(common,evaluateCondArray)};
};

_network
