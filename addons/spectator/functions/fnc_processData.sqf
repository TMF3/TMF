#include "\x\tmf\addons\spectator\script_component.hpp"

[] call FUNC(handleUnitList);
{
    [_x] call FUNC(updateGroupCache);
    private _control = _x getVariable [QGVAR(tagControl), [controlNull]] select 0;
    if (!isNull _control) then {
        [_x, _control] call FUNC(updateGroupControl);
    };
} forEach allGroups;

GVAR(vehicles) = GVAR(vehicles) select {!isNull _x};
