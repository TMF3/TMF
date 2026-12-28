
#include "\x\tmf\addons\orbat\script_component.hpp"
{
    _x params ["", "_attribute"];
    _y params ["_entity", "_value"];
    if ((_entity get3DENAttribute _attribute) isNotEqualTo [_value]) then {
        _entity set3DENAttribute [_attribute, _value];
    };
} forEach (uiNamespace getVariable ["OrbatSettings_drafts", createHashMap]);
uiNamespace setVariable ["OrbatSettings_drafts", createHashMap];
private _array = +(uiNamespace getVariable "OrbatSettings_Array");
if (count _array > 0) then {
    if ((((_array) select 0) select 0) isEqualType east) then {
        {
            _x set [0,(_x select 0) call EFUNC(common,sideToNum)];
        } forEach _array;
    };
};
TRACE_2("OrbatSettings attrSave",_params,_array);
str _array
