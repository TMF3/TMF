#include "\x\tmf\addons\adminmenu\script_component.hpp"

private _oldUnit = player;
private _oldUnitdata = _oldUnit getVariable [QEGVAR(spectator,unitData), false];

if (_oldUnitdata isEqualType []) then {
    _oldUnitdata params ["_group", "_faction", "_role", "_side", "_pos", "_objectParent", ["_groupData", []], ["_orbatFaction", ""], ["_radios", []]];

    private _unitType = switch (_side) do {
        case blufor: {"B_Soldier_F"};
        case opfor: {"O_Soldier_F"};
        case independent: {"I_soldier_F"};
        default {"C_man_1"};
    };
    // The old group can be gone or on another machine, so use a local one until the player is in the unit
    private _localGroup = createGroup [[_side, civilian] select (_side isEqualTo sideUnknown), true];
    private _newUnit = _localGroup createUnit [_unitType, _pos, [], 0, "NONE"];
    _newUnit setVariable [QGVARMAIN(isRespawnUnit), true];

    if (_orbatFaction != "") then {
        _newUnit setVariable [QEGVAR(orbat,faction), _orbatFaction, true];
    };

    _newUnit setVariable [QEGVAR(acre2,respawnRadios), _radios]; // Same radio channels as before

    if (!isNull _objectParent && {alive _objectParent}) then {
        _newUnit moveInAny _objectParent;
    };

    if !(_faction isEqualTo "" || _role isEqualTo "") then {
        [_newUnit, _faction, _role] call EFUNC(assignGear,assignGear);
    };

    selectPlayer _newUnit;
    deleteVehicle _oldUnit;
    if (!isNull _group) then {
        [_newUnit] joinSilent _group;
    } else {
        // Give the new group the name and ORBAT marker of the old one
        _groupData params [["_groupName", ""], ["_groupMarker", []], ["_orbatParent", -1]];
        if (_groupName != "") then {
            _localGroup setGroupIdGlobal [_groupName];
        };
        _localGroup setVariable ["TMF_groupMarker", _groupMarker, true];
        _localGroup setVariable ["TMF_OrbatParent", _orbatParent, true];
    };

    // Re-enable other text/marker channels
    private _radioChannelIndexSpectator = missionNamespace getVariable [QEGVAR(spectator,radioChannel), -1];
    if (_radioChannelIndexSpectator != -1) then {
        _radioChannelIndexSpectator radioChannelRemove [player];
        {
            _x enableChannel true;
        } forEach [1,2,3,4,5];
    };


    [{ // Close spectator
        if (!dialog) exitWith {
            [_this select 1] call CBA_fnc_removePerFrameHandler;
        };
        closeDialog 0;
    }, 0, 0] call CBA_fnc_addPerFrameHandler;

    // ACRE setup
    // Put in PFH to avoid blocking
    if (isClass(configFile >> "CfgPatches" >> "acre_main")) then  {
        [false] call acre_api_fnc_setSpectator;
        [{
            if (isNull player) exitWith {};
            if (isNil "tmf_acre2_networksCreated") exitWith {}; //Ensure presets are created

            [] call EFUNC(acre2,clientInit);
            [_this select 1] call CBA_fnc_removePerFrameHandler;
        }, 0.1] call CBA_fnc_addPerFrameHandler;
    };

    // Run Briefing Scripts.
    [{
        // Run briefing script for our new unit.
        [player] call EFUNC(briefing,generateBriefing);
        [player] call EFUNC(orbat,createBriefingPage);
    }, [], 4] call CBA_fnc_waitAndExecute;

    // Reset Orbat.
    // Re-initalize our group markers
    [player, true] call EFUNC(orbat,setup);

    // Add all the respawned groups to the map markers as well.
    [] call EFUNC(respawn,respawnGroupMarkerUpdate);
} else {
    systemChat "[TMF Admin Menu] Quick Respawn failed: old unit data unavailable";
};
