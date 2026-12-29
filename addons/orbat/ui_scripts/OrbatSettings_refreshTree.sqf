
#include "\x\tmf\addons\orbat\script_component.hpp"
TRACE_1("OrbatSettings refreshTree",_params);
with uiNamespace do {
    private _ctrlTree = OrbatSettings_ctrlGroup controlsGroupCtrl 102;

    // Rebuilding the tree loses the selection and the scroll position, so remember them unless another side or faction is shown
    private _selected = [];
    private _current = [];
    private _scroll = [];
    if (!isNil "OrbatSettings_treeBin" && {!isNil "OrbatSelection"} && {OrbatSettings_treeBin isEqualTo OrbatSelection}) then {
        _selected = (tvSelection _ctrlTree) apply {OrbatTree_Data select (_ctrlTree tvValue _x)};
        private _curSel = tvCurSel _ctrlTree;
        if (_curSel isNotEqualTo []) then {
            _current = OrbatTree_Data select (_ctrlTree tvValue _curSel);
        };
        _scroll = ctrlScrollValues _ctrlTree;
    };

    tvClear _ctrlTree;
    if (isNil "OrbatSelection") exitWith {};
    OrbatSettings_treeBin = OrbatSelection;
    private _idx = -1;
    {
        if ((_x select 0) isEqualTo OrbatSelection) exitWith { _idx = _forEachIndex;};
    } forEach OrbatSettings_Array;
    if ((cacheAllPlayerGroups isEqualTo []) and _idx == -1) exitWith {};
    if (_idx == -1) then {
        _idx = OrbatSettings_Array pushBack [OrbatSelection,[]];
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

    if (count _rootEntry == 0) then {
        _rootEntry pushBack (+[call fn_findNextFreeId, "", "", "", "Platoon",0]);
        _rootEntry pushBack [];
    };
    // The hierarchy is collected as nodes first, so the search can hide nodes and still show their parents.
    // Node: [parent node index or -1, text, picture, value, tooltip, colour]. A parent always comes before its children.
    OrbatTree_Nodes = [];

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

    private _toPlace = [];
    private _reserveId = (_rootEntry select 0) select 0;
    private _playableUnits = (playableUnits+switchableUnits+[player]);
    _playableUnits = _playableUnits arrayIntersect _playableUnits;
    {
        if (_x in cacheAllPlayerGroups) then {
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

            // Units with a specialist marker sit next to their group, under the group's parent, as on the map
            private _groupParent = (_toPlace select -1) select 0; // Where the group was placed, also if its parent was invalid
            {
                private _markerEntry = ([_x, "TMF_SpecialistMarker"] call fn_getDraft) # 0;
                if (_markerEntry isEqualType "") then { _markerEntry = call compile _markerEntry; };
                if (count _markerEntry > 0) then {
                    _markerEntry params ["_mTexture"];
                    if (_mTexture != "") then {
                        _toPlace pushBack [_groupParent, _x];
                    };
                };
            } forEach (units _x);
        };
    } forEach _relevantGroups;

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
        _data params ["_uniqueID","_name","_tex1","_tex2",["_fName",""]];

        private _string = [_fName, "(unnamed)"] select (_fName == "");
        if (_name != "") then {
            _string = format ["%1  [%2]", _string, _name];
        };

        private _myLocation = OrbatTree_Nodes pushBack [_location, _string, _tex1, _uniqueID, format ["Briefing: %1\nMarker: %2", _fName, _name], []];

        //ENTITY,SORT_ID
        orbat_queue = [];

        private _fnc_addinQueue = {
            params["_proposedID", "_entity"];
            private _returnID = -1;
            for "_testingId" from _proposedID to _proposedID+200 do {
                private _collision = false;
                {
                    if (_testingId isEqualTo (_x select 0)) exitWith {_collision = true;}
                } forEach orbat_queue;

                if (!_collision) exitWith {
                    _returnID = _testingId;
                };
            };
            orbat_queue pushBack [_returnId, _entity];
            _returnID
        };

        // Children Logic
        {
            if (count _x > 0) then {
                private _data = (_x select 0);
                if (count _data > 5) then {
                    private _sortId = (_x select 0) select 5; // ID
                    private _returnedId = [_sortId,_x] call _fnc_addinQueue;
                    if (_returnedId != _sortId) then {
                        _data set [5, _returnedId];
                    };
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
                    if (count _markerEntry > 0) then {
                        if (count _markerEntry > 2) then {
                            _sortId = _markerEntry select 3;
                        };
                    } else {
                        _markerEntry = ["","","",0];
                    };
                    private _returnedId = [_sortId, _entity] call _fnc_addinQueue;

                    if (_returnedId != _sortId) then {
                        _markerEntry set [3,_returnedId];
                        [_entity, "TMF_groupMarker", str _markerEntry] call fn_setDraft
                    };

                    _toPlace set [_forEachIndex,-1];
                } else {
                    if (_entity isEqualType objNull) then {
                        private _markerEntry = ([_entity, "TMF_SpecialistMarker"] call fn_getDraft) # 0;
                        if (_markerEntry isEqualType "") then { _markerEntry = call compile _markerEntry; };
                        if (count _markerEntry > 0) then {
                            _markerEntry params ["_mTexture","",["_sortId",0]];
                            if (_mTexture != "") then {
                                private _returnedId = [_sortId, _entity] call _fnc_addinQueue;
                                if (_returnedId != _sortId) then {
                                    _markerEntry set [2,_returnedId];
                                    [_entity, "TMF_SpecialistMarker", str _markerEntry] call fn_setDraft
                                };
                            };
                        };
                        _toPlace set [_forEachIndex,-1];
                    };
                };
            };
        } forEach _toPlace;
        _toPlace = _toPlace - [-1];

        //Sort queue
        orbat_queue sort true;

        {
            _x params ["","_entry"];
            //Virtual Array
            if (_entry isEqualType []) then {
                [_entry, _myLocation] call fn_processTreeEntry;
            };
            //Groups and vehicles
            private _isVeh = _entry in vehicles;
            if (_entry isEqualType grpNull || _isVeh) then {
                private _groupMarkerData =  ([_entry, "TMF_groupMarker"] call fn_getDraft) select 0;
                if (_groupMarkerData isEqualType "") then { _groupMarkerData = call compile _groupMarkerData; };
                _groupMarkerData params [["_icon", ""], ["_mName", ""]];

                private _string = "";
                private _tooltip = "";
                if (_isVeh) then {
                    private _callsign = (_entry get3DENAttribute "TMF_orbat_vehicleCallsign") param [0,""];
                    _string = getText (configOf _entry >> "displayName");
                    _tooltip = "Vehicle: " + _string;
                    if (_callsign != "") then {
                        _string = format ["%1 ""%2""", _string, _callsign];
                        _tooltip = _tooltip + "\nCallsign: " + _callsign;
                    };
                } else {
                    _string = groupId _entry;
                    _tooltip = "Group: " + _string;
                };
                if (_mName != "") then {
                    // Only show the marker text when it adds something, e.g. not "CSAT CO  [CSAT CO]"
                    if (_mName != _string) then { _string = format ["%1  [%2]", _string, _mName]; };
                    _tooltip = _tooltip + "\nMarker: " + _mName;
                };
                private _picture = _icon;
                private _colour = [];
                if (_icon == "") then {
                    if (_isVeh) then { _picture = getText (configOf _entry >> "picture"); };
                    _tooltip = _tooltip + "\nNo map marker";
                };
                if ((([_entry, "TMF_OrbatParent"] call fn_getDraft) param [0, -1]) == -1) then {
                    _colour = [1, 0.7, 0.2, 1];
                    _tooltip = _tooltip + "\nNot placed in the ORBAT yet. It stays under the top entry until you move it.";
                };
                OrbatTree_Nodes pushBack [_myLocation, _string, _picture, _entry, _tooltip, _colour];
            } else {
                // Units with a specialist marker
                if (_entry isEqualType objNull) then {
                    private _unitMarkerData = ([_entry, "TMF_SpecialistMarker"] call fn_getDraft) select 0;
                    if (_unitMarkerData isEqualType "") then { _unitMarkerData = call compile _unitMarkerData; };
                    _unitMarkerData params [["_unitIcon", ""], ["_unitMarker", ""]];
                    if (_unitIcon != "") then {
                        private _roleDesc = (_entry get3DENAttribute "description") select 0;
                        if (_roleDesc isEqualTo "") then {
                            _roleDesc = getText (configOf _entry >> "displayName");
                        };
                        private _unitString = _roleDesc;
                        if (_unitMarker != "" && {_unitMarker != _roleDesc}) then {
                            _unitString = format ["%1  [%2]", _roleDesc, _unitMarker];
                        };
                        OrbatTree_Nodes pushBack [_myLocation, _unitString, _unitIcon, _entry, format ["Unit: %1\nGroup: %2\nMarker: %3", _roleDesc, groupId group _entry, _unitMarker], []];
                    };
                };
            };
        } forEach orbat_queue;
    };
    [_rootEntry, -1] call fn_processTreeEntry;
    orbat_queue = nil;

    // A node shows when its text or a parent's matches the search, and parents show when a child does
    private _filter = toLower trim (uiNamespace getVariable ["OrbatSettings_search", ""]);
    private _visible = [];
    {
        _x params ["_parent", "_text"];
        _visible pushBack (_filter == "" || {(toLower _text) find _filter != -1} || {_parent != -1 && {_visible select _parent}});
    } forEach OrbatTree_Nodes;
    for "_i" from (count OrbatTree_Nodes - 1) to 0 step -1 do {
        private _parent = (OrbatTree_Nodes select _i) select 0;
        if (_visible select _i && {_parent != -1}) then { _visible set [_parent, true]; };
    };

    OrbatTree_Data = []; // Value of each item, its tree value is the index
    OrbatTree_Paths = []; // Tree path of each entry of OrbatTree_Data
    private _nodePaths = [];
    {
        _x params ["_parent", "_text", "_picture", "_value", "_tooltip", "_colour"];
        private _path = [];
        if (_visible select _forEachIndex) then {
            private _parentPath = [_nodePaths select _parent, []] select (_parent == -1);
            _path = _parentPath + [_ctrlTree tvAdd [_parentPath, _text]];
            _ctrlTree tvSetPicture [_path, _picture];
            _ctrlTree tvSetTooltip [_path, _tooltip];
            if (_colour isNotEqualTo []) then { _ctrlTree tvSetColor [_path, _colour]; };
            _ctrlTree tvSetValue [_path, OrbatTree_Data pushBack _value];
            OrbatTree_Paths pushBack _path;
            _ctrlTree tvExpand _path;
        };
        _nodePaths pushBack _path;
    } forEach OrbatTree_Nodes;

    if (_current isNotEqualTo []) then {
        private _index = OrbatTree_Data find _current;
        if (_index != -1) then {
            _ctrlTree tvSetCurSel (OrbatTree_Paths select _index);
        };
    };
    {
        private _index = OrbatTree_Data find _x;
        if (_index != -1) then {
            _ctrlTree tvSetSelected [OrbatTree_Paths select _index, true];
        };
    } forEach _selected;
    if (_scroll isNotEqualTo [] && {_filter == ""}) then {
        _ctrlTree ctrlSetScrollValues _scroll;
    };
};
