
#include "\x\tmf\addons\orbat\script_component.hpp"
TRACE_1("OrbatSettings treeDelClick",_params);
with uiNamespace do {
    private _ctrlTree = OrbatSettings_ctrlGroup controlsGroupCtrl 102;
    private _treeSel = tvCurSel _ctrlTree;

    if (_treeSel isEqualTo []) exitWith {};
    private _value =  OrbatTree_Data select (_ctrlTree tvValue _treeSel);

    if (_value isEqualType 0) then {
        //find it.
        private _idx = -1;
        {
            if ((_x select 0) isEqualTo OrbatSelection) exitWith { _idx = _forEachIndex;};
        } forEach OrbatSettings_Array;
        private _entry = (OrbatSettings_Array select _idx) select 1;

        fn_delEntryHelper = {
            params["_entry", "_value"];
            private _children = _entry select 1;
            {
                _x params ["_data","_entryChildren"];

                if ((_data select 0) == _value) exitWith {
                    _children append _entryChildren;
                    _children deleteAt _forEachIndex;
                };
                [_x, _value] call fn_delEntryHelper;
            } forEach _children;
        };
        [_entry, _value] call fn_delEntryHelper;

        //Ensure all attributes and purged from groups/units with the attribute.
        {
            private _attrValue = ([_x, "TMF_OrbatParent"] call fn_getDraft) select 0;
            if (_attrValue == _value) then { [_x, "TMF_OrbatParent", -1] call fn_setDraft; };
            {
                private _attrValue = ([_x, "TMF_OrbatParent"] call fn_getDraft) select 0;
                if (_attrValue == _value) then { [_x, "TMF_OrbatParent", -1] call fn_setDraft; }
            } forEach (units _x);
        } forEach (cacheAllPlayerGroups);
    };

    ["refreshTree"] call OrbatSettings_script;
};
