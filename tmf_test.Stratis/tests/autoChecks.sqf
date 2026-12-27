/*
 * Runs on the server when the mission starts, takes about 75 seconds.
 * Results go to the log ("TMF TEST"), to chat, and to the "Show automatic check results" action on the test stand.
 */
TMFTest_results = [];

private _fnc_report = {
    params ["_status", "_name", ["_detail", ""]];
    private _line = format ["TMF TEST %1: %2 (%3)", _status, _name, _detail];
    TMFTest_results pushBack _line;
    publicVariable "TMFTest_results";
    diag_log text _line;
    _line remoteExecCall ["systemChat", -2];
    if (hasInterface) then { systemChat _line; };
};
private _fnc_check = {
    params ["_name", "_passed", ["_detail", ""]];
    [["FAIL", "PASS"] select _passed, _name, _detail] call _fnc_report;
};

sleep 5;

// Version
private _version = getArray (configFile >> "CfgPatches" >> "tmf_main" >> "versionAr");
["Version has a build date", count _version == 4 && {(_version param [3, 0]) > 0}, _version] call _fnc_check;

// Safestart: the module runs for 60 seconds
["Safestart is running", call tmf_safestart_fnc_isActive, format ["%1 s left", call tmf_safestart_fnc_timeRemaining]] call _fnc_check;

// Garrison: 10 units from two sides in an independent group
private _garrison = testGarrison getVariable ["spawned_units", []];
["Garrison spawned", count _garrison == 10, format ["%1 of 10 units", count _garrison]] call _fnc_check;
private _wrong = _garrison select {side _x != independent};
["Garrison units are on their group's side", _garrison isNotEqualTo [] && _wrong isEqualTo [], format ["%1 wrong", count _wrong]] call _fnc_check;

// Ambient vehicles. Counts deleted ones too, the module removes vehicles that get launched when they spawn
private _ambient = testAmbient getVariable ["TMF_modules_spawnedVehicles", []];
["Ambient vehicles spawned", count _ambient == 10, format ["%1 vehicles, 10 wanted, %2 left", count _ambient, {alive _x} count _ambient]] call _fnc_check;

// Waves. The handler runs on the machine that spawns the wave (server or headless client)
{
    missionNamespace setVariable [_x, [], true];
} forEach ["TMFTest_wave_server", "TMFTest_wave_hc"];
testWave_auto setVariable ["TMFTest_key", "TMFTest_wave_server", true];
testWave_autoHC setVariable ["TMFTest_key", "TMFTest_wave_hc", true];

private _handler = {
    params ["", "_groups", "_units", "_vehicles", "", "_logic"];
    private _key = _logic getVariable ["TMFTest_key", ""];
    private _waves = missionNamespace getVariable [_key, []];
    _waves pushBack [
        {alive _x} count _units,
        {side _x != independent || {side _x != side group _x}} count _units,
        {isNull driver _x} count _vehicles,
        {!(typeOf leader _x in ["O_Soldier_SL_F", "O_helipilot_F"])} count _groups,
        {count waypoints _x > 1} count _groups,
        clientOwner
    ];
    missionNamespace setVariable [_key, _waves, true];

    // Waves spawn in the same place, clear it so the next one isn't hurt
    deleteVehicle _units;
    deleteVehicle _vehicles;
};
{
    [_x, _handler, true] call tmf_ai_fnc_addWaveHandler;
} forEach [testWave_auto, testWave_autoHC];

// Admin Eye draws the units and vehicles of a spawner from this data: type, position and direction
private _drawData = (testWave_T getVariable ["tmf_ai_waveAdminData", []]) + (testWave_THC getVariable ["tmf_ai_waveAdminData", []]);
["Admin Eye can draw the waves", _drawData isNotEqualTo [] && {_drawData findIf {!(_x isEqualTypeArray ["", [], 0])} == -1}, format ["%1 units and vehicles", count _drawData]] call _fnc_check;

private _spawners = [["Server", testWave_auto, "TMFTest_wave_server", 8]];
if (isNil "HC1" || {local HC1}) then {
    ["SKIP", "Headless client waves", "no headless client in slot HC1"] call _fnc_report;
} else {
    _spawners pushBack ["Headless client", testWave_autoHC, "TMFTest_wave_hc", 6];
};

// Wave 1 comes from the trigger, wave 2 from pressing T twice, wave 3 from the timer (10 s after wave 2)
TMFTest_startWaves = true;
private _fnc_count = { count (missionNamespace getVariable [_this, []]) };
private _timeout = time + 15;
waitUntil { sleep 0.2; time > _timeout || {_spawners findIf {(_x select 2) call _fnc_count == 0} == -1} };
{
    _x params ["_name", "", "_key"];
    [format ["%1 wave 1 spawns from the trigger", _name], _key call _fnc_count == 1, format ["%1 waves", _key call _fnc_count]] call _fnc_check;
} forEach _spawners;

sleep 5;
// Press T twice with half a second in between, like a player would
for "_i" from 1 to 2 do {
    {
        private _logic = _x select 1;
        // Same call as the T key in Admin Eye (adminEye_onKeyPress)
        [_logic, true] remoteExecCall ["tmf_ai_fnc_spawnWave", _logic getVariable ["tmf_ai_waveOwner", _logic]];
    } forEach _spawners;
    sleep 0.5;
};
sleep 2; // Before the timer of the wave that was waiting
{
    _x params ["_name", "", "_key"];
    [format ["%1 T spawns a wave right away", _name], _key call _fnc_count == 2, format ["%1 waves, 2 wanted", _key call _fnc_count]] call _fnc_check;
} forEach _spawners;

sleep 5; // Past the timer of the wave that was waiting, before the timer of the next one
{
    _x params ["_name", "", "_key"];
    [format ["%1 double T gives one wave and replaces the waiting one", _name], _key call _fnc_count == 2, format ["%1 waves, 2 wanted", _key call _fnc_count]] call _fnc_check;
} forEach _spawners;

sleep 15;
{
    _x params ["_name", "_logic", "_key", "_unitCount"];
    private _waves = missionNamespace getVariable [_key, []];
    [format ["%1 wave timer gives the last wave", _name], count _waves == 3 && isNull _logic, format ["%1 waves, 3 wanted", count _waves]] call _fnc_check;
    [format ["%1 waves have all units", _name], _waves isNotEqualTo [] && {_waves findIf {(_x select 0) != _unitCount} == -1}, format ["%1 units each, %2 wanted", _waves apply {_x select 0}, _unitCount]] call _fnc_check;
    [format ["%1 wave units are on their group's side", _name], _waves isNotEqualTo [] && {_waves findIf {(_x select 1) != 0} == -1}, format ["%1 wrong", _waves apply {_x select 1}]] call _fnc_check;
    [format ["%1 wave vehicles have a driver", _name], _waves isNotEqualTo [] && {_waves findIf {(_x select 2) != 0} == -1}, format ["%1 empty", _waves apply {_x select 2}]] call _fnc_check;
    [format ["%1 wave groups keep their leader", _name], _waves isNotEqualTo [] && {_waves findIf {(_x select 3) != 0} == -1}, format ["%1 wrong", _waves apply {_x select 3}]] call _fnc_check;
    [format ["%1 waves keep their waypoint", _name], _waves isNotEqualTo [] && {_waves findIf {(_x select 4) != 1} == -1}, format ["%1 groups with one, 1 wanted", _waves apply {_x select 4}]] call _fnc_check;
    private _machine = [2, owner (missionNamespace getVariable ["HC1", objNull])] select (_name == "Headless client");
    [format ["%1 waves were spawned by the right machine", _name], _waves isNotEqualTo [] && {_waves findIf {(_x select 5) != _machine} == -1}, format ["machine %1, %2 wanted", _waves apply {_x select 5}, _machine]] call _fnc_check;
} forEach _spawners;

// Safestart ends by itself
waitUntil { sleep 1; CBA_missionTime > 70 };
["Safestart ended by itself", !(call tmf_safestart_fnc_isActive), format ["%1 s after start", round CBA_missionTime]] call _fnc_check;

private _failed = {"TMF TEST FAIL" in _x} count TMFTest_results;
["DONE", "Automatic checks", format ["%1 failed", _failed]] call _fnc_report;
