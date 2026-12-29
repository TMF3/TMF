#include "\x\tmf\addons\acre2\script_component.hpp"
/* ----------------------------------------------------------------------------
Function: TMF_acre2_fnc_testNets

Description:
    Checks if players have no radio nets assigned to them.
    Used with TMF Autotest.

Returns:
    Warning array [Array of Warnings]

Author:
    Freddo
---------------------------------------------------------------------------- */

private _warnings = [];

if (getMissionConfigValue ["TMF_AcreNetworkEnabled",false]) then {
    LOG("Running Autotest on Radio Networks");
    private _playerUnits = playableUnits + [player];
    UNIQUE(_playerUnits);

    {
        TRACE_1("Autotest checking Radio Networks",_x);
        if (([_x] call FUNC(unitToPreset)) == -1) then {
            WARNING_1("No Radio Nets assigned for %1",_x);
            _warnings pushBack [0,format ["%1 is in no radio network and gets no channels. Assign one in the Eden TMF menu > TMF ACRE2 Settings.", _x]];
        };
    } forEach (_playerUnits select {!isNull _x});
    if (_warnings isEqualTo []) then {
        LOG("Radio Net Autotest finished");
        _warnings pushBack [-1,"ACRE2 radio network check done"];
    } else {
        WARNING_1("Radio Networks Autotest finished with warnings: %1",_warnings);
    };
};

_warnings
