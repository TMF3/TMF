#include "\x\tmf\addons\AI\script_component.hpp"
/*
 * Repairs, rearms and refuels the caller's vehicle. Runs from the Rearm action added by
 * tmf_ai_fnc_rearmInit, which passes the Rearm Area module as the action's argument.
 *
 * Stops as soon as the caller leaves the vehicle, the engine is started, the vehicle
 * leaves the area or is destroyed, and always clears the "rearming" flag when it ends.
 */
params ["", "_caller", "", "_logic"];
private _repairPerTick = 0.1;
private _fuelPerTick = 0.1;
private _ammoPerTick = 0.1;

if (_caller getVariable [QGVAR(rearming), false]) exitWith {
    hint "You are already rearming!";
};
private _vehicle = objectParent _caller;
if (isNull _vehicle) exitWith {
    hint "You have to be in the vehicle";
};

private _area = [getPos _logic] + (_logic getVariable ["objectArea", []]);
private _fnc_canContinue = {
    alive _vehicle
    && {objectParent _caller == _vehicle}
    && {!isEngineOn _vehicle}
    && {(getPos _vehicle) inArea _area}
};

_caller setVariable [QGVAR(rearming), true];

while {damage _vehicle > 0 && {call _fnc_canContinue}} do {
    _vehicle setDamage (0 max (damage _vehicle - _repairPerTick));
    hint "Repairing";
    sleep 1;
};

private _ammo = 0;
while {_ammo < 1 && {call _fnc_canContinue}} do {
    _ammo = 1 min (_ammo + _ammoPerTick);
    _vehicle setVehicleAmmoDef _ammo;
    hint "Rearming";
    sleep 1;
};

while {fuel _vehicle < 1 && {call _fnc_canContinue}} do {
    _vehicle setFuel (1 min (fuel _vehicle + _fuelPerTick));
    hint "Refueling";
    sleep 1;
};

if (alive _vehicle && {damage _vehicle == 0 && _ammo >= 1 && fuel _vehicle >= 1}) then {
    hint "Done!";
} else {
    hint "Rearm stopped. Stay in the vehicle, inside the area, with the engine off.";
};
_caller setVariable [QGVAR(rearming), false];
