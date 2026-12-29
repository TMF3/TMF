#include "\x\tmf\addons\adminmenu\script_component.hpp"

disableSerialization;
params ["_display"];


GVAR(spectatorList) = [];
GVAR(selectedRespawnGroup) = [];
GVAR(respawn_rank) = 0; // initialize

if (isNil QGVAR(lastFactionSelection)) then {GVAR(lastFactionSelection) = ["",""];}; // Category, faction
// GVAR(selectedRespawnGroup) format 
// Rank: Int (0-6), Object: Player, Role: Int (0 -> count respawnMenuRoles)

// Propogate the list of dead players.
if (!isMultiplayer) then {
    GVAR(spectatorList) append allUnits;  
} else {
    {
        if (isPlayer _x) then { //not all of them will be players.
            GVAR(spectatorList) pushBack _x;
        };
    } forEach ([0,0,0] nearEntities ["tmf_spectator_unit",500]);
    {
        if (!alive _x) then { //not all of them will be players.
            GVAR(spectatorList) pushBackUnique _x;  
        };
    } forEach allPlayers;
};


private _control = (_display displayCtrl IDC_TMF_ADMINMENU_RESP_FACTIONCATEGORY); /* respawnMenuFactionCategoryCombo */
lbClear _control;
private _missionConfig = (configProperties [missionConfigFile >> "CfgLoadouts","isClass _x"]);
private _index = -1;

// Handle all the factions

// Build up a pool of who is using what faction from assign gear.
private _players = [] call FUNC(respawn_getPlayers);
private _playerFactions = createHashMap;
{
    _x params ["", "_faction"];
    if (_faction != "") then {
        _playerFactions set [_faction, (_playerFactions getOrDefault [_faction, 0]) + 1];
    };
} forEach _players;

// Preselect the side and faction of the players. The last selection is only kept if it still has players
private _sidePlayerCounts = [east, west, independent, civilian] apply { // Same order as GVAR(selectedSide)
    private _side = _x;
    {(_x select 0) isEqualTo _side} count _players
};
if (isNil QGVAR(selectedSide)) then {GVAR(selectedSide) = 1;};
if ((_sidePlayerCounts select GVAR(selectedSide)) == 0 && {selectMax _sidePlayerCounts > 0}) then {
    GVAR(selectedSide) = _sidePlayerCounts find (selectMax _sidePlayerCounts);
};

GVAR(lastFactionSelection) params ["_selectedCategory", "_selectedFaction"];
private _selectedSide = GVAR(selectedSide) call EFUNC(common,numToSide);
private _sideFactions = (_players select {(_x select 0) isEqualTo _selectedSide}) apply {_x select 1};
_sideFactions = _sideFactions select {
    _x != "" && {isClass (missionConfigFile >> "CfgLoadouts" >> _x) || {isClass (configFile >> "CfgLoadouts" >> _x)}}
};
if (_sideFactions isNotEqualTo []) then {
    if !(_selectedFaction in _sideFactions) then {
        private _mostPlayers = 0;
        {
            private _faction = _x;
            private _count = {_x == _faction} count _sideFactions;
            if (_count > _mostPlayers) then {
                _mostPlayers = _count;
                _selectedFaction = _faction;
            };
        } forEach (_sideFactions arrayIntersect _sideFactions);
    };
    if (isClass (missionConfigFile >> "CfgLoadouts" >> _selectedFaction)) then {
        _selectedCategory = "mission";
    } else {
        _selectedCategory = getText (configFile >> "CfgLoadouts" >> _selectedFaction >> "category");
        if (_selectedCategory == "") then {_selectedCategory = "Other";};
    };
};

// Selects the entry with the data, or the first one if there is none
private _fnc_selectData = {
    params ["_control", "_data"];
    private _newIdx = 0;
    for "_i" from 0 to (lbSize _control - 1) do {
        if ((_control lbData _i) == _data) exitWith {_newIdx = _i;};
    };
    _control lbSetCurSel _newIdx;
};

if (_missionConfig isNotEqualTo []) then {
    private _players = 0;
    {
        private _factionName = (toLower(configName _x));
        _players = _players + (_playerFactions getOrDefault [_factionName, 0]);
    } forEach _missionConfig;

    private _text = "From Mission File";
    if (_players > 0) then {
        _text = format ["From Mission File (%1p)",_players];
    };
    private _index = _control lbAdd _text;
    _control lbSetData [_index, "mission"];
    if (_players > 0) then {
        _control lbSetColor [_index, TMF_ADMINMENU_RESP_COLOR_PLAYERS];
        _control lbSetSelectColor [_index, TMF_ADMINMENU_RESP_COLOR_PLAYERS];
    };
};

private _factionCategories = [];
private _factionCategoryPlayerCounts = [];
{
    private _category = getText (_x >> "category");
    if (_category isEqualTo "") then {_category = "Other";};
    private _configName = toLower (configName _x);
    private _players = 0;
    // Mission faction class overrides so show 0 if configFile class is of same name.
    if (!isClass (missionConfigFile >> "CfgLoadouts" >> _configName)) then {
        _players = _playerFactions getOrDefault [_configName, 0];
    };

    private _idx = _factionCategories find _category;
    if (_idx == -1) then {
        _idx = _factionCategories pushBack _category;
        _factionCategoryPlayerCounts set [_idx,_players];
    } else {
        _factionCategoryPlayerCounts set [_idx,(_factionCategoryPlayerCounts select _idx) + _players];
    };
} forEach (configProperties [configFile >> "CfgLoadouts", "isClass _x"]);

// Combine array for sorting.
{ _factionCategories set [_forEachIndex,[_x,_factionCategoryPlayerCounts select _forEachIndex]]} forEach _factionCategories;

// Sort Alphabetically.
_factionCategories sort true;

{
    _x params ["_factionName","_players"];
    private _displayText = _factionName;
    if (_players > 0) then {
        _displayText = format ["%1 (%2p)",_displayText,_players];
    };
    private _index = _control lbAdd _displayText;
    _control lbSetData [_index,_factionName];
    if (_players > 0) then {
        _control lbSetColor [_index, TMF_ADMINMENU_RESP_COLOR_PLAYERS];
        _control lbSetSelectColor [_index, TMF_ADMINMENU_RESP_COLOR_PLAYERS];
    };
} forEach _factionCategories;

GVAR(currentFactionCategory) = "";
if (lbSize _control > 0) then {
    [_control, _selectedCategory] call _fnc_selectData;
    GVAR(currentFactionCategory) = _control lbData (lbCurSel _control);
};
_control ctrlAddEventHandler ["LBSelChanged",{[ctrlParent (param [0])] call FUNC(respawn_factionCategoryChanged);}];

// Faction selector Control
_control = (_display displayCtrl IDC_TMF_ADMINMENU_RESP_FACTION); /* respawnMenuFactionCombo */
lbClear _control;
_control ctrlAddEventHandler ["LBSelChanged",{[ctrlParent (param [0])] call FUNC(respawn_factionChanged);}];

[_display] call FUNC(respawn_factionCategoryChanged);

if (lbSize _control > 0) then {
    [_control, _selectedFaction] call _fnc_selectData;
};
/* Fill Roles */

//_control = (_display displayCtrl 26896); /* Role control */

[_display] call FUNC(respawn_factionChanged);

/* Fill Side selection */

_control = (_display displayCtrl IDC_TMF_ADMINMENU_RESP_SIDE); /* Side control */
lbClear _control;

{
    _x params ["_name", "_sideNum"];
    private _count = _sidePlayerCounts select _sideNum;
    private _idx = _control lbAdd format ["%1 (%2p)", _name, _count];
    _control lbSetValue [_idx, _sideNum];
    // Only sides with players get their colour
    private _color = if (_count > 0) then {
        (_sideNum call EFUNC(common,numToSide)) call EFUNC(common,sideToColor)
    } else {
        TMF_ADMINMENU_RESP_COLOR_EMPTY
    };
    _control lbSetColor [_idx, _color];
    if (_sideNum == GVAR(selectedSide)) then {
        _control lbSetCurSel _idx;
    };
} forEach [["BLUFOR", 1], ["OPFOR", 0], ["GREENFOR", 2], ["Civilian", 3]];
_control ctrlAddEventHandler ["LBSelChanged",{GVAR(selectedSide) = (_this select 0) lbValue (_this select 1);}];

//Default Rank listbox
// _control = (_display displayCtrl 26897);

// {
//     _control lbAdd _x;
// } forEach ["Pvt.", "Cpl.", "Sgt.", "Lt.", "Cpt.", "Mjr.", "Col."];

// {
//     _control lbSetPicture [_forEachIndex, "\A3\Ui_f\data\GUI\Cfg\Ranks\" + _x];
// } forEach ["private_gs.paa", "corporal_gs.paa", "sergeant_gs.paa", "lieutenant_gs.paa", "captain_gs.paa", "major_gs.paa", "colonel_gs.paa"];

// _control lbSetCurSel 0;

(_display displayCtrl IDC_TMF_ADMINMENU_RESP_SPECTATORTEXT) ctrlSetText format["Players in Spectator: %1",count GVAR(spectatorList) ];

// Marker Type
_control = (_display displayCtrl IDC_TMF_ADMINMENU_RESP_MARKERTYPE);
lbClear _control;
{
    private _idx = _control lbAdd (_x select 1);
    private _markerImg = (_x select 0);
    if (_markerImg != "") then {
        _control lbSetPicture[_idx,_markerImg]; 
        _control lbSetColor[_idx,[1,1,1,1]];
    };
} forEach [
    ["\A3\ui_f\data\map\markers\nato\b_hq.paa","HQ","hq"],
    ["\A3\ui_f\data\map\markers\nato\b_inf.paa","Infantry","inf"],
    ["\A3\ui_f\data\map\markers\nato\b_support.paa","MG Team","mg_m"],
    ["\A3\ui_f\data\map\markers\nato\b_motor_inf.paa","Missle (AT/AA) Team","antitank"],
    ["\A3\ui_f\data\map\markers\nato\b_recon.paa","Sniper","recon"],
    ["\A3\ui_f\data\map\markers\nato\b_mortar.paa","Mortar Team","mortar"],
    ["\A3\ui_f\data\map\markers\nato\b_motor_inf.paa","APC/IFV","inf_mech"],
    ["\A3\ui_f\data\map\markers\nato\b_armor.paa","Armour","armor"],
    ["\A3\ui_f\data\map\markers\nato\b_air.paa","Heli","helo_cargo"],
    ["\A3\ui_f\data\map\markers\nato\b_plane.paa","Airplane/Jet","fixedwing"]   
];


_control ctrlAddEventHandler ["LBSelChanged",{GVAR(MarkerIdx) = (_this select 1);}];
if (!isNil QGVAR(MarkerIdx)) then {
    _control lbSetCurSel GVAR(MarkerIdx);
} else {
    _control lbSetCurSel 0;
};

// Marker Colours
_control = (_display displayCtrl IDC_TMF_ADMINMENU_RESP_MARKERCOLOUR);
lbClear _control;
{
    private _idx = _control lbAdd (_x select 1);
    _control lbSetColor [_idx,(_x select 0)];
} forEach [
    [[1,0,0,1],"Red","red"],
    [[0,0,1,1],"Blue","blue"],
    [[0,1,0,1],"Green","green"],
    [[1,1,0,1],"Yellow","yellow"]
];

_control ctrlAddEventHandler ["LBSelChanged",{GVAR(MarkerColour) = (_this select 1);}];
if (!isNil QGVAR(MarkerColour)) then {
    _control lbSetCurSel GVAR(MarkerColour);
} else {
    _control lbSetCurSel 0;
};

// Group ID
_control = (_display displayCtrl IDC_TMF_ADMINMENU_RESP_GROUPNAME);
if (isNil QGVAR(groupName)) then {
    GVAR(groupName) = "INSERT_GROUP_NAME";
} else {
    _control ctrlSetText GVAR(groupName);
};
_control ctrlAddEventHandler ["KeyUp",{GVAR(groupName) = ctrlText (_this select 0);}];

// Marker Name
_control = (_display displayCtrl IDC_TMF_ADMINMENU_RESP_GROUPMARKERNAME);
if (isNil QGVAR(markerName)) then {
    GVAR(markerName) = "INSERT_MARKER_NAME";
} else {
    _control ctrlSetText GVAR(markerName);
};
_control ctrlAddEventHandler ["KeyUp",{GVAR(markerName) = ctrlText (_this select 0);}];

if (!isNil QGVAR(respawnGroupMarkerCheckBoxVal)) then {
    (_display displayCtrl IDC_TMF_ADMINMENU_RESP_GROUPMARKERCHECKBOX) cbSetChecked GVAR(respawnGroupMarkerCheckBoxVal);
} else {
    GVAR(respawnGroupMarkerCheckBoxVal) = false;
};

[_display] call FUNC(respawn_refreshSpectatorList);

//Use PFH to keep the lists updated ;0
[{
    params["_input", "_pfhID"];
    _input params ["_oldSpectList"];
    private _display = findDisplay IDD_TMF_ADMINMENU;
    if (isNull (findDisplay IDD_TMF_ADMINMENU)) exitWith { [_pfhID] call CBA_fnc_removePerFrameHandler;} ;

    //Recompute who is alive and Dead.
    
    private _deadList = [];
    if (!isMultiplayer) then {
        _deadList append allUnits;
    } else {
        {
            if (isPlayer _x) then { //not all of them will be players.
                _deadList pushBack _x;  
            };
        } forEach ([0,0,0] nearEntities ["tmf_spectator_unit",500]);
        {
            if (!alive _x) then { //not all of them will be players.
                _deadList pushBackUnique _x;
            };
        } forEach allPlayers;
    };

    if (({_x in GVAR(spectatorList) } count _deadList) == count _deadList) exitWith {};
    
    GVAR(spectatorList) = _deadList;
    _input set [0,_deadList];
                
    (_display displayCtrl IDC_TMF_ADMINMENU_RESP_SPECTATORTEXT) ctrlSetText format["Players in Spectator: %1",count GVAR(spectatorList) ];
    
    //CHeck specatator List
    [_display] call FUNC(respawn_refreshSpectatorList);
    [_display] call FUNC(respawn_refreshGroupBox);
    
},  0.4,[]] call CBA_fnc_addPerFrameHandler;
