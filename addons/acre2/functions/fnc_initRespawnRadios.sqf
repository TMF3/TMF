#include "\x\tmf\addons\acre2\script_component.hpp"
/*
 * Name: TMF_acre2_fnc_initRespawnRadios
 *
 * Arguments:
 * None
 *
 * Return:
 * None
 *
 * Description:
 * Works out which radios are common in each network, so respawned players can get the same ones. Run on the server at
 * mission start, while the units still have their groups. See TMF_acre2_fnc_getRespawnRadios for the use of the rules.
 *
 * TMF_acre2_respawnRadioRules has an entry for each network:
 * [rule for everyone, rule for leaders, hashmap of role -> rule, class of the most common radio or ""]
 * A rule is [hashmap of radio class -> amount, indexes of the channels that are common]
 * TMF_acre2_respawnNetworks is a hashmap of "side" and "side_faction" -> index of the most common network
 */

#define COMMON_SHARE 0.75 // Part of the units that need to have a radio or channel to make it common

private _fnc_getRule = {
    params ["_channels", "_unitChannels"]; // Channels of the network, channel indexes of each unit
    private _amounts = createHashMap;
    private _common = [];
    private _needed = ceil (COMMON_SHARE * count _unitChannels);
    if (_needed == 0) exitWith {[_amounts, _common]};

    {
        private _radio = _x;
        private _unitAmounts = _unitChannels apply {
            {((_channels select _x) select 2) == _radio} count _x
        };
        _unitAmounts sort false;
        private _amount = _unitAmounts select (_needed - 1); // At least this many for the needed number of units
        if (_amount > 0) then {
            _amounts set [_radio, _amount];
        };
    } forEach ((_channels apply {_x select 2}) arrayIntersect (_channels apply {_x select 2}));

    {
        private _index = _forEachIndex;
        if (({_index in _x} count _unitChannels) >= _needed) then {
            _common pushBack _index;
        };
    } forEach _channels;

    [_amounts, _common]
};

private _pools = GVAR(networksWithRadioChannels) apply {[[], [], createHashMap]}; // Everyone, leaders, roles
private _networkCounts = createHashMap;

private _units = playableUnits + switchableUnits + allPlayers;
{
    private _unit = _x;
    private _side = side group _unit;
    private _network = [_unit] call FUNC(unitToPreset);
    if (alive _unit && {_network != -1} && {_side in [east, west, independent, civilian]}) then {
        private _channels = [_unit, _network] call FUNC(unitToChannels);
        (_pools select _network) params ["_everyone", "_leaders", "_roles"];
        _everyone pushBack _channels;
        if (leader _unit == _unit) then {
            _leaders pushBack _channels;
        };
        private _role = toLower (_unit getVariable [QEGVAR(assignGear,role), ""]);
        if (_role != "") then {
            (_roles getOrDefault [_role, [], true]) pushBack _channels;
        };

        private _sideNum = _side call EFUNC(common,sideToNum);
        private _faction = toLower (_unit getVariable [QEGVAR(assignGear,faction), ""]);
        {
            private _counts = _networkCounts getOrDefault [_x, GVAR(networksWithRadioChannels) apply {0}, true];
            _counts set [_network, (_counts select _network) + 1];
        } forEach [str _sideNum, format ["%1_%2", _sideNum, _faction]];
    };
} forEach (_units arrayIntersect _units);

GVAR(respawnNetworks) = createHashMap;
{
    GVAR(respawnNetworks) set [_x, _y find (selectMax _y)];
} forEach _networkCounts;

private _rules = [];
{
    _x params ["_everyone", "_leaders", "_roles"];
    private _channels = (GVAR(networksWithRadioChannels) select _forEachIndex) select 1;
    private _roleRules = createHashMap;
    {
        _roleRules set [_x, [_channels, _y] call _fnc_getRule];
    } forEach _roles;

    private _mostCommon = "";
    private _mostUnits = 0;
    {
        private _radio = _x select 2;
        private _count = {_x findIf {((_channels select _x) select 2) == _radio} != -1} count _everyone;
        if (_count > _mostUnits) then {
            _mostUnits = _count;
            _mostCommon = _radio;
        };
    } forEach _channels;

    _rules pushBack [[_channels, _everyone] call _fnc_getRule, [_channels, _leaders] call _fnc_getRule, _roleRules, _mostCommon];
    INFO_4("Respawn radios of network %1, everyone: %2, leaders: %3, roles: %4",_forEachIndex,(_rules select -1) select 0,(_rules select -1) select 1,_roleRules);
} forEach _pools;
GVAR(respawnRadioRules) = _rules;
