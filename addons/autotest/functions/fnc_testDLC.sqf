#include "\x\tmf\addons\autotest\script_component.hpp"
#pragma hemtt ignore_variables ["_test"] // Defined by the calling code
/* ----------------------------------------------------------------------------
Internal Function: TMF_autotest_fnc_testDLC

Description:
    Checks units/vehicles DLC usage

Returns:
    Warning array [Array of Warnings]

Author:
    Freddo
---------------------------------------------------------------------------- */

LOG("Running DLC tests");
private _warnings = [];
private _ignoredDLC = getArray (_test >> "ignoredDLC");
private _dlcHash = uiNamespace getVariable QGVAR(dlcHash);
private _allUnits = (playableUnits + [player]);
private _unitsDLCInfo = _allUnits apply {
    _x setUnitLoadout getUnitLoadout _x; // Needed to properly register DLC usage
    [_x,getPersonUsedDLCs _x]
};
private _missionSummary = "Multiplayer" get3DENMissionAttribute "IntelOverviewText";

// World DLC flags all objects, so add it as a separate warning.
private _worldDLC = getNumber (configFile >> "CfgWorlds" >> worldName >> "appID");
if (_worldDLC != 0 && !(_worldDLC in _ignoredDLC)) then {
    _ignoredDLC pushBack _worldDLC;
    /*_warnings pushBack [
        1,
        format ["Mission uses DLC terrain: %1", [_dlcHash, _worldDLC] call CBA_fnc_hashGet]
    ];*/
};

// Check units for DLC
private _problemUnits = [];
{
    _x params ["_unit","_dlcArr"];
    TRACE_2("Checking unit for DLC",_unit,_dlcArr);

    // Get DLC short names from preStart hash
    _dlcArr = _dlcArr - _ignoredDLC;
    _dlcArr = _dlcArr apply { [_dlcHash, _x] call CBA_fnc_hashGet };

    private _roleDescription = (_unit get3DENAttribute "description") select 0;
    _dlcArr = _dlcArr select {
        !(toLower _x in toLower _roleDescription) && // DLC usage mentioned in role description
        !(toLower _x in toLower _missionSummary)     // DLC usage mentioned in mission summary
    };

    if (_dlcArr isNotEqualTo []) then {
        TRACE_2("Unit has unlisted DLC",_unit,_dlcArr);
        _problemUnits pushBack [_unit,_dlcArr];
    };
} forEach (_unitsDLCInfo select {(_x # 1 isNotEqualTo [])});

if (_problemUnits isNotEqualTo []) then {

    // Avoid cluttering autotest too much
    if (count _problemUnits > 5) then {
        _problemUnits = _problemUnits select [0,5];
        _warnings pushBack [0,"More than 5 playable slots use DLC gear (first 5 shown). Name the DLC in each role description or in the mission overview:"];
    } else {
        _warnings pushBack [1,"These playable slots use DLC gear. Name the DLC in their role description or in the mission overview:"];
    };

    {
        _x params ["_unit","_dlc"];

        private _roleStr = "";
        if (_unit getVariable [QEGVAR(assigngear,done),false]) then {
            _roleStr = format [" (%1)", _unit getVariable QEGVAR(assigngear,role)];
        };

        _warnings pushBack [
            1,
            format ["    %1%2 needs %3", _unit, _roleStr, _dlc]
        ];
    } forEach _problemUnits;
};

// Check placed vehicles for DLC
// Filter only enterable and unlocked vehicles
private _vehicles = vehicles select {
    [typeOf _x, true] call BIS_fnc_crewCount > 0 &&
    ((_x get3DENAttribute "enableSimulation") # 0) &&
    ((_x get3DENAttribute "lock") # 0) <= 1 &&
    !((_x get3DENAttribute "objectIsSimple") # 0)
};
private _vehicleDLCInfo = _vehicles apply {[_x,getObjectDLC _x]};
private _roleDescriptions = _allUnits apply {(_x get3DENAttribute "description") select 0};
private _searchTexts = [_missionSummary] + _roleDescriptions;
private _problemVehs = [];
{
    _x params ["_veh", "_dlc"];
    TRACE_2("Checking vehicle for DLC",_veh,_dlc);

    // Get DLC short names from preStart hash
    if !(_dlc in _ignoredDLC) then {
        _dlc = [_dlcHash, _dlc] call CBA_fnc_hashGet;

        private _index = _searchTexts findIf {toLower _dlc in toLower _x};

        if (_index == -1) then {
            TRACE_2("Vehicle found using unlisted DLC",_veh,_dlc);
            _problemVehs pushBack [_veh, _dlc];
        };
    };
} forEach (_vehicleDLCInfo select {!isNil {(_x # 1)}});

if (_problemVehs isNotEqualTo []) then {

    // Avoid cluttering autotest too much
    if (count _problemVehs > 5) then  {
        _problemVehs = _problemVehs select [0,5];
        _warnings pushBack [0,"More than 5 usable vehicles are DLC content (first 5 shown). Name the DLC in a role description or the mission overview, or lock the vehicles:"];
    } else {
        _warnings pushBack [1,"These usable vehicles are DLC content. Name the DLC in a role description or the mission overview, or lock them:"];
    };

    {
        _x params ["_veh","_dlc"];
        _warnings pushBack [
            1,
            format ["    %1 (%2) needs %3", _veh, (configOf _veh) call BIS_fnc_displayName, _dlc]
        ];
    } forEach _problemVehs;
};

_warnings pushBack [
    if (_warnings isEqualTo []) then [{-1},{1}],
    "DLC Checks finished"
];


LOG_1("Finished DLC Tests: %1",_warnings);

_warnings
