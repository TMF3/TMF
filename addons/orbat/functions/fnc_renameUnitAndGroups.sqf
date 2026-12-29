#include "\x\tmf\addons\orbat\script_component.hpp"
/*
 * Replaces text in every group callsign and unit role description, as one undo step in Eden.
 * Called by the Find & Replace window of the ORBAT settings (tmf_orbat_renamer).
 *
 * Arguments:
 * 0: Text to find <STRING>
 * 1: Text to put in its place <STRING>
 */
params [["_toReplace", "", [""]], ["_replaceWith", "", [""]]];
if (_toReplace isEqualTo "") exitWith {};

collect3DENHistory {
    {
        (_x get3DENAttribute "groupid") params ["_groupid"];
        private _str = [_groupid, _toReplace, _replaceWith] call CBA_fnc_replace;
        if (_str isNotEqualTo _groupid) then { _x set3DENAttribute ["groupid", _str]; };

        {
            (_x get3DENAttribute "description") params ["_description"];
            private _str = [_description, _toReplace, _replaceWith] call CBA_fnc_replace;
            if (_str isNotEqualTo _description) then { _x set3DENAttribute ["description", _str]; };
        } forEach (units _x);
    } forEach allGroups;
};

// Show the new names in the ORBAT tree
if (!isNull (uiNamespace getVariable ["OrbatSettings_ctrlGroup", controlNull])) then {
    with uiNamespace do {
        ["refreshTree"] call OrbatSettings_script;
    };
};
