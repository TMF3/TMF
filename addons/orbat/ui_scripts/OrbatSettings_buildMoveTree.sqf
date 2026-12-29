#include "\x\tmf\addons\orbat\script_component.hpp"
TRACE_1("OrbatSettings buildMoveTree",_params);
// Fills the tree where the new parent of OrbatSettings_moveItems is picked, filtered by OrbatSettings_moveSearch
with uiNamespace do {
    // An entry can't become its own child, so hide the moved entries and their children
    private _excludedIds = (uiNamespace getVariable ["OrbatSettings_moveItems", []]) select {_x isEqualType 0};
    private _ctrlTree = OrbatSettings_ctrlGroup controlsGroupCtrl 108;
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

    // Node: [parent node index or -1, text, picture, ID]. A parent always comes before its children.
    private _nodes = [];
    private _fnc_addEntry = {
        params ["_entry", "_parent"];
        if (count _entry == 0) exitWith {};
        _entry params ["_data", "_children"];
        _data params ["_id", "_name", "_tex1", "", ["_fName", ""]];
        if (_id in _excludedIds) exitWith {};

        private _string = [_fName, "(unnamed)"] select (_fName == "");
        if (_name != "" && {_name != _fName}) then {
            _string = format ["%1  [%2]", _string, _name];
        };
        private _index = _nodes pushBack [_parent, _string, _tex1, _id];
        { [_x, _index] call _fnc_addEntry; } forEach _children;
    };
    [_rootEntry, -1] call _fnc_addEntry;

    // Same search as the main tree: a match shows its children, and parents show when a child matches
    private _filter = toLower trim OrbatSettings_moveSearch;
    private _visible = [];
    {
        _x params ["_parent", "_text"];
        _visible pushBack (_filter == "" || {(toLower _text) find _filter != -1} || {_parent != -1 && {_visible select _parent}});
    } forEach _nodes;
    for "_i" from (count _nodes - 1) to 0 step -1 do {
        private _parent = (_nodes select _i) select 0;
        if (_visible select _i && {_parent != -1}) then { _visible set [_parent, true]; };
    };

    private _nodePaths = [];
    {
        _x params ["_parent", "_text", "_picture", "_id"];
        private _path = [];
        if (_visible select _forEachIndex) then {
            private _parentPath = [_nodePaths select _parent, []] select (_parent == -1);
            _path = _parentPath + [_ctrlTree tvAdd [_parentPath, _text]];
            _ctrlTree tvSetPicture [_path, _picture];
            _ctrlTree tvSetValue [_path, _id];
            _ctrlTree tvExpand _path;
        };
        _nodePaths pushBack _path;
    } forEach _nodes;
};
