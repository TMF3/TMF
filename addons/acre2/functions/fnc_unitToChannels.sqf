#include "\x\tmf\addons\acre2\script_component.hpp"
/*
 * Name: TMF_acre2_fnc_unitToChannels
 *
 * Arguments:
 * 0: The unit <OBJECT>
 * 1: Index of the network of the unit <NUMBER>
 *
 * Return:
 * Indexes of the channels in the network the unit should have a radio for <ARRAY>
 *
 * Description:
 * Checks the conditions of the channels and the channel lists of the unit and its group.
 */
params ["_unit", "_network"];

if (_network < 0 || {_network >= count GVAR(networksWithRadioChannels)}) exitWith {[]};

private _group = group _unit;
private _fnc_getList = {
    params ["_entity", "_name"];
    private _list = _entity getVariable [_name, []];
    if (_list isEqualType "") then { _list = call compile _list; };
    _list
};

private _indexes = ([_unit, "TMF_Channellist"] call _fnc_getList) + ([_group, "TMF_Channellist"] call _fnc_getList);
if (leader _group == _unit) then {
    _indexes append ([_group, "TMF_ChannellistLeader"] call _fnc_getList);
};

private _return = [];
{
    _x params ["", "", "", ["_conditions", []]];
    if (_forEachIndex in _indexes || {[_unit, _conditions] call EFUNC(common,evaluateCondArray)}) then {
        _return pushBack _forEachIndex;
    };
} forEach ((GVAR(networksWithRadioChannels) select _network) select 1);

_return
