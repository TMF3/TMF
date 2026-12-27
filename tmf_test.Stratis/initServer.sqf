// Everyone is friendly, so the mixed waves and garrison don't shoot the tester
{
    _x params ["_a", "_b"];
    _a setFriend [_b, 1];
    _b setFriend [_a, 1];
} forEach [[west, east], [west, independent], [east, independent]];

// tools/test_server.ps1 waits for this before it starts the next player
addMissionEventHandler ["EachFrame", {
    private _count = count (allPlayers - entities "HeadlessClient_F");
    if (_count > (missionNamespace getVariable ["TMFTest_players", 0])) then {
        TMFTest_players = _count;
        diag_log text format ["TMF TEST PLAYER %1", _count];
    };
}];

testRearmVehicle setVehicleAmmo 0.2;

[] execVM "tests\autoChecks.sqf";
