#include "\x\tmf\addons\safeStart\script_component.hpp"
/* ----------------------------------------------------------------------------
Internal Function: TMF_safestart_fnc_showRefuseFire

Description:
    Shows a cross on the crosshair, and plays a click if enabled, when the player tries to fire during safestart.

Parameters:
    None

Returns:
    nil

Examples:
    (begin example)
        [] call TMF_safestart_fnc_showRefuseFire;
    (end)
---------------------------------------------------------------------------- */
5412 cutRsc [QGVAR(refusefire),"PLAIN"];

// The crosshair follows the weapon, not the middle of the screen
private _screenPos = [];
if (isNull objectParent player && {currentWeapon player isNotEqualTo ""}) then {
    private _aimPos = eyePos player vectorAdd ((player weaponDirection currentWeapon player) vectorMultiply 100);
    _screenPos = worldToScreen ASLToAGL _aimPos;
};

private _cross = (uiNamespace getVariable [QGVAR(refusefire), displayNull]) displayCtrl 101;
if (_screenPos isNotEqualTo []) then {
    ctrlPosition _cross params ["", "", "_width", "_height"];
    _cross ctrlSetPosition [(_screenPos select 0) - _width / 2, (_screenPos select 1) - _height / 2];
    _cross ctrlCommit 0;
};

if (GVAR(triggerSound)) then {
    playSound3D ["a3\sounds_f\weapons\Other\dry9.wss", player];
};

nil
