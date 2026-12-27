// Everyone is friendly, so the mixed waves and garrison don't shoot the tester
{
    _x params ["_a", "_b"];
    _a setFriend [_b, 1];
    _b setFriend [_a, 1];
} forEach [[west, east], [west, independent], [east, independent]];

testRearmVehicle setVehicleAmmo 0.2;

[] execVM "tests\autoChecks.sqf";
