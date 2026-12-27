
#include "\x\tmf\addons\orbat\script_component.hpp"
#pragma hemtt ignore_variables ["_params"] // Defined by the calling code
TRACE_1("OrbatSettings orbatBinChanged",_params);
if ((_params select 1)==0)then { //side
    with uiNamespace do {
        OrbatSelection = OrbatSidesPresent select 0;
    };
} else {
    with uiNamespace do {
        OrbatSelection = OrbatFactionsPresent select 0;
    };
};
with uiNamespace do {

    OrbatSettings_Array = [    [OrbatSelection,[]]    ];

    //ERASE ATTRIBUTES
    {
        _x set3DENAttribute ["TMF_OrbatParent", -1];
        {
            _x set3DENAttribute ["TMF_OrbatParent", -1];
        } forEach (units _x);
    } forEach (cacheAllPlayerGroups);

    private _ctrlToggle = OrbatSettings_ctrlGroup controlsGroupCtrl 101;

    {(OrbatSettings_ctrlGroup controlsGroupCtrl _x) ctrlShow true;} forEach (MAIN_IDCS);
    {(OrbatSettings_ctrlGroup controlsGroupCtrl _x) ctrlShow false;} forEach (EDIT_IDCS);
    {(OrbatSettings_ctrlGroup controlsGroupCtrl _x) ctrlShow false;} forEach (MOVE_IDCS);
    private _string = "";
    if (OrbatSelection isEqualType east) then {
        _string = OrbatSelection call EFUNC(common,sideToString);
    };
    if (OrbatSelection isEqualType "") then {
        _string = getText (configFile >> "CfgFactionClasses" >> OrbatSelection >> "displayName");
    };

    _ctrlToggle ctrlSetText format["< %1 >", _string];
    ["refreshTree"] call OrbatSettings_script;
};
