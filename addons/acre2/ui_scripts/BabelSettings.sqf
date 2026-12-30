#include "\x\tmf\addons\acre2\script_component.hpp"
/*
 * Babel languages window in the TMF ACRE2 Settings, see attr_babelSettings.hpp. Works like the radio window (RadioChannels.sqf).
 *
 * Data, saved as the mission attribute TMF_AcreBabelSettings: [[name, conditions], ...], with sides and factions as
 * conditions (sides are numbers in the saved string). Groups and units have TMF_BabelLanguages, a list of language
 * indices. A player speaks every language that lists their side or faction, or is in their group's or their own list.
 *
 * Changes to groups and units are kept in BabelSettings_drafts and only written to the mission by attributeSave,
 * so Cancel has nothing to undo.
 */
#pragma hemtt ignore_variables ["_params"] // Defined by the calling code
params ["_mode", ["_params", []]];

#define IDC_LANG_ADD 1520
#define IDC_LANG_EDIT 1521
#define IDC_LANG_DELETE 1522
#define IDC_LANG_LIST 101
#define IDC_LANG_UP 1530
#define IDC_LANG_DOWN 1531
#define IDC_TREE_GIVE 1540
#define IDC_TREE_REMOVE 1542
#define IDC_TREE_SEARCH 1552
#define IDC_TREE_SEARCH_CLEAR 1553
#define IDC_TREE 189437

// Name window, see displayRadioEditor.hpp
#define IDC_EDITOR_SHORT 100
#define IDC_EDITOR_TITLE 104
#define IDC_EDITOR_OK 105

#define STATUS_OFF -1
#define STATUS_NONE 0
#define STATUS_SOME 1
#define STATUS_ALL 2
#define STATUS_ICONS ["x\tmf\addons\acre2\ui\bable_off.paa", "x\tmf\addons\acre2\ui\bable_partial.paa", "x\tmf\addons\acre2\ui\bable_on.paa"]
#define STATUS_COLORS [[1,1,1,0.25], [1,0.7,0.2,1], [0.4,0.9,0.4,1]]

#define COMMON_FNC(NAME) (missionNamespace getVariable QUOTE(DOUBLES(tmf_common_fnc,NAME)))

private _return = false;

with uiNamespace do {

    // ====================================================================================
    // Drafts

    BabelSettings_fnc_getLangs = {
        params ["_entity"];
        private _draft = BabelSettings_drafts get get3DENEntityID _entity;
        private _value = if (isNil "_draft") then {(_entity get3DENAttribute "TMF_BabelLanguages") param [0]} else {_draft select 1};
        if (isNil "_value") exitWith {[]};
        if (_value isEqualType "") then {
            _value = if (_value == "") then {[]} else {parseSimpleArray _value};
        };
        +_value
    };

    BabelSettings_fnc_setLangs = {
        params ["_entity", "_value"];
        BabelSettings_drafts set [get3DENEntityID _entity, [_entity, str _value]];
    };

    // Changes language numbers everywhere: new number = _mapping select old number, -1 to drop it
    BabelSettings_fnc_remap = {
        params ["_mapping"];
        private _entities = +cacheAllPlayerGroups;
        { _entities append (units _x); } forEach cacheAllPlayerGroups;
        {
            private _list = [_x] call BabelSettings_fnc_getLangs;
            if (_list isNotEqualTo []) then {
                private _new = (_list apply {_mapping param [_x, -1]}) - [-1];
                if (_new isNotEqualTo _list) then { [_x, _new] call BabelSettings_fnc_setLangs; };
            };
        } forEach _entities;
    };

    BabelSettings_fnc_unitName = {
        params ["_unit"];
        private _name = (((_unit get3DENAttribute "description") param [0, ""]) splitString "@") param [0, ""];
        if (_name == "") then { _name = getText (configOf _unit >> "displayName"); };
        _name
    };

    // ====================================================================================
    // Language list

    BabelSettings_fnc_refreshList = {
        BabelSettings_filling = true;
        private _ctrlList = BabelSettings_ctrlGroup controlsGroupCtrl IDC_LANG_LIST;
        lnbClear _ctrlList;
        if (BabelArray isEqualTo []) then {
            BabelCurrentLang = -1;
            _ctrlList lnbAddRow ["No languages yet. Add one.", ""];
        } else {
            {
                _x params ["_name", "_conds"];
                private _speakers = _conds apply {
                    if (_x isEqualType "") then { getText (configFile >> "CfgFactionClasses" >> _x >> "displayName") } else { _x call COMMON_FNC(sideToString) };
                };
                _ctrlList lnbAddRow [_name, _speakers joinString ", "];
            } forEach BabelArray;
            BabelCurrentLang = (BabelCurrentLang max 0) min (count BabelArray - 1);
            _ctrlList lnbSetCurSelRow BabelCurrentLang;
        };
        BabelSettings_filling = false;

        private _hasLang = BabelCurrentLang >= 0;
        {
            _x params ["_idc", "_enable"];
            (BabelSettings_ctrlGroup controlsGroupCtrl _idc) ctrlEnable _enable;
        } forEach [
            [IDC_LANG_EDIT, _hasLang],
            [IDC_LANG_DELETE, _hasLang],
            [IDC_LANG_UP, _hasLang && {BabelCurrentLang > 0}],
            [IDC_LANG_DOWN, _hasLang && {BabelCurrentLang < count BabelArray - 1}],
            [IDC_TREE_GIVE, _hasLang],
            [IDC_TREE_REMOVE, _hasLang]
        ];
    };

    BabelSettings_fnc_openName = {
        params ["_lang"];
        BabelSettings_editLang = _lang;
        private _display = (ctrlParent BabelSettings_ctrlGroup) createDisplay QGVAR(babelName);
        (_display displayCtrl IDC_EDITOR_TITLE) ctrlSetText (["Rename language", "Add language"] select (_lang == -1));
        private _name = if (_lang == -1) then {""} else {(BabelArray select _lang) select 0};
        (_display displayCtrl IDC_EDITOR_SHORT) ctrlSetText _name;
        (_display displayCtrl IDC_EDITOR_OK) ctrlEnable (trim _name != "");
    };

    // ====================================================================================
    // Tree, built as in RadioChannels.sqf: every unit keeps a node while the search hides it.
    // BabelSettings_nodes: [entity, path, units below it, child node indices, name, picture, picture colour, parent]

    BabelSettings_fnc_descendants = {
        params ["_node"];
        private _result = [];
        {
            _result pushBack _x;
            _result append ([_x] call BabelSettings_fnc_descendants);
        } forEach ((BabelSettings_nodes select _node) select 3);
        _result
    };

    BabelSettings_fnc_buildTree = {
        params [["_filter", ""]];
        private _ctrlTree = BabelSettings_ctrlGroup controlsGroupCtrl IDC_TREE;
        BabelSettings_nodes = [];
        private _fnc_add = {
            params ["_parent", "_entity", "_text", "_picture", "_units", ["_color", []]];
            private _index = BabelSettings_nodes pushBack [_entity, [], _units, [], _text, _picture, _color, _parent];
            if (_parent != -1) then { ((BabelSettings_nodes select _parent) select 3) pushBack _index; };
            _index
        };

        private _sides = [];
        { _sides pushBackUnique (side _x); } forEach cacheAllPlayerGroups;
        {
            private _side = _x;
            private _sideGroups = cacheAllPlayerGroups select {side _x == _side};
            private _sideUnits = [];
            { _sideUnits append (units _x); } forEach _sideGroups;
            private _color = _side call COMMON_FNC(sideToColor);
            private _sideNode = [-1, _side, _side call COMMON_FNC(sideToString), _side call COMMON_FNC(sideToTexture), _sideUnits] call _fnc_add;

            private _factions = [];
            { _factions pushBackUnique (toLower faction leader _x); } forEach _sideGroups;
            {
                private _faction = _x;
                private _factionGroups = _sideGroups select {toLower faction leader _x == _faction};
                private _factionUnits = [];
                { _factionUnits append (units _x); } forEach _factionGroups;
                private _factionNode = [_sideNode, _faction, getText (configFile >> "CfgFactionClasses" >> _faction >> "displayName"), getText (configFile >> "CfgFactionClasses" >> _faction >> "icon"), _factionUnits] call _fnc_add;

                private _groupIcon = switch (_side) do {
                    case west: {"\a3\Ui_f\data\Map\Markers\NATO\b_unknown.paa"};
                    case east: {"\a3\Ui_f\data\Map\Markers\NATO\o_unknown.paa"};
                    default {"\a3\Ui_f\data\Map\Markers\NATO\n_unknown.paa"};
                };
                {
                    private _group = _x;
                    private _groupNode = [_factionNode, _group, groupId _group, _groupIcon, units _group, _color] call _fnc_add;
                    {
                        private _icon = getText (configFile >> "CfgVehicleIcons" >> getText (configOf _x >> "icon"));
                        if (_icon == "") then { _icon = "\a3\3DEN\Data\Cfg3DEN\Object\iconPlayer_ca.paa"; };
                        [_groupNode, _x, [_x] call BabelSettings_fnc_unitName, _icon, [_x], _color] call _fnc_add;
                    } forEach (units _group);
                } forEach _factionGroups;
            } forEach _factions;
        } forEach _sides;

        _filter = toLower trim _filter;
        private _visible = BabelSettings_nodes apply {_filter == "" || {(toLower (_x select 4)) find _filter != -1}};
        {
            if (_visible select _forEachIndex) then {
                { _visible set [_x, true]; } forEach ([_forEachIndex] call BabelSettings_fnc_descendants);
            };
        } forEach BabelSettings_nodes;
        {
            if (_visible select _forEachIndex) then {
                private _parent = _x select 7;
                while {_parent != -1 && {!(_visible select _parent)}} do {
                    _visible set [_parent, true];
                    _parent = (BabelSettings_nodes select _parent) select 7;
                };
            };
        } forEach BabelSettings_nodes;

        private _selected = (tvSelection _ctrlTree) apply {_ctrlTree tvValue _x};
        private _current = [-1, _ctrlTree tvValue tvCurSel _ctrlTree] select (tvCurSel _ctrlTree isNotEqualTo []);
        private _scroll = ctrlScrollValues _ctrlTree;
        private _firstBuild = isNil "BabelSettings_treeBuilt";
        BabelSettings_treeBuilt = true;

        tvClear _ctrlTree;
        {
            _x params ["", "", "", "", "_text", "_picture", "_color", "_parent"];
            if (_visible select _forEachIndex) then {
                private _parentPath = if (_parent == -1) then {[]} else {(BabelSettings_nodes select _parent) select 1};
                private _path = _parentPath + [_ctrlTree tvAdd [_parentPath, _text]];
                _x set [1, _path];
                _ctrlTree tvSetValue [_path, _forEachIndex];
                _ctrlTree tvSetPicture [_path, _picture];
                if (_color isNotEqualTo []) then { _ctrlTree tvSetPictureColor [_path, _color]; };
                if (_filter != "" || {(_x select 0) isEqualTypeAny [west, ""]}) then { _ctrlTree tvExpand _path; };
            };
        } forEach BabelSettings_nodes;

        if (!_firstBuild) then {
            if (_current != -1 && {((BabelSettings_nodes select _current) select 1) isNotEqualTo []}) then {
                _ctrlTree tvSetCurSel ((BabelSettings_nodes select _current) select 1);
            };
            {
                private _path = (BabelSettings_nodes select _x) select 1;
                if (_path isNotEqualTo []) then { _ctrlTree tvSetSelected [_path, true]; };
            } forEach _selected;
            if (_filter == "") then { _ctrlTree ctrlSetScrollValues _scroll; };
        };
    };

    BabelSettings_fnc_updateTree = {
        private _ctrlTree = BabelSettings_ctrlGroup controlsGroupCtrl IDC_TREE;
        private _lang = BabelCurrentLang;
        private _conds = if (_lang >= 0) then {(BabelArray select _lang) select 1} else {[]};
        private _langName = if (_lang >= 0) then {(BabelArray select _lang) select 0} else {""};
        private _fnc_hasCond = {
            params ["_cond"];
            (_conds findIf {_x isEqualType _cond && {_x == _cond}}) != -1
        };

        // Keyed by Eden entity ID, objects can't be hash map keys
        private _unitSpeaks = createHashMap;
        {
            private _group = _x;
            private _groupHas = _lang in ([_group] call BabelSettings_fnc_getLangs) || {[toLower faction leader _group] call _fnc_hasCond} || {[side _group] call _fnc_hasCond};
            {
                _unitSpeaks set [get3DENEntityID _x, _lang >= 0 && {_groupHas || {_lang in ([_x] call BabelSettings_fnc_getLangs)}}];
            } forEach (units _group);
        } forEach cacheAllPlayerGroups;

        {
            _x params ["_entity", "_path", "_units", "", "_text"];
            if (_path isEqualTo []) then { continue };
            private _speakers = {_unitSpeaks get get3DENEntityID _x} count _units;
            private _own = if (_entity isEqualTypeAny [west, ""]) then {[_entity] call _fnc_hasCond} else {_lang in ([_entity] call BabelSettings_fnc_getLangs)};
            private _status = call {
                if (_lang == -1 || {_units isEqualTo []}) exitWith {STATUS_OFF};
                if (_own || {_speakers == count _units}) exitWith {STATUS_ALL};
                if (_speakers > 0) exitWith {STATUS_SOME};
                STATUS_NONE
            };
            if (_status != STATUS_OFF) then {
                _ctrlTree tvSetTooltip [_path, format ["%1\n%2", _text, [
                    format ["Doesn't speak %1", _langName],
                    format ["Some speak %1", _langName],
                    format ["Speaks %1", _langName]
                ] select _status]];
                _ctrlTree tvSetPictureRight [_path, STATUS_ICONS select _status];
                _ctrlTree tvSetPictureRightColor [_path, STATUS_COLORS select _status];
            } else {
                _ctrlTree tvSetTooltip [_path, _text];
                _ctrlTree tvSetPictureRight [_path, ""];
            };
        } forEach BabelSettings_nodes;
    };

    BabelSettings_fnc_selectedNodes = {
        private _ctrlTree = BabelSettings_ctrlGroup controlsGroupCtrl IDC_TREE;
        private _paths = tvSelection _ctrlTree;
        if (_paths isEqualTo []) then { _paths = [tvCurSel _ctrlTree] - [[]]; };
        _paths = _paths select {
            private _path = _x;
            (_paths findIf {count _x < count _path && {(_path select [0, count _x]) isEqualTo _x}}) == -1
        };
        _paths apply {_ctrlTree tvValue _x}
    };

    // Gives or takes the language on one node only
    BabelSettings_fnc_setOwn = {
        params ["_node", "_lang", "_give"];
        private _entity = (BabelSettings_nodes select _node) select 0;
        if (_entity isEqualTypeAny [west, ""]) exitWith {
            private _entry = BabelArray select _lang;
            private _conds = (_entry select 1) select {!(_x isEqualType _entity && {_x == _entity})};
            if (_give) then { _conds pushBack _entity; };
            _entry set [1, _conds];
        };
        private _list = [_entity] call BabelSettings_fnc_getLangs;
        private _new = _list - [_lang];
        if (_give) then { _new pushBack _lang; _new sort true; };
        if (_new isNotEqualTo _list) then { [_entity, _new] call BabelSettings_fnc_setLangs; };
    };

    BabelSettings_fnc_hasOwn = {
        params ["_node", "_lang"];
        private _entity = (BabelSettings_nodes select _node) select 0;
        if (_entity isEqualTypeAny [west, ""]) exitWith {
            (((BabelArray select _lang) select 1) findIf {_x isEqualType _entity && {_x == _entity}}) != -1
        };
        _lang in ([_entity] call BabelSettings_fnc_getLangs)
    };

    // Takes the language away from the node and everything below it. If a parent gives it, the parent's other children keep it.
    BabelSettings_fnc_remove = {
        private _lang = BabelCurrentLang;
        if (_lang < 0) exitWith {};
        {
            private _node = _x;
            private _ancestors = [];
            private _parent = (BabelSettings_nodes select _node) select 7;
            while {_parent != -1} do {
                _ancestors insert [0, [_parent]];
                _parent = (BabelSettings_nodes select _parent) select 7;
            };
            private _chain = _ancestors + [_node];
            private _granted = false;
            {
                private _ancestor = _x;
                if (_granted || {[_ancestor, _lang] call BabelSettings_fnc_hasOwn}) then {
                    _granted = true;
                    [_ancestor, _lang, false] call BabelSettings_fnc_setOwn;
                    private _next = _chain select (_forEachIndex + 1);
                    {
                        if (_x != _next) then { [_x, _lang, true] call BabelSettings_fnc_setOwn; };
                    } forEach ((BabelSettings_nodes select _ancestor) select 3);
                };
            } forEach _ancestors;
            { [_x, _lang, false] call BabelSettings_fnc_setOwn; } forEach ([_node] + ([_node] call BabelSettings_fnc_descendants));
        } forEach (call BabelSettings_fnc_selectedNodes);
    };

    BabelSettings_fnc_updateSearchIcon = {
        private _empty = BabelSettings_search == "";
        private _ctrlButton = BabelSettings_ctrlGroup controlsGroupCtrl IDC_TREE_SEARCH_CLEAR;
        _ctrlButton ctrlSetText (["\a3\3DEN\Data\Displays\Display3DEN\search_end_ca.paa", "\a3\3DEN\Data\Displays\Display3DEN\search_start_ca.paa"] select _empty);
        _ctrlButton ctrlSetTooltip (["Clear the search", "Search by side, faction, group or role"] select _empty);
    };

    BabelSettings_fnc_refreshAll = {
        call BabelSettings_fnc_refreshList;
        call BabelSettings_fnc_updateTree;
    };

    // ====================================================================================

    switch (_mode) do {
        case "onLoad": {
            private _ctrlGroup = _params select 0;
            BabelSettings_ctrlGroup = _ctrlGroup;

            private _playableUnits = playableUnits;
            _playableUnits pushBackUnique player;
            cacheAllPlayerGroups = allGroups select {(units _x) findIf {_x in _playableUnits} != -1};

            BabelSettings_drafts = createHashMap;
            BabelSettings_filling = false;
            BabelSettings_search = "";
            BabelSettings_treeBuilt = nil;

            BabelArray = "TMF_MissionAcre2Attributes" get3DENMissionAttribute "TMF_AcreBabelSettings";
            if (BabelArray isEqualType "") then { BabelArray = call compile BabelArray; };
            if (isNil "BabelArray" || {!(BabelArray isEqualType [])}) then {
                BabelArray = [
                    ["English", [west]],
                    ["Russian", [east]],
                    ["Greek", [resistance]]
                ];
            } else {
                // Sides are saved as numbers
                {
                    _x params [["_name", ""], ["_conds", []]];
                    _x set [0, _name];
                    _x set [1, _conds apply {if (_x isEqualType 0) then {_x call COMMON_FNC(numToSide)} else {_x}}];
                } forEach BabelArray;
            };
            BabelCurrentLang = 0;

            _ctrlGroup ctrlAddEventHandler ["SetFocus", {with uiNamespace do {BabelSettings_ctrlGroup = _this select 0;};}];
            (_ctrlGroup controlsGroupCtrl IDC_TREE) ctrlAddEventHandler ["KeyDown", {['keyDown', _this] call (uiNamespace getVariable 'BabelSettings_script')}];

            call BabelSettings_fnc_updateSearchIcon;
            [""] call BabelSettings_fnc_buildTree;
            call BabelSettings_fnc_refreshAll;
        };

        case "attributeLoad": {
            // Done in onLoad
        };

        case "attributeSave": {
            if (isNil "BabelArray") exitWith {
                _return = "TMF_MissionAcre2Attributes" get3DENMissionAttribute "TMF_AcreBabelSettings";
            };
            {
                _y params ["_entity", "_value"];
                if ((_entity get3DENAttribute "TMF_BabelLanguages") isNotEqualTo [_value]) then {
                    _entity set3DENAttribute ["TMF_BabelLanguages", _value];
                };
            } forEach (uiNamespace getVariable ["BabelSettings_drafts", createHashMap]);
            BabelSettings_drafts = createHashMap;

            private _array = +BabelArray;
            {
                _x set [1, (_x select 1) apply {if (_x isEqualType west) then {_x call COMMON_FNC(sideToNum)} else {_x}}];
            } forEach _array;
            _return = str _array;
        };

        case "langSelChanged": {
            if (BabelSettings_filling) exitWith {};
            _params params ["", "_row"];
            if (BabelArray isEqualTo []) exitWith {};
            BabelCurrentLang = _row;
            call BabelSettings_fnc_refreshAll;
        };

        case "langAddClick": {
            [-1] call BabelSettings_fnc_openName;
        };

        case "langEditClick": {
            if (BabelCurrentLang < 0) exitWith {};
            [BabelCurrentLang] call BabelSettings_fnc_openName;
        };

        case "langNameOk": {
            _params params ["_display"];
            private _name = trim ctrlText (_display displayCtrl IDC_EDITOR_SHORT);
            if (_name == "") exitWith {};
            if (BabelSettings_editLang == -1) then {
                BabelCurrentLang = BabelArray pushBack [_name, []];
            } else {
                (BabelArray select BabelSettings_editLang) set [0, _name];
            };
            _display closeDisplay 1;
            call BabelSettings_fnc_refreshAll;
        };

        case "langDelClick": {
            private _deleted = BabelCurrentLang;
            if (_deleted < 0) exitWith {};
            private _mapping = [];
            for "_i" from 0 to (count BabelArray - 1) do { _mapping pushBack ([[_i, _i - 1] select (_i > _deleted), -1] select (_i == _deleted)); };
            BabelArray deleteAt _deleted;
            [_mapping] call BabelSettings_fnc_remap;
            call BabelSettings_fnc_refreshAll;
        };

        case "langUp";
        case "langDown": {
            private _from = BabelCurrentLang;
            private _to = _from + ([1, -1] select (_mode == "langUp"));
            if (_from < 0 || {_to < 0} || {_to >= count BabelArray}) exitWith {};
            private _entry = BabelArray select _from;
            BabelArray set [_from, BabelArray select _to];
            BabelArray set [_to, _entry];
            private _mapping = [];
            for "_i" from 0 to (count BabelArray - 1) do { _mapping pushBack _i; };
            _mapping set [_from, _to];
            _mapping set [_to, _from];
            [_mapping] call BabelSettings_fnc_remap;
            BabelCurrentLang = _to;
            call BabelSettings_fnc_refreshAll;
        };

        case "langTreeGive": {
            if (BabelCurrentLang < 0) exitWith {};
            { [_x, BabelCurrentLang, true] call BabelSettings_fnc_setOwn; } forEach (call BabelSettings_fnc_selectedNodes);
            call BabelSettings_fnc_refreshAll;
        };

        case "langTreeRemove": {
            call BabelSettings_fnc_remove;
            call BabelSettings_fnc_refreshAll;
        };

        case "searchChanged": {
            _params params ["", "_text"];
            if (_text isEqualTo BabelSettings_search) exitWith {};
            BabelSettings_search = _text;
            call BabelSettings_fnc_updateSearchIcon;
            [_text] call BabelSettings_fnc_buildTree;
            call BabelSettings_fnc_updateTree;
        };

        case "searchClear": {
            (BabelSettings_ctrlGroup controlsGroupCtrl IDC_TREE_SEARCH) ctrlSetText "";
            BabelSettings_search = "";
            call BabelSettings_fnc_updateSearchIcon;
            [""] call BabelSettings_fnc_buildTree;
            call BabelSettings_fnc_updateTree;
        };

        case "keyDown": {
            _params params ["", "_key", "_shift", "_ctrl", "_alt"];
            if (_shift || _ctrl || _alt) exitWith {};
            if (_key == 0xD3) exitWith { // Delete
                call BabelSettings_fnc_remove;
                call BabelSettings_fnc_refreshAll;
                _return = true;
            };
        };
    };
};

_return
