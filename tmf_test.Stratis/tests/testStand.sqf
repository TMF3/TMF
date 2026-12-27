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

["Show the radio frequencies of all players", {
    [[clientOwner], {
        params ["_owner"];
        if (!hasInterface) exitWith {};
        private _names = ["CSAT", "NATO"]; // Network 1 and 2
        private _lines = ([] call acre_api_fnc_getCurrentRadioList) apply {
            private _radio = _x;
            private _type = [_radio] call acre_api_fnc_getBaseRadio;
            private _channel = [_radio] call acre_api_fnc_getRadioChannel;
            private _data = [_radio, "getCurrentChannelData"] call acre_sys_data_fnc_dataEvent;
            private _frequency = if (_data isEqualType createHashMap) then {_data get "frequencytx"} else {_data getVariable ["frequencyTX", 0]};
            private _network = _names select {
                private _preset = format ["tmf_preset%1", _names find _x];
                abs (([_type, _preset, _channel, "frequencyTX"] call acre_api_fnc_getPresetChannelField) - _frequency) < 0.001
            };
            format ["%1: %2 channel %3, %4 MHz, network %5", name player, _radio, _channel, _frequency toFixed 3, _network]
        };
        if (_lines isEqualTo []) then { _lines = [format ["%1: no radios", name player]]; };
        diag_log text format ["TMF TEST RADIOS %1", _lines];
        { _x remoteExecCall ["systemChat", _owner]; } forEach _lines;
    }] remoteExec ["call", 0];
}] call _fnc_add;

["Kill me (spectator and respawn)", { player setDamage 1; }] call _fnc_add;

{
    _x params ["_name", "_position"];
    [format ["Go to %1", _name], { player setPosATL (_this select 3); }, _position] call _fnc_add;
} forEach [
    ["the garrisoned town", [2950, 5870, 0]],
    ["the T wave spawner", [1660, 5140, 0]]
];
