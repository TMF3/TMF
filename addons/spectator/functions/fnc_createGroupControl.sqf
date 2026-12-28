#include "\x\tmf\addons\spectator\script_component.hpp"
params ["_grp"];
disableSerialization;

private _control = (uiNamespace getVariable [QGVAR(display),displayNull]) ctrlCreate [QGVAR(GroupTag), -1];
_control ctrlShow false;

[_grp, _control] call FUNC(updateGroupControl);
[_control,"",[],true] call FUNC(controlSetText);
_grp setVariable [QGVAR(tagControl), [_control]];
_control setVariable [QGVAR(attached),_grp];
GVAR(controls) pushBack _control;
