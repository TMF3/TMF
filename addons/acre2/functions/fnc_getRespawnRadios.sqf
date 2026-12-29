#include "\x\tmf\addons\acre2\script_component.hpp"
/*
 * Name: TMF_acre2_fnc_getRespawnRadios
 *
 * Arguments:
 * 0: Side number of the respawned group <NUMBER>
 * 1: Faction of the respawned group <STRING>
 * 2: Array of [player, role], the first one leads the group <ARRAY>
 *
 * Return:
 * Array of [network index, channel indexes] for each player, [] if there are no rules for the side <ARRAY>
 *
 * Description:
 * Gives each player the radios that were common for everyone, their role and leaders at mission start. Radios without a
 * common channel, e.g. squad nets, get the same channel for the whole group. Players without any common radio get the
 * most common one of the network. Only works on the server.
 */
params ["_sideNum", "_faction", "_players"];

if (isNil QGVAR(respawnRadioRules)) exitWith {[]};

private _network = GVAR(respawnNetworks) getOrDefault [
    format ["%1_%2", _sideNum, toLower _faction],
    GVAR(respawnNetworks) getOrDefault [str _sideNum, -1]
];
if (_network == -1) exitWith {[]};

private _channels = (GVAR(networksWithRadioChannels) select _network) select 1;
(GVAR(respawnRadioRules) select _network) params ["_everyoneRule", "_leaderRule", "_roleRules", "_mostCommon"];

// Channels the players had before, and channels in use by the players that are alive
private _oldChannels = [];
{
    _x params ["_unit"];
    (_unit getVariable [QGVAR(channels), (_unit getVariable [QEGVAR(spectator,unitData), []]) param [8, []]]) params [["_oldNetwork", -1], ["_indexes", []]];
    if (_oldNetwork == _network) then {
        _oldChannels append _indexes;
    };
} forEach _players;

private _usedChannels = [];
private _respawning = _players apply {_x select 0};
{
    (_x getVariable [QGVAR(channels), []]) params [["_usedNetwork", -1], ["_indexes", []]];
    if (_usedNetwork == _network) then {
        _usedChannels append _indexes;
    };
} forEach ((allPlayers - _respawning) select {alive _x});

// The channel most of the players had comes first, then the ones with the fewest users
private _order = [];
{
    private _index = _forEachIndex;
    _order pushBack [-({_x == _index} count _oldChannels), {_x == _index} count _usedChannels, _index];
} forEach _channels;
_order sort true;
_order = _order apply {_x select 2};

private _return = [];
{
    _x params ["", "_role"];
    private _rules = [_everyoneRule, _roleRules getOrDefault [toLower _role, [createHashMap, []]]];
    if (_forEachIndex == 0) then {
        _rules pushBack _leaderRule;
    };

    private _amounts = createHashMap;
    private _indexes = [];
    {
        _x params ["_ruleAmounts", "_common"];
        {
            _amounts set [_x, _y max (_amounts getOrDefault [_x, 0])];
        } forEach _ruleAmounts;
        {_indexes pushBackUnique _x} forEach _common;
    } forEach _rules;

    if (count _amounts == 0 && {_indexes isEqualTo []} && {_mostCommon != ""}) then {
        _amounts set [_mostCommon, 1];
    };

    // Fill up the radios that have no common channel
    {
        private _radio = _x;
        private _missing = _y - ({((_channels select _x) select 2) == _radio} count _indexes);
        {
            if (_missing <= 0) exitWith {};
            if (((_channels select _x) select 2) == _radio && {!(_x in _indexes)}) then {
                _indexes pushBack _x;
                _missing = _missing - 1;
            };
        } forEach _order;
    } forEach _amounts;

    _return pushBack [_network, _indexes];
} forEach _players;

_return
