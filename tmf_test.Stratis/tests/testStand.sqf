// Shortcuts on the info stand at the start position, runs on every player
waitUntil { !isNull player && !isNull testStand };

private _fnc_add = {
    params ["_title", "_code", ["_arguments", []]];
    testStand addAction [_title, _code, _arguments, 1.5, true, true, "", "true", 6];
};

["<t color='#ffcc00'>Show automatic check results</t>", {
    hintC (missionNamespace getVariable ["TMFTest_results", ["The automatic checks have not started yet"]]);
}] call _fnc_add;

["Start a 60 second safe start", {
    [CBA_missionTime + 60, true] call tmf_safestart_fnc_set;
}] call _fnc_add;

["Injure all players", {
    {
        [_x, 0.6] remoteExecCall ["setDamage", _x];
    } forEach (allPlayers select {alive _x && _x isKindOf "CAManBase"});
}] call _fnc_add;

["Kill me (spectator and respawn)", { player setDamage 1; }] call _fnc_add;

{
    _x params ["_name", "_position"];
    [format ["Go to %1", _name], { player setPosATL (_this select 3); }, _position] call _fnc_add;
} forEach [
    ["the garrisoned town", [2950, 5870, 0]],
    ["the T wave spawner", [1660, 5140, 0]]
];
