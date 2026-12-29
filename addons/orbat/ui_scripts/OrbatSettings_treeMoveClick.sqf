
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

    // A new search for each move
    OrbatSettings_moveSearch = "";
    (OrbatSettings_ctrlGroup controlsGroupCtrl 131) ctrlSetText "";
    [132, ""] call fn_updateSearchIcon;
    ["buildMoveTree"] call OrbatSettings_script;

};
