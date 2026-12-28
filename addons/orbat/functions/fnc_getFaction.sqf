#include "\x\tmf\addons\orbat\script_component.hpp"
/*
 * Name: TMF_orbat_fnc_getFaction
 * Author: Head
 *
 * Arguments:
 * 0: Unit, or group to use the leader of [Object or Group]
 *
 * Return:
 * Faction that decides the ORBAT of the unit [String]
 *
 * Description:
 * Respawned units are always the default soldier of their side, so the faction they had before is saved on the unit.
 */
params ["_entity"];

private _unit = if (_entity isEqualType grpNull) then {leader _entity} else {_entity};

_unit getVariable [QGVAR(faction), faction _unit]
