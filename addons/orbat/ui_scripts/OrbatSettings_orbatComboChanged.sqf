#include "\x\tmf\addons\orbat\script_component.hpp"
#pragma hemtt ignore_variables ["_params"] // Defined by the calling code
TRACE_1("OrbatSettings orbatComboChanged",_params);
// Shows the ORBAT of the side or faction picked in the dropdown, see fn_fillBinCombo
if (uiNamespace getVariable ["OrbatSettings_fillingCombo", false]) exitWith {};
_params params ["", "_index"];
with uiNamespace do {
    private _bin = OrbatSettings_comboBins param [_index];
    if (isNil "_bin" || {_bin isEqualTo OrbatSelection}) exitWith {};
    OrbatSelection = _bin;
    ["refreshTree"] call OrbatSettings_script;
};
