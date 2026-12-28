
#include "\x\tmf\addons\orbat\script_component.hpp"
TRACE_1("OrbatSettings treeMoveClick",_params);
with uiNamespace do {
    private _ctrlTree = OrbatSettings_ctrlGroup controlsGroupCtrl 102;
    private _paths = tvSelection _ctrlTree;
    if (_paths isEqualTo []) then { _paths = [tvCurSel _ctrlTree] - [[]]; };
    // The root entry can't be moved, and an entry takes everything under it along, so skip items whose ancestor is selected too
    _paths = _paths select {
        private _path = _x;
        count _path > 1 && {_paths findIf {count _x < count _path && {(_path select [0, count _x]) isEqualTo _x}} == -1}
    };
    // Units follow their group
    OrbatSettings_moveItems = (_paths apply {OrbatTree_Data select (_ctrlTree tvValue _x)}) select {
        _x isEqualType 0 || {_x isEqualType grpNull} || {_x in vehicles}
    };
    if (OrbatSettings_moveItems isEqualTo []) exitWith {};

    {(OrbatSettings_ctrlGroup controlsGroupCtrl _x) ctrlShow false;} forEach (MAIN_IDCS);
    {(OrbatSettings_ctrlGroup controlsGroupCtrl _x) ctrlShow false;} forEach (EDIT_IDCS);
    {(OrbatSettings_ctrlGroup controlsGroupCtrl _x) ctrlShow true;} forEach (MOVE_IDCS);

    private _count = count OrbatSettings_moveItems;
    (OrbatSettings_ctrlGroup controlsGroupCtrl 120) ctrlSetText (["Select the new parent (double click)", format ["Select the new parent of %1 items (double click)", _count]] select (_count > 1));

    // An entry can't become its own child, so hide the moved entries and their children
    private _excludedIds = OrbatSettings_moveItems select {_x isEqualType 0};
    _ctrlTree = OrbatSettings_ctrlGroup controlsGroupCtrl 108;
    tvClear _ctrlTree;

    private _idx = OrbatSettings_Array findIf {(_x select 0) isEqualTo OrbatSelection};
    if (_idx == -1) then {
        _idx = OrbatSettings_Array pushBack [OrbatSelection,[]];
    };

    private _rootEntry = (OrbatSettings_Array select _idx) select 1;

    if (count _rootEntry == 0) then {
        _rootEntry pushBack [call fn_findNextFreeId, "", "", ""];
        _rootEntry pushBack [];
    };

    fn_processTreeEntry2 = {
        params ["_entry", "_location"];

        if (count _entry == 0) exitWith {}; // nothing to process

        _entry params ["_data", "_children"];
        _data params ["_id","_name","_tex1","_tex2",["_fName",""]];

        if !(_id in _excludedIds) then {
            private _string = _fName;
            if (_name != "") then {
                _string = format["%1 (Marker: %2)", _fName, _name];
            };
            private _myLocation = _location + [_ctrlTree tvAdd [_location, _string]];
            _ctrlTree tvSetPicture [_myLocation, _tex1];
            _ctrlTree tvSetValue [_myLocation, _id];
            _ctrlTree tvExpand _myLocation;

            {
                [_x, _myLocation] call fn_processTreeEntry2;
            } forEach _children;
        };
    };

    [_rootEntry, []] call fn_processTreeEntry2;

};
