
#include "\x\tmf\addons\orbat\script_component.hpp"
#pragma hemtt ignore_variables ["_mode"] // Defined by the calling code
TRACE_1("OrbatSettings moveAny",_params);
with uiNamespace do {
    private _ctrlTree = OrbatSettings_ctrlGroup controlsGroupCtrl 102;
    // Every selected item moves. Up and Bottom go from the top of the tree, Down and Top from the bottom, so the
    // selected items keep their order, and an item doesn't move past a selected neighbour that couldn't move.
    private _paths = tvSelection _ctrlTree;
    if (_paths isEqualTo []) then { _paths = [tvCurSel _ctrlTree] - [[]]; };
    _paths sort true;
    if (_mode in ["moveDown", "moveTop"]) then { reverse _paths; };
    private _moveValues = _paths apply {OrbatTree_Data select (_ctrlTree tvValue _x)};

    // MOVE CODE
    private _idx = -1;
    {
        if ((_x select 0) isEqualTo OrbatSelection) exitWith { _idx = _forEachIndex;};
    } forEach OrbatSettings_Array;
    if ((cacheAllPlayerGroups isEqualTo []) and _idx == -1) exitWith {};
    if (_idx == -1) then {
        //_idx = OrbatSettings_Array pushBack [OrbatSelection,[]];
    };

    private _relevantGroups = [];
    private _relevantVehicles = [];
    if (OrbatSelection isEqualType east) then {
        _relevantGroups = (cacheAllPlayerGroups select {side _x == OrbatSelection});
        private _sideStr = str (OrbatSelection call EFUNC(common,sideToNum));
        _relevantVehicles = vehicles select {(([_x, "TMF_orbat_team"] call fn_getDraft) param [0,""]) isEqualTo _sideStr};
    };
    if (OrbatSelection isEqualType "") then {
        _relevantGroups = (cacheAllPlayerGroups select {faction (leader _x) == OrbatSelection});
        _relevantVehicles = vehicles select {(([_x, "TMF_orbat_team"] call fn_getDraft) param [0,""]) isEqualTo (toLower OrbatSelection)};
    };

    private _rootEntry = (OrbatSettings_Array select _idx) select 1;
    {
        private _value = _x;
        if (_value isEqualType objNull) then {
            // Units are shown under their own group, so they move among its units with a marker
            private _siblings = [];
            {
                private _markerEntry = ([_x, "TMF_SpecialistMarker"] call fn_getDraft) select 0;
                if (_markerEntry isEqualType "") then { _markerEntry = call compile _markerEntry; };
                if ((_markerEntry param [0, ""]) != "") then {
                    _siblings pushBack [_markerEntry param [2, 0], _forEachIndex, _x, _markerEntry];
                };
            } forEach (units group _value);
            _siblings sort true;
            private _order = _siblings apply {_x select 2};
            private _index = _order find _value;
            if (_index == -1) then { continue };
            private _newIndex = switch (_mode) do {
                case "moveTop": {0};
                case "moveBottom": {count _order - 1};
                case "moveUp": {(_index - 1) max 0};
                default {(_index + 1) min (count _order - 1)};
            };
            private _neighbour = _order select _newIndex;
            if (_mode in ["moveUp", "moveDown"] && {_neighbour isNotEqualTo _value} && {_neighbour in _moveValues}) then { continue };
            _order deleteAt _index;
            _order insert [_newIndex, [_value]];
            // Store the new order as sort IDs 0, 1, 2...
            {
                private _unit = _x;
                private _markerEntry = +((_siblings select (_siblings findIf {(_x select 2) isEqualTo _unit})) select 3);
                if ((_markerEntry param [2, -1]) != _forEachIndex) then {
                    _markerEntry set [2, _forEachIndex];
                    [_unit, "TMF_SpecialistMarker", str _markerEntry] call fn_setDraft;
                };
            } forEach _order;
            continue;
        };
        private _toPlace = [];
        private _reserveId = (_rootEntry select 0) select 0;
        private _playableUnits = (playableUnits+switchableUnits+[player]);
        _playableUnits = _playableUnits arrayIntersect _playableUnits;
        {
            if (_x in cacheAllPlayerGroups) then {
                private _var = ([_x, "TMF_OrbatParent"] call fn_getDraft) # 0;
                if (_var != -1) then {
                    _toPlace pushBack [_var, _x];
                } else {
                    _toPlace pushBack [_reserveId, _x];
                };
            };
        } forEach _relevantGroups;
        //Find existing IDs in the tree.
        private _orbatTreeUsedIDs = [];
        tmf_fnc_findUsedIDs = {
            params["_data","_children"];

            _data params ["_id"];
            _orbatTreeUsedIDs pushBack _id;

            {
                _x call tmf_fnc_findUsedIDs;
            } forEach _children;
        };
        _rootEntry call tmf_fnc_findUsedIDs;
        tmf_fnc_findUsedIDs = nil;
        {
            private _var = ([_x, "TMF_OrbatParent"] call fn_getDraft) # 0;
            if (_var != -1) then {
                if (_var in _orbatTreeUsedIDs) then {
                    _toPlace pushBack [_var, _x];
                } else {
                    [_x, "TMF_OrbatParent", -1] call fn_setDraft;
                    _toPlace pushBack [_reserveId, _x];
                };
            } else {
                _toPlace pushBack [_reserveId, _x];
            };
        } forEach _relevantVehicles;

        fn_processTreeEntry = {
            params ["_entry", "_location"];

            if (count _entry == 0) exitWith {}; // nothing to process

            _entry params ["_data", "_children"];
            _data params ["_uniqueID"];

            //ENTITY,SORT_ID
            orbat_queue = [];

            // Children Logic
            {
                if (count _x > 0) then {
                    private _data = (_x select 0);
                    if ((_data select 0) isEqualTo _value) then { _value = _x }; //attempted array fix
                    if (count _data > 5) then {
                        private _sortId = (_x select 0) select 5; // ID
                        orbat_queue pushBack [_sortId,_x];
                    };
                };
            } forEach _children;


            {
                _x params ["_id", "_entity"];
                if (_id == _uniqueID) then {
                    if (_entity isEqualType grpNull || {_entity in vehicles}) then {
                        private _markerEntry = ([_entity, "TMF_groupMarker"] call fn_getDraft) # 0;
                        if (_markerEntry isEqualType "") then { _markerEntry = call compile _markerEntry; };
                        private _sortId = 0;
                        if (count _markerEntry > 3) then {
                            _sortId = _markerEntry select 3;
                        };
                        orbat_queue pushBack [_sortId, _entity];

                        _toPlace set [_forEachIndex, -1];
                    } else {
                        if (_entity isEqualType objNull) then {
                            private _markerEntry = ([_entity, "TMF_SpecialistMarker"] call fn_getDraft) # 0;
                            if (_markerEntry isEqualType "") then { _markerEntry = call compile _markerEntry; };
                            private _sortId = 0;
                            if (count _markerEntry > 2) then {
                                _sortId = _markerEntry select 2;
                            };
                            orbat_queue pushBack [_sortId, _entity];

                            _toPlace set [_forEachIndex, -1];
                        };
                    };
                };
            } forEach _toPlace;
            _toPlace = _toPlace - [-1];

            //Sort queue
            orbat_queue sort true;


            private _found = false;
            {
                _x params ["_sortId","_entry"];
                if (_entry isEqualTo _value) exitWith {
                    _found = true;
                    private _newsSortId = _sortId; // keep old ID

                    private _swapEntry = -1;

                    if (_mode == "moveTop") then {
                        _newsSortId = ((orbat_queue select (0)) select 0)-1;
                        _swapEntry = -1;
                    };
                    if (_mode == "moveBottom") then {
                        _newsSortId = ((orbat_queue select -1) select 0)+1;
                        _swapEntry = -1;
                    };
                    if (_mode == "moveDown") then {
                        if (_forEachIndex +1 < count orbat_queue) then {
                            _newsSortId = ((orbat_queue select (_forEachIndex + 1)) select 0);
                            _swapEntry = ((orbat_queue select (_forEachIndex + 1)) select 1);
                        };
                    };
                    if (_mode == "moveUp") then {
                        if (_forEachIndex - 1 > -1) then {
                            _newsSortId = ((orbat_queue select (_forEachIndex - 1)) select 0);
                            _swapEntry = ((orbat_queue select (_forEachIndex - 1)) select 1);
                        };
                    };
                    private _swapValue = if (_swapEntry isEqualType []) then {(_swapEntry select 0) select 0} else {_swapEntry};
                    if (_swapValue in _moveValues) exitWith {}; // A selected neighbour that couldn't move
                    // Put in place
                    if (_entry isEqualType []) then {
                        private _data = (_entry select 0);
                        _data set [5,_newsSortId];
                    };
                    if (_entry isEqualType grpNull || {_entry in vehicles}) then {

                        private _markerEntry = ([_entry, "TMF_groupMarker"] call fn_getDraft) # 0;
                        if (_markerEntry isEqualType "") then { _markerEntry = call compile _markerEntry; };

                        if (count _markerEntry == 0) then {
                            _markerEntry = (+["","","",0]);
                        };

                        _markerEntry set [3,_newsSortId];
                        [_entry, "TMF_groupMarker", str _markerEntry] call fn_setDraft;
                    } else {
                        if (_entry isEqualType objNull) then {
                            private _markerEntry = ([_entry, "TMF_SpecialistMarker"] call fn_getDraft) # 0;
                            if (_markerEntry isEqualType "") then { _markerEntry = call compile _markerEntry; };
                            if (count _markerEntry == 0) then {
                                _markerEntry = ["","",0];
                            };

                            _markerEntry set [2,_newsSortId];
                            [_entry, "TMF_SpecialistMarker", str _markerEntry] call fn_setDraft
                        };
                    };
                    // Swap
                    if (_swapEntry isEqualType []) then {
                        private _data = (_swapEntry select 0);
                        _data set [5,_sortId];
                    };
                    if (_swapEntry isEqualType grpNull || {_swapEntry in vehicles}) then {
                        private _markerEntry = ([_swapEntry, "TMF_groupMarker"] call fn_getDraft) # 0;
                        if (_markerEntry isEqualType "") then { _markerEntry = call compile _markerEntry; };

                        if (count _markerEntry == 0) then {
                            _markerEntry = (+["","","",0]);
                        };

                        _markerEntry set [3,_sortId];
                        [_swapEntry, "TMF_groupMarker", str _markerEntry] call fn_setDraft;
                    } else {
                        if (_swapEntry isEqualType objNull) then {
                            private _markerEntry = ([_swapEntry, "TMF_SpecialistMarker"] call fn_getDraft) # 0;
                            if (_markerEntry isEqualType "") then { _markerEntry = call compile _markerEntry; };
                            if (count _markerEntry == 0) then {
                                _markerEntry = ["","",0];
                            };

                            _markerEntry set [2,_sortId];
                            [_swapEntry, "TMF_SpecialistMarker", str _markerEntry] call fn_setDraft
                        };
                    };
                };
            } forEach orbat_queue;

            //do sub children
            if (!_found) then {
                {
                    _x params ["","_entry"];
                    if (_entry isEqualType []) then {
                        [_entry, _location] call fn_processTreeEntry;
                    };
                } forEach orbat_queue;
            };
            //orbat_queue = nil;
        };
        [_rootEntry, []] call fn_processTreeEntry;
    } forEach _moveValues;



    //END MOVE


    ["refreshTree"] call OrbatSettings_script;
};
