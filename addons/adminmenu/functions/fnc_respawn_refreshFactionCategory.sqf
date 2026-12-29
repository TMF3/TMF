#include "\x\tmf\addons\adminmenu\script_component.hpp"

disableSerialization;
params ["_display"];


private _control = (_display displayCtrl IDC_TMF_ADMINMENU_RESP_FACTION);
lbClear _control;

private _activeFactionCategory = GVAR(currentFactionCategory);

private _factions = [];

/* Fill Faction categories */
private _playerFactions = createHashMap;
{
    _x params ["", "_faction"];
    if (_faction != "") then {
        _playerFactions set [_faction, (_playerFactions getOrDefault [_faction, 0]) + 1];
    };
} forEach ([] call FUNC(respawn_getPlayers));

if (_activeFactionCategory == "mission") then {
    // use missionConfigFile
    {
        private _factionName = (toLower(configName _x));
        _factions pushBackUnique [getText(_x >> "displayName"),_factionName];
    } forEach (configProperties [missionConfigFile >> "CfgLoadouts","isClass _x"]);

} else {
    // Then configFile
    {
        private _category = toLower (getText (_x >> "category"));
        if (_category == "") then {_category = "Other";};
        if (_activeFactionCategory == _category) then {
            private _factionName = (toLower(configName _x));
            _factions pushBackUnique [getText(_x >> "displayName"),_factionName];
        };
    } forEach (configProperties [configFile >> "CfgLoadouts","isClass _x"]);
};

//Alphabetical sort.
_factions sort true;

private _newIdx = 0;
private _mostPlayers = 0;
{
    _x params ["_displayName","_configName"];
    private _players = 0;
    // Mission factioni class overrides so show 0 if configFile class is of same name.
    if (_activeFactionCategory != "mission" && {isClass (missionConfigFile >> "CfgLoadouts" >> _configName)}) then {
        _players = 0;
    } else {
        _players = _playerFactions getOrDefault [_configName, 0];
    };
    private _text = _displayName;
    if (_players > 0) then {
        _text = format ["%1 (%2p)",_displayName,_players];
    };
    private _index = _control lbAdd _text;
    _control lbSetData [_index, _configName];
    if (_players > 0) then {
        _control lbSetColor [_index, TMF_ADMINMENU_RESP_COLOR_PLAYERS];
        _control lbSetSelectColor [_index, TMF_ADMINMENU_RESP_COLOR_PLAYERS];
    };
    if (_players > _mostPlayers) then {
        _mostPlayers = _players;
        _newIdx = _index;
    };
} forEach _factions;
// missionConfigFile first, only add unique factions now

if (lbSize _control > 0) then {
    _control lbSetCurSel _newIdx; // Faction with the most players, or the first one
};
