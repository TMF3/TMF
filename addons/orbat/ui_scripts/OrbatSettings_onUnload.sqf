#include "\x\tmf\addons\orbat\script_component.hpp"
// Closed without saving, put the ORBAT parents back
{
    _x params ["_entity", "_parent"];
    if (((_entity get3DENAttribute "TMF_OrbatParent") param [0, -1]) isNotEqualTo _parent) then {
        _entity set3DENAttribute ["TMF_OrbatParent", _parent];
    };
} forEach (uiNamespace getVariable ["OrbatSettings_oldParents", []]);
uiNamespace setVariable ["OrbatSettings_oldParents", []];
