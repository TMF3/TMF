
#include "\x\tmf\addons\orbat\script_component.hpp"
TRACE_1("OrbatSettings moveTreeDoubleClick",_params);
with uiNamespace do {
    private _ctrlMoveTree = OrbatSettings_ctrlGroup controlsGroupCtrl 108;
    if (tvCurSel _ctrlMoveTree isEqualTo []) exitWith {}; // No new parent, the entries would be lost
    private _parentId = _ctrlMoveTree tvValue (tvCurSel _ctrlMoveTree);

    private _idx = OrbatSettings_Array findIf {(_x select 0) isEqualTo OrbatSelection};
    if (_idx == -1) then {
        _idx = OrbatSettings_Array pushBack [OrbatSelection,[]];
    };
    private _rootEntry = (OrbatSettings_Array select _idx) select 1;

    // Returns the entry with the ID, or [] if there is none
    private _fnc_findEntry = {
        params ["_entry", "_id"];
        if (((_entry select 0) select 0) == _id) exitWith {_entry};
        private _found = [];
        {
            _found = [_x, _id] call _fnc_findEntry;
            if (_found isNotEqualTo []) exitWith {};
        } forEach (_entry select 1);
        _found
    };
    // Removes the entry with the ID from its parent and returns it, or [] if there is none
    private _fnc_takeEntry = {
        params ["_entry", "_id"];
        private _children = _entry select 1;
        private _index = _children findIf {((_x select 0) select 0) == _id};
        if (_index != -1) exitWith {_children deleteAt _index};
        private _found = [];
        {
            _found = [_x, _id] call _fnc_takeEntry;
            if (_found isNotEqualTo []) exitWith {};
        } forEach _children;
        _found
    };

    private _newParent = [_rootEntry, _parentId] call _fnc_findEntry;
    {
        private _item = _x;
        if (_item isEqualType 0) then {
            // The move tree doesn't show the moved entries and their children, so the new parent is never one of them
            private _moved = [_rootEntry, _item] call _fnc_takeEntry;
            if (_moved isNotEqualTo [] && {_newParent isNotEqualTo []}) then {
                (_newParent select 1) pushBack _moved;
            };
        } else {
            [_item, "TMF_OrbatParent", _parentId] call fn_setDraft;
        };
    } forEach (uiNamespace getVariable ["OrbatSettings_moveItems", []]);
    OrbatSettings_moveItems = nil;

    {(OrbatSettings_ctrlGroup controlsGroupCtrl _x) ctrlShow true;} forEach (MAIN_IDCS);
    {(OrbatSettings_ctrlGroup controlsGroupCtrl _x) ctrlShow false;} forEach (EDIT_IDCS);
    {(OrbatSettings_ctrlGroup controlsGroupCtrl _x) ctrlShow false;} forEach (MOVE_IDCS);
    ["refreshTree"] call OrbatSettings_script;
};
