#include "\x\tmf\addons\orbat\script_component.hpp"
#pragma hemtt ignore_variables ["_params"] // Defined by the calling code
TRACE_1("OrbatSettings orbatBinSwitch",_params);
// Converts the hierarchy between one bin per side and one bin per faction. A bin is [side or faction, [data, children]],
// groups and vehicles only store the ID of their entry (TMF_OrbatParent, -1 for the root entry of their bin).
_params params ["_ctrlGroup", "_toSides"];
with uiNamespace do {
    OrbatSettings_ctrlGroup = _ctrlGroup; // Lost its focus to the confirmation message

    private _fnc_getIds = {
        params ["_data", "_children"];
        private _ids = [_data select 0];
        { _ids append (_x call _fnc_getIds); } forEach _children;
        _ids
    };
    private _fnc_getFactionSide = {
        params ["_faction"];
        private _index = cacheAllPlayerGroups findIf {faction (leader _x) == _faction};
        if (_index != -1) exitWith {side (cacheAllPlayerGroups select _index)};
        getNumber (configFile >> "CfgFactionClasses" >> _faction >> "side") call EFUNC(common,numToSide)
    };
    // Factions that get a copy of the hierarchy of a side
    private _fnc_getSideFactions = {
        params ["_side"];
        private _factions = [];
        { _factions pushBackUnique faction (leader _x); } forEach (cacheAllPlayerGroups select {side _x == _side});
        if (_factions isEqualTo []) then {
            _factions pushBack (["OPF_F", "BLU_F", "IND_F", "CIV_F"] param [_side call EFUNC(common,sideToNum), "CIV_F"]);
        };
        _factions
    };

    private _oldBins = OrbatSettings_Array select {(_x select 1) isNotEqualTo []};
    private _nextId = -1;
    { _nextId = _nextId max (selectMax ((_x select 1) call _fnc_getIds)); } forEach _oldBins;
    _nextId = _nextId + 1;

    // Everything on the ORBAT: [entity, old bin, new bin, parent ID]
    private _entities = cacheAllPlayerGroups apply {
        private _bins = [faction (leader _x), side _x];
        if (!_toSides) then { reverse _bins; };
        [_x, _bins select 0, _bins select 1, ([_x, "TMF_OrbatParent"] call fn_getDraft) param [0, -1]]
    };
    {
        private _vehicle = _x;
        private _team = ([_vehicle, "TMF_orbat_team"] call fn_getDraft) param [0, ""];
        private _isSideTeam = _team in ["0", "1", "2", "3"];
        if (_team != "" && {_isSideTeam isNotEqualTo _toSides}) then {
            private _oldBin = _team;
            private _newBin = sideUnknown;
            private _newTeam = "";
            if (_toSides) then {
                _newBin = [_team] call _fnc_getFactionSide;
                _newTeam = str (_newBin call EFUNC(common,sideToNum));
            } else {
                _oldBin = (parseNumber _team) call EFUNC(common,numToSide);
                private _factions = [_oldBin] call _fnc_getSideFactions;
                _newBin = _factions select ((_factions findIf {_x == faction _vehicle}) max 0);
                _newTeam = toLower _newBin;
            };
            _entities pushBack [_vehicle, _oldBin, _newBin, ([_vehicle, "TMF_OrbatParent"] call fn_getDraft) param [0, -1]];
            [_vehicle, "TMF_orbat_team", _newTeam] call fn_setDraft;
        };
    } forEach vehicles;

    // Removes entries that only have groups of other factions
    private _fnc_prune = {
        params ["_data", "_children", "_ownIds", "_otherIds"];
        private _id = _data select 0;
        private _hasOwn = _id in _ownIds;
        private _hasOther = _id in _otherIds;
        private _keep = [];
        {
            ([_x select 0, _x select 1, _ownIds, _otherIds] call _fnc_prune) params ["_childOwn", "_childOther"];
            if (_childOwn || !_childOther) then { _keep pushBack _x; };
            _hasOwn = _hasOwn || _childOwn;
            _hasOther = _hasOther || _childOther;
        } forEach +_children;
        _children resize 0;
        _children append _keep;
        [_hasOwn, _hasOther]
    };
    private _fnc_renumber = {
        params ["_data", "_children"];
        _idMap set [_data select 0, _nextId];
        _data set [0, _nextId];
        _nextId = _nextId + 1;
        { _x call _fnc_renumber; } forEach _children;
    };

    private _newBins = [];
    private _usedIds = [];
    private _parents = []; // [entity, new ID]
    // Adds a copy of an old hierarchy to a new bin
    private _fnc_addTree = {
        params ["_oldBin", "_oldRoot", "_newBin", "_prune"];
        private _root = +_oldRoot;
        private _rootId = (_root select 0) select 0;
        private _ids = _root call _fnc_getIds;
        private _binEntities = _entities select {(_x select 1) isEqualTo _oldBin || {_oldBin isEqualType "" && {(_x select 1) == _oldBin}}};
        _binEntities = _binEntities apply {[_x select 0, _x select 2, [_rootId, _x select 3] select ((_x select 3) in _ids)]};
        private _own = _binEntities select {(_x select 1) isEqualTo _newBin};

        if (_prune) then {
            private _ownIds = _own apply {_x select 2};
            [_root select 0, _root select 1, _ownIds, (_binEntities - _own) apply {_x select 2}] call _fnc_prune;
            // Drop the extra root that joined several factions
            if (((_root select 0) select [1, 4]) isEqualTo ["", "", "", "Platoon"] && {count (_root select 1) == 1} && {!(((_root select 0) select 0) in _ownIds)}) then {
                _root = (_root select 1) select 0;
            };
        };

        private _idMap = createHashMap;
        if (((_root call _fnc_getIds) arrayIntersect _usedIds) isNotEqualTo []) then { _root call _fnc_renumber; };
        _usedIds append (_root call _fnc_getIds);
        {
            _x params ["_entity", "", "_id"];
            _parents pushBack [_entity, _idMap getOrDefault [_id, _id]];
        } forEach _own;

        private _index = _newBins findIf {(_x select 0) isEqualTo _newBin};
        if (_index == -1) then {
            _newBins pushBack [_newBin, [_root]];
        } else {
            ((_newBins select _index) select 1) pushBack _root;
        };
    };

    if (_toSides) then {
        {
            _x params ["_faction", "_root"];
            [_faction, _root, [_faction] call _fnc_getFactionSide, false] call _fnc_addTree;
        } forEach _oldBins;
    } else {
        {
            _x params ["_side", "_root"];
            private _factions = [_side] call _fnc_getSideFactions;
            { [_side, _root, _x, count _factions > 1] call _fnc_addTree; } forEach _factions;
        } forEach _oldBins;
    };
    // Sides and factions that had no hierarchy yet
    {
        private _bin = _x;
        if (_newBins findIf {(_x select 0) isEqualTo _bin} == -1) then { _newBins pushBack [_bin, []]; };
    } forEach ([OrbatFactionsPresent, OrbatSidesPresent] select _toSides);

    private _rootIds = [];
    OrbatSettings_Array = _newBins apply {
        _x params ["_bin", "_roots"];
        private _root = _roots param [0, []];
        if (count _roots != 1) then {
            _root = [[_nextId, "", "", "", "Platoon", 0], _roots];
            _nextId = _nextId + 1;
        };
        { (_x select 0) set [5, _forEachIndex]; } forEach ([_roots, []] select (count _roots == 1));
        _rootIds pushBack ((_root select 0) select 0);
        [_bin, _root]
    };
    {
        _x params ["_entity", "_id"];
        private _oldId = ([_entity, "TMF_OrbatParent"] call fn_getDraft) param [0, -1];
        if (_oldId != _id && {_oldId != -1 || !(_id in _rootIds)}) then {
            [_entity, "TMF_OrbatParent", _id] call fn_setDraft;
        };
    } forEach _parents;

    // Stay on the ORBAT that was open
    private _selection = if (_toSides) then {
        [OrbatSelection] call _fnc_getFactionSide
    } else {
        ([OrbatSelection] call _fnc_getSideFactions) select 0
    };
    OrbatSelection = [(OrbatSettings_Array select 0) select 0, _selection] select (OrbatSettings_Array findIf {(_x select 0) isEqualTo _selection} != -1);

    {(OrbatSettings_ctrlGroup controlsGroupCtrl _x) ctrlShow true;} forEach (MAIN_IDCS);
    {(OrbatSettings_ctrlGroup controlsGroupCtrl _x) ctrlShow false;} forEach (EDIT_IDCS);
    {(OrbatSettings_ctrlGroup controlsGroupCtrl _x) ctrlShow false;} forEach (MOVE_IDCS);
    private _string = if (_toSides) then {
        OrbatSelection call EFUNC(common,sideToString)
    } else {
        getText (configFile >> "CfgFactionClasses" >> OrbatSelection >> "displayName")
    };
    (OrbatSettings_ctrlGroup controlsGroupCtrl 101) ctrlSetText format ["< %1 >", _string];
    (OrbatSettings_ctrlGroup controlsGroupCtrl 100) lbSetCurSel (parseNumber !_toSides);
    ["refreshTree"] call OrbatSettings_script;
};
