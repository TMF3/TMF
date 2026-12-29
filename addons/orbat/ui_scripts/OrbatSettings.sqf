#include "\x\tmf\addons\orbat\script_component.hpp"

params ["_mode",["_params",[]]];

//idcs for various controls, as to hide/show them as needed.
#define MAIN_IDCS [101,102,104,105,106,107,124,125,126,127,128,129,130]
#define EDIT_IDCS [109,110,111,112,113,114,115,116,117,118,119,122,123]
#define MOVE_IDCS [120,108,121,131,132]

/*
TODO
- Dump vars with on unload var from UI Namespace?
*/

fn_findNextFreeId = {
    private _usedIDs = [];

    //private _duplicateIDs = [];
    fn_nextHelper = {
        params["_data","_children"];

        _data params ["_id"];
        if (_usedIDs pushBackUnique _id == -1) then {
            //TODO (FUTURE) - cleanup broke IDs.
            //_data set [0,-1];
            //_duplicateIDs pushBack _id;
        };

        {
            _x call fn_nextHelper;
        } forEach _children;

    };

    {
        _x params ["","_root"];
        if (_root isNotEqualTo []) then { // Empty right after switching between side and faction
            _root call fn_nextHelper;
        };
    } forEach OrbatSettings_Array;

    if (_usedIDs isEqualTo []) exitWith {0};
    _usedIDs sort false;
    //Return last ID + 1. Alternatively go conservatively and re-use?
    (_usedIDs select 0)+1

};

// Changes to groups and units are kept in OrbatSettings_drafts and only written to the mission by attributeSave, so Cancel
// has nothing to undo. Same return value as get3DENAttribute.
fn_getDraft = {
    params ["_entity", "_attribute"];
    private _draft = (uiNamespace getVariable "OrbatSettings_drafts") get [get3DENEntityID _entity, _attribute];
    if (isNil "_draft") exitWith {_entity get3DENAttribute _attribute};
    [_draft select 1]
};

fn_setDraft = {
    params ["_entity", "_attribute", "_value"];
    (uiNamespace getVariable "OrbatSettings_drafts") set [[get3DENEntityID _entity, _attribute], [_entity, _value]];
};

// Fills the side/faction dropdown with the bins of the current mode and selects OrbatSelection
fn_fillBinCombo = {
    private _ctrlCombo = OrbatSettings_ctrlGroup controlsGroupCtrl 101;
    OrbatSettings_fillingCombo = true; // lbSetCurSel fires LBSelChanged
    lbClear _ctrlCombo;
    private _bins = +([OrbatFactionsPresent, OrbatSidesPresent] select (OrbatSelection isEqualType east));
    _bins pushBackUnique OrbatSelection;
    {
        private _index = -1;
        if (_x isEqualType east) then {
            _index = _ctrlCombo lbAdd (_x call EFUNC(common,sideToString));
        } else {
            private _config = configFile >> "CfgFactionClasses" >> _x;
            _index = _ctrlCombo lbAdd getText (_config >> "displayName");
            _ctrlCombo lbSetPicture [_index, getText (_config >> "icon")];
        };
        if (_x isEqualTo OrbatSelection) then { _ctrlCombo lbSetCurSel _index; };
    } forEach _bins;
    OrbatSettings_comboBins = _bins;
    OrbatSettings_fillingCombo = false;
};

// The button next to a search box shows a magnifier while the box is empty, and clears it once there is text
fn_updateSearchIcon = {
    params ["_idcButton", "_text"];
    private _empty = trim _text == "";
    private _ctrlButton = OrbatSettings_ctrlGroup controlsGroupCtrl _idcButton;
    _ctrlButton ctrlSetText (["\a3\3DEN\Data\Displays\Display3DEN\search_end_ca.paa", "\a3\3DEN\Data\Displays\Display3DEN\search_start_ca.paa"] select _empty);
    _ctrlButton ctrlSetTooltip (["Clear the search", "Type in the box to search"] select _empty);
};

switch _mode do {
    case "onLoad": {
       #include "OrbatSettings_onLoad.sqf"
    };
    case "refreshTree": {
       #include "OrbatSettings_refreshTree.sqf"
    };
    case "orbatComboChanged": {
       #include "OrbatSettings_orbatComboChanged.sqf"
    };
    case "treeDelClick": {
       #include "OrbatSettings_treeDelClick.sqf"
    };
    case "treeAddClick": {
       #include "OrbatSettings_treeAddClick.sqf"
    };
    case "treeEditClick": {
       #include "OrbatSettings_treeEditClick.sqf"
    };
    case "editOrbatEntryClickCancel": {
       #include "OrbatSettings_editOrbatEntryClickCancel.sqf"
    };
    case "editOrbatEntryClickOkay":{
       #include "OrbatSettings_editOrbatEntryClickOkay.sqf"
    };
    case "buildMoveTree": {
       #include "OrbatSettings_buildMoveTree.sqf"
    };
    // Search boxes, see refreshTree and buildMoveTree
    case "searchChanged": {
        _params params ["", "_text"];
        with uiNamespace do {
            if (_text isEqualTo OrbatSettings_search) exitWith {};
            OrbatSettings_search = _text;
            [130, _text] call fn_updateSearchIcon;
            ["refreshTree"] call OrbatSettings_script;
        };
    };
    case "searchClear": {
        with uiNamespace do {
            (OrbatSettings_ctrlGroup controlsGroupCtrl 129) ctrlSetText "";
            ctrlSetFocus (OrbatSettings_ctrlGroup controlsGroupCtrl 129);
            OrbatSettings_search = "";
            [130, ""] call fn_updateSearchIcon;
            ["refreshTree"] call OrbatSettings_script;
        };
    };
    case "moveSearchChanged": {
        _params params ["", "_text"];
        with uiNamespace do {
            if (_text isEqualTo OrbatSettings_moveSearch) exitWith {};
            OrbatSettings_moveSearch = _text;
            [132, _text] call fn_updateSearchIcon;
            ["buildMoveTree"] call OrbatSettings_script;
        };
    };
    case "moveSearchClear": {
        with uiNamespace do {
            (OrbatSettings_ctrlGroup controlsGroupCtrl 131) ctrlSetText "";
            ctrlSetFocus (OrbatSettings_ctrlGroup controlsGroupCtrl 131);
            OrbatSettings_moveSearch = "";
            [132, ""] call fn_updateSearchIcon;
            ["buildMoveTree"] call OrbatSettings_script;
        };
    };
    case "treeMoveClick": {
       #include "OrbatSettings_treeMoveClick.sqf"
    };
    case "moveTreeDoubleClick": {
       #include "OrbatSettings_moveTreeDoubleClick.sqf"
    };
    case "attributeSave": {
       #include "OrbatSettings_attributeSave.sqf"
    };
    case "attributeLoad": {
       #include "OrbatSettings_attributeLoad.sqf"
    };
    case "orbatBinChanged": {
       #include "OrbatSettings_orbatBinChanged.sqf"
    };
    case "orbatBinSwitch": {
       #include "OrbatSettings_orbatBinSwitch.sqf"
    };
    case "moveUp";
    case "moveDown";
    case "moveBottom";
    case "moveTop": {
       #include "OrbatSettings_move.sqf"
    };
};
