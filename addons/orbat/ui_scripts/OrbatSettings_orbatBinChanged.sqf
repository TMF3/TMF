#include "\x\tmf\addons\orbat\script_component.hpp"
#pragma hemtt ignore_variables ["_params"] // Defined by the calling code
TRACE_1("OrbatSettings orbatBinChanged",_params);
// Asks before switching between side and faction, orbatBinSwitch does the work
_params params ["_ctrlBin", "_index"];
private _toSides = _index == 0;
private _isSides = (uiNamespace getVariable "OrbatSelection") isEqualType east;
if (_toSides isEqualTo _isSides) exitWith {};

// Show the current choice until the switch is confirmed, the message can also be closed with Escape
_ctrlBin lbSetCurSel (parseNumber !_isSides);

private _text = [
    "Split the ORBAT by faction instead of side?<br/><br/>Each faction gets a copy of the hierarchy of its side, with its own groups in it.",
    "Split the ORBAT by side instead of faction?<br/><br/>Each side gets the hierarchy of its factions. If a side has several factions, each one keeps its own branch."
] select _toSides;
uiNamespace setVariable ["OrbatSettings_switch", [ctrlParentControlsGroup _ctrlBin, _toSides]];
[
    _text + "<br/><br/>Check the hierarchy afterwards. The mission does not change until you press OK in the ORBAT settings, and Cancel there undoes the switch.",
    "Switch ORBAT hierarchy",
    ["Switch", {["orbatBinSwitch", uiNamespace getVariable "OrbatSettings_switch"] call (uiNamespace getVariable "OrbatSettings_script");}],
    ["Cancel", {}],
    "",
    ctrlParent _ctrlBin
] call BIS_fnc_3DENShowMessage;
