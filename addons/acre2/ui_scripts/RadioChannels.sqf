#include "\x\tmf\addons\acre2\script_component.hpp"
#include "\a3\ui_f\hpp\defineDIKCodes.inc"
/*
 * Radio networks window in the TMF ACRE2 Settings, see attr_radioChannels.hpp.
 *
 * Data, saved as the mission attribute TMF_AcreSettings:
 *   networks: [[conditions, channels, name], ...]. The name is optional, older missions don't have it.
 *   conditions: sides and factions on the network (sides are numbers in the saved string).
 *   channel: [short name, briefing name, radio class, conditions, shared].
 * Groups and units have TMF_Network (network index) and TMF_Channellist (channel indices on their network),
 * groups also TMF_ChannellistLeader. A unit's own network wins over its group's, a group's over its faction's
 * and a faction's over its side's, as in TMF_acre2_fnc_unitToPreset.
 *
 * Changes to groups and units are kept in RadioChannels_drafts and only written to the mission by attributeSave,
 * so Cancel has nothing to undo. The tree is built once and then only updated, so it keeps what is expanded,
 * the selection and the scroll position.
 */
#pragma hemtt ignore_variables ["_params"] // Defined by the calling code
params ["_mode", ["_params", []]];

#define IDC_NETWORK_COMBO 1502
#define IDC_NETWORK_NEW 1510
#define IDC_NETWORK_RENAME 1511
#define IDC_NETWORK_DELETE 1512
#define IDC_CHANNEL_ADD 1520
#define IDC_CHANNEL_EDIT 1521
#define IDC_CHANNEL_DELETE 1522
#define IDC_CHANNEL_LIST 101
#define IDC_CHANNEL_UP 1530
#define IDC_CHANNEL_DOWN 1531
#define IDC_TREE_GIVE 1540
#define IDC_TREE_LEADER 1541
#define IDC_TREE_REMOVE 1542
#define IDC_TREE_NETWORK 1543
#define IDC_TREE 189437
#define IDC_TREE_SEARCH 1552
#define IDC_TREE_SEARCH_CLEAR 1553

// Channel editor window, see displayRadioEditor.hpp
#define IDC_EDITOR_SHORT 100
#define IDC_EDITOR_LONG 101
#define IDC_EDITOR_RADIO 102
#define IDC_EDITOR_SHARED 103
#define IDC_EDITOR_TITLE 104
#define IDC_EDITOR_OK 105

#define RADIO_CLASSNAMES ["ACRE_PRC343","ACRE_PRC148","ACRE_PRC152","ACRE_PRC117F","ACRE_PRC77","ACRE_SEM52SL","ACRE_BF888S"]
#define RADIO_SHORT_NAMES ["343","148","152","117F","77","SEM 52","BF-888S"]
// Radios that share channel numbers, as in GVAR(radioCoreSettings)
#define RADIO_KINDS [["ACRE_PRC343"],["ACRE_PRC148","ACRE_PRC152","ACRE_PRC117F"],["ACRE_SEM52SL"],["ACRE_PRC77"],["ACRE_BF888S"]]

#define STATUS_OFF -1
#define STATUS_NONE 0
#define STATUS_SOME 1
#define STATUS_LEADER 2
#define STATUS_ALL 3
#define STATUS_ICONS ["x\tmf\addons\acre2\ui\RadioIcon_None_Small.paa", "x\tmf\addons\acre2\ui\RadioIcon_Partial_Small.paa", "x\tmf\addons\acre2\ui\RadioIcon_Leader_Small.paa", "x\tmf\addons\acre2\ui\RadioIcon_Radio_Small.paa"]

#define COLOR_NORMAL [1,1,1,1]
#define COLOR_OTHER_NETWORK [1,1,1,0.4]
#define COLOR_NO_NETWORK [1,0.7,0.2,1]

// Tree combo values
#define NETWORK_PLACEHOLDER -2
#define NETWORK_NEW -3

#define COMMON_FNC(NAME) (missionNamespace getVariable QUOTE(DOUBLES(tmf_common_fnc,NAME)))

private _return = false;

with uiNamespace do {

    // ====================================================================================
    // Drafts

    // Same return value as get3DENAttribute select 0, with channel lists as arrays
    RadioChannels_fnc_getAttr = {
        params ["_entity", "_attribute"];
        private _draft = RadioChannels_drafts get [get3DENEntityID _entity, _attribute];
        private _value = if (isNil "_draft") then {(_entity get3DENAttribute _attribute) param [0]} else {_draft select 1};
        if (_attribute == "TMF_Network") exitWith {
            if (isNil "_value") exitWith {-1};
            if (_value isEqualType "") then { _value = parseNumber _value; };
            _value
        };
        if (isNil "_value") exitWith {[]};
        if (_value isEqualType "") then {
            _value = if (_value == "") then {[]} else {parseSimpleArray _value};
        };
        +_value
    };

    RadioChannels_fnc_setAttr = {
        params ["_entity", "_attribute", "_value"];
        if (_value isEqualType []) then { _value = str _value; };
        RadioChannels_drafts set [[get3DENEntityID _entity, _attribute], [_entity, _value]];
    };

    // ====================================================================================
    // Who is on which network

    // Index of the network that lists the side or faction, or -1
    RadioChannels_fnc_condNetwork = {
        params ["_cond"];
        RadioChannelArray findIf {
            ((_x select 0) findIf {_x isEqualType _cond && {_x == _cond}}) != -1
        }
    };

    RadioChannels_fnc_ownNetwork = {
        params ["_entity"];
        private _network = [_entity, "TMF_Network"] call RadioChannels_fnc_getAttr;
        [-1, _network] select (_network >= 0 && {_network < count RadioChannelArray})
    };

    // [network, where it comes from: "own", "faction", "side" or ""]
    RadioChannels_fnc_groupNetwork = {
        params ["_group"];
        private _network = [_group] call RadioChannels_fnc_ownNetwork;
        if (_network != -1) exitWith {[_network, "own"]};
        _network = [toLower faction leader _group] call RadioChannels_fnc_condNetwork;
        if (_network != -1) exitWith {[_network, "faction"]};
        _network = [side _group] call RadioChannels_fnc_condNetwork;
        if (_network != -1) exitWith {[_network, "side"]};
        [-1, ""]
    };

    RadioChannels_fnc_unitNetwork = {
        params ["_unit"];
        private _network = [_unit] call RadioChannels_fnc_ownNetwork;
        if (_network != -1) exitWith {[_network, "own"]};
        ([group _unit] call RadioChannels_fnc_groupNetwork) params ["_groupNetwork", "_source"];
        [_groupNetwork, ["group", _source] select (_source != "own")]
    };

    // Networks of every unit and group, to see what changed
    RadioChannels_fnc_snapshot = {
        private _snapshot = createHashMap;
        {
            _snapshot set [get3DENEntityID _x, ([_x] call RadioChannels_fnc_groupNetwork) select 0];
            {
                _snapshot set [get3DENEntityID _x, ([_x] call RadioChannels_fnc_unitNetwork) select 0];
            } forEach (units _x);
        } forEach cacheAllPlayerGroups;
        _snapshot
    };

    // Channel numbers point into the network's channel list, so clear them where the network changed.
    // _mapping turns an old network index into the new one, for when a network is deleted: new index = _mapping select old index.
    RadioChannels_fnc_clearMoved = {
        params ["_before", ["_mapping", []]];
        private _fnc_map = {
            if (_mapping isEqualTo [] || {_this < 0}) exitWith {_this};
            _mapping select _this
        };
        {
            private _group = _x;
            if (((_before get get3DENEntityID _group) call _fnc_map) != (([_group] call RadioChannels_fnc_groupNetwork) select 0)) then {
                [_group, "TMF_Channellist", []] call RadioChannels_fnc_setAttr;
                [_group, "TMF_ChannellistLeader", []] call RadioChannels_fnc_setAttr;
            };
            {
                if (((_before get get3DENEntityID _x) call _fnc_map) != (([_x] call RadioChannels_fnc_unitNetwork) select 0)) then {
                    [_x, "TMF_Channellist", []] call RadioChannels_fnc_setAttr;
                };
            } forEach (units _group);
        } forEach cacheAllPlayerGroups;
    };

    // Changes channel numbers on a network after a channel is deleted or moved: new number = _mapping select old number, -1 to drop it
    RadioChannels_fnc_remapChannels = {
        params ["_network", "_mapping"];
        private _fnc_remap = {
            params ["_entity", "_attribute"];
            private _list = [_entity, _attribute] call RadioChannels_fnc_getAttr;
            if (_list isEqualTo []) exitWith {};
            private _new = (_list apply {_mapping param [_x, -1]}) - [-1];
            if (_new isNotEqualTo _list) then { [_entity, _attribute, _new] call RadioChannels_fnc_setAttr; };
        };
        {
            private _group = _x;
            if ((([_group] call RadioChannels_fnc_groupNetwork) select 0) == _network) then {
                [_group, "TMF_Channellist"] call _fnc_remap;
                [_group, "TMF_ChannellistLeader"] call _fnc_remap;
            };
            {
                if ((([_x] call RadioChannels_fnc_unitNetwork) select 0) == _network) then {
                    [_x, "TMF_Channellist"] call _fnc_remap;
                };
            } forEach (units _group);
        } forEach cacheAllPlayerGroups;
    };

    // ====================================================================================
    // Names

    RadioChannels_fnc_networkName = {
        params ["_index"];
        (RadioChannelArray select _index) params ["_conds", "", ["_name", ""]];
        if (_name != "") exitWith {format ["%1: %2", _index + 1, _name]};
        private _parts = _conds apply {
            if (_x isEqualType "") then {
                getText (configFile >> "CfgFactionClasses" >> _x >> "displayName")
            } else {
                _x call COMMON_FNC(sideToString)
            };
        };
        if (_parts isEqualTo []) exitWith {format ["Network %1", _index + 1]};
        format ["%1: %2", _index + 1, _parts joinString ", "]
    };

    RadioChannels_fnc_unitName = {
        params ["_unit"];
        // Role descriptions often end with @group, which the parent already shows
        private _name = (((_unit get3DENAttribute "description") param [0, ""]) splitString "@") param [0, ""];
        if (_name == "") then { _name = getText (configOf _unit >> "displayName"); };
        _name
    };

    // ====================================================================================
    // Network dropdowns

    RadioChannels_fnc_fillNetworkCombos = {
        RadioChannels_filling = true;
        private _ctrlCombo = RadioChannels_ctrlGroup controlsGroupCtrl IDC_NETWORK_COMBO;
        lbClear _ctrlCombo;
        {
            private _count = count (_x select 1);
            _ctrlCombo lbAdd format ["%1  (%2 %3)", [_forEachIndex] call RadioChannels_fnc_networkName, _count, ["channels", "channel"] select (_count == 1)];
        } forEach RadioChannelArray;
        if (RadioChannelArray isEqualTo []) then {
            _ctrlCombo lbAdd "No networks yet. Add one with the + button.";
            _ctrlCombo lbSetCurSel 0;
        } else {
            _ctrlCombo lbSetCurSel RadioCurrentNetwork;
        };

        private _ctrlTreeCombo = RadioChannels_ctrlGroup controlsGroupCtrl IDC_TREE_NETWORK;
        lbClear _ctrlTreeCombo;
        _ctrlTreeCombo lbSetValue [_ctrlTreeCombo lbAdd "Set network...", NETWORK_PLACEHOLDER];
        private _index = _ctrlTreeCombo lbAdd "No own network";
        _ctrlTreeCombo lbSetValue [_index, -1];
        _ctrlTreeCombo lbSetTooltip [_index, "Use the network of the group, faction or side. On a side or faction, takes it off its network."];
        {
            _ctrlTreeCombo lbSetValue [_ctrlTreeCombo lbAdd ([_forEachIndex] call RadioChannels_fnc_networkName), _forEachIndex];
        } forEach RadioChannelArray;
        _ctrlTreeCombo lbSetValue [_ctrlTreeCombo lbAdd "New network", NETWORK_NEW];
        _ctrlTreeCombo lbSetCurSel 0;
        RadioChannels_filling = false;
    };

    // ====================================================================================
    // Channel list

    RadioChannels_fnc_channels = {
        if (RadioCurrentNetwork < 0 || {RadioCurrentNetwork >= count RadioChannelArray}) exitWith {[]};
        (RadioChannelArray select RadioCurrentNetwork) select 1
    };

    RadioChannels_fnc_refreshChannels = {
        RadioChannels_filling = true;
        private _ctrlList = RadioChannels_ctrlGroup controlsGroupCtrl IDC_CHANNEL_LIST;
        lnbClear _ctrlList;
        private _channels = call RadioChannels_fnc_channels;
        if (_channels isEqualTo []) then {
            RadioChannels_currentChannel = -1;
            _ctrlList lnbSetColumnsPos [0, 0.9];
            _ctrlList lnbAddRow [["Add a network first.", "This network has no channels yet. Add one."] select (RadioChannelArray isNotEqualTo []), ""];
        } else {
            _ctrlList lnbSetColumnsPos [0, 0.07, 0.22, 0.45];
            // Channel number on the radio: channels are numbered per kind of radio, in list order
            private _kinds = RADIO_KINDS;
            private _counts = _kinds apply {0};
            private _numbers = _channels apply {
                private _radio = _x select 2;
                private _kind = _kinds findIf {_radio in _x};
                if (_kind == -1) then { -1 } else {
                    private _number = _counts select _kind;
                    _counts set [_kind, _number + 1];
                    _number
                };
            };
            {
                _x params ["_shortName", "_longName", "_radio", "", ["_shared", false]];
                private _number = _numbers select _forEachIndex;
                private _kind = RADIO_KINDS findIf {_radio in _x};
                private _numberText = call {
                    if (_number == -1) exitWith {""};
                    // The PRC-343 has blocks of 16 channels
                    if (_kind == 0 && {(_counts select 0) > 16}) exitWith {format ["B%1 C%2", floor (_number / 16) + 1, (_number mod 16) + 1]};
                    format ["Ch %1", _number + 1]
                };
                private _radioName = getText (configFile >> "CfgWeapons" >> _radio >> "displayName");
                private _row = _ctrlList lnbAddRow [RADIO_SHORT_NAMES param [RADIO_CLASSNAMES find _radio, _radio], _numberText, _shortName, [_longName, format ["%1 (shared)", _longName]] select _shared];
                _ctrlList lnbSetTooltip [[_row, 0], format ["%1, %2 on the radio%3", _radioName, _numberText, ["", ". Shared: same frequency on every network"] select _shared]];
            } forEach _channels;
            RadioChannels_currentChannel = (RadioChannels_currentChannel max 0) min (count _channels - 1);
            _ctrlList lnbSetCurSelRow RadioChannels_currentChannel;
        };
        RadioChannels_filling = false;
        call RadioChannels_fnc_updateButtons;
    };

    RadioChannels_fnc_updateButtons = {
        private _hasNetwork = RadioCurrentNetwork >= 0 && {RadioCurrentNetwork < count RadioChannelArray};
        private _hasChannel = RadioChannels_currentChannel >= 0;
        private _count = count (call RadioChannels_fnc_channels);
        {
            _x params ["_idc", "_enable"];
            (RadioChannels_ctrlGroup controlsGroupCtrl _idc) ctrlEnable _enable;
        } forEach [
            [IDC_NETWORK_RENAME, _hasNetwork],
            [IDC_NETWORK_DELETE, _hasNetwork],
            [IDC_CHANNEL_ADD, _hasNetwork],
            [IDC_CHANNEL_EDIT, _hasChannel],
            [IDC_CHANNEL_DELETE, _hasChannel],
            [IDC_CHANNEL_UP, _hasChannel && {RadioChannels_currentChannel > 0}],
            [IDC_CHANNEL_DOWN, _hasChannel && {RadioChannels_currentChannel < _count - 1}],
            [IDC_TREE_GIVE, _hasChannel],
            [IDC_TREE_LEADER, _hasChannel],
            [IDC_TREE_REMOVE, _hasChannel]
        ];
    };

    // ====================================================================================
    // Tree

    // RadioChannels_nodes: [entity, path, units below it, child node indices, name, picture, picture colour, parent].
    // Every player unit has a node, also while the search hides it, so changes to a parent still reach hidden children.
    // Hidden nodes have the path []. The tree value of an item is its node index, which stays the same between searches.
    RadioChannels_fnc_buildTree = {
        params [["_filter", ""]];
        private _ctrlTree = RadioChannels_ctrlGroup controlsGroupCtrl IDC_TREE;
        RadioChannels_nodes = [];
        private _fnc_add = {
            params ["_parent", "_entity", "_text", "_picture", "_units", ["_color", []]];
            private _index = RadioChannels_nodes pushBack [_entity, [], _units, [], _text, _picture, _color, _parent];
            if (_parent != -1) then { ((RadioChannels_nodes select _parent) select 3) pushBack _index; };
            _index
        };

        private _sides = [];
        { _sides pushBackUnique (side _x); } forEach cacheAllPlayerGroups;
        {
            private _side = _x;
            private _sideGroups = cacheAllPlayerGroups select {side _x == _side};
            private _sideUnits = [];
            { _sideUnits append (units _x); } forEach _sideGroups;
            private _color = _side call COMMON_FNC(sideToColor);
            private _sideNode = [-1, _side, _side call COMMON_FNC(sideToString), _side call COMMON_FNC(sideToTexture), _sideUnits] call _fnc_add;

            private _factions = [];
            { _factions pushBackUnique (toLower faction leader _x); } forEach _sideGroups;
            {
                private _faction = _x;
                private _factionGroups = _sideGroups select {toLower faction leader _x == _faction};
                private _factionUnits = [];
                { _factionUnits append (units _x); } forEach _factionGroups;
                private _factionNode = [_sideNode, _faction, getText (configFile >> "CfgFactionClasses" >> _faction >> "displayName"), getText (configFile >> "CfgFactionClasses" >> _faction >> "icon"), _factionUnits] call _fnc_add;

                private _groupIcon = switch (_side) do {
                    case west: {"\a3\Ui_f\data\Map\Markers\NATO\b_unknown.paa"};
                    case east: {"\a3\Ui_f\data\Map\Markers\NATO\o_unknown.paa"};
                    default {"\a3\Ui_f\data\Map\Markers\NATO\n_unknown.paa"};
                };
                {
                    private _group = _x;
                    private _groupNode = [_factionNode, _group, groupId _group, _groupIcon, units _group, _color] call _fnc_add;
                    {
                        private _icon = getText (configFile >> "CfgVehicleIcons" >> getText (configOf _x >> "icon"));
                        if (_icon == "") then { _icon = "\a3\3DEN\Data\Cfg3DEN\Object\iconPlayer_ca.paa"; };
                        [_groupNode, _x, [_x] call RadioChannels_fnc_unitName, _icon, [_x], _color] call _fnc_add;
                    } forEach (units _group);
                } forEach _factionGroups;
            } forEach _factions;
        } forEach _sides;

        // A node shows when its own name or a parent's matches the search, and parents show when a child does
        _filter = toLower trim _filter;
        private _visible = RadioChannels_nodes apply {_filter == "" || {(toLower (_x select 4)) find _filter != -1}};
        {
            if (_visible select _forEachIndex) then {
                { _visible set [_x, true]; } forEach ([_forEachIndex] call RadioChannels_fnc_descendants);
            };
        } forEach RadioChannels_nodes;
        {
            if (_visible select _forEachIndex) then {
                private _parent = _x select 7;
                while {_parent != -1 && {!(_visible select _parent)}} do {
                    _visible set [_parent, true];
                    _parent = (RadioChannels_nodes select _parent) select 7;
                };
            };
        } forEach RadioChannels_nodes;

        // Keep the selection and the scroll position
        private _selected = (tvSelection _ctrlTree) apply {_ctrlTree tvValue _x};
        private _current = [-1, _ctrlTree tvValue tvCurSel _ctrlTree] select (tvCurSel _ctrlTree isNotEqualTo []);
        private _scroll = ctrlScrollValues _ctrlTree;
        private _firstBuild = isNil "RadioChannels_treeBuilt";
        RadioChannels_treeBuilt = true;

        tvClear _ctrlTree;
        {
            _x params ["", "", "", "", "_text", "_picture", "_color", "_parent"];
            if (_visible select _forEachIndex) then {
                private _parentPath = if (_parent == -1) then {[]} else {(RadioChannels_nodes select _parent) select 1};
                private _path = _parentPath + [_ctrlTree tvAdd [_parentPath, _text]];
                _x set [1, _path];
                _ctrlTree tvSetValue [_path, _forEachIndex];
                _ctrlTree tvSetPicture [_path, _picture];
                if (_color isNotEqualTo []) then { _ctrlTree tvSetPictureColor [_path, _color]; };
                // Sides and factions start expanded, and everything while searching
                if (_filter != "" || {(_x select 0) isEqualTypeAny [west, ""]}) then { _ctrlTree tvExpand _path; };
            };
        } forEach RadioChannels_nodes;

        if (!_firstBuild) then {
            if (_current != -1 && {((RadioChannels_nodes select _current) select 1) isNotEqualTo []}) then {
                _ctrlTree tvSetCurSel ((RadioChannels_nodes select _current) select 1);
            };
            {
                private _path = (RadioChannels_nodes select _x) select 1;
                if (_path isNotEqualTo []) then { _ctrlTree tvSetSelected [_path, true]; };
            } forEach _selected;
            if (_filter == "") then { _ctrlTree ctrlSetScrollValues _scroll; };
        };
    };

    // Puts the text, colour, tooltip and radio icon of every item in place, without rebuilding the tree
    RadioChannels_fnc_updateTree = {
        private _ctrlTree = RadioChannels_ctrlGroup controlsGroupCtrl IDC_TREE;
        private _network = RadioCurrentNetwork;
        private _channel = RadioChannels_currentChannel;
        private _channels = call RadioChannels_fnc_channels;
        private _channelConds = if (_channel >= 0) then {(_channels select _channel) param [3, []]} else {[]};
        private _channelName = if (_channel >= 0) then {(_channels select _channel) select 0} else {""};
        private _fnc_hasCond = {
            params ["_cond"];
            (_channelConds findIf {_x isEqualType _cond && {_x == _cond}}) != -1
        };

        // Network and channel of every unit, worked out once
        private _unitNetworks = createHashMap; // Keyed by Eden entity ID, objects can't be hash map keys
        private _unitHas = createHashMap;
        {
            private _group = _x;
            private _groupList = [_group, "TMF_Channellist"] call RadioChannels_fnc_getAttr;
            private _leaderList = [_group, "TMF_ChannellistLeader"] call RadioChannels_fnc_getAttr;
            private _factionHas = [toLower faction leader _group] call _fnc_hasCond;
            private _sideHas = [side _group] call _fnc_hasCond;
            {
                private _unitNetwork = [_x] call RadioChannels_fnc_unitNetwork;
                _unitNetworks set [get3DENEntityID _x, _unitNetwork];
                _unitHas set [get3DENEntityID _x, _channel >= 0 && {(_unitNetwork select 0) == _network} && {
                    _factionHas || _sideHas || {_channel in _groupList} || {_channel in ([_x, "TMF_Channellist"] call RadioChannels_fnc_getAttr)} || {_channel in _leaderList && {leader _group == _x}}
                }];
            } forEach (units _group);
        } forEach cacheAllPlayerGroups;

        private _networkText = {
            params ["_index"];
            if (_index == -1) exitWith {"no network"};
            [_index] call RadioChannels_fnc_networkName
        };

        {
            _x params ["_entity", "_path", "_units"];
            if (_path isEqualTo []) then { continue };
            private _onNetwork = _units select {((_unitNetworks get get3DENEntityID _x) select 0) == _network};
            private _hasCount = {_unitHas get get3DENEntityID _x} count _onNetwork;
            private _text = "";
            private _tooltip = [];
            private _own = false; // Has the channel itself, not through its units
            private _leader = false;
            private _effectiveNetwork = -1;
            private _ownNetwork = -1;

            switch (true) do {
                case (_entity isEqualType west): {
                    _text = _entity call COMMON_FNC(sideToString);
                    _ownNetwork = [_entity] call RadioChannels_fnc_condNetwork;
                    _effectiveNetwork = _ownNetwork;
                    _own = [_entity] call _fnc_hasCond;
                    _tooltip pushBack format ["Side: %1", _text];
                    _tooltip pushBack format ["Network: %1", [_ownNetwork] call _networkText];
                };
                case (_entity isEqualType ""): {
                    _text = getText (configFile >> "CfgFactionClasses" >> _entity >> "displayName");
                    _ownNetwork = [_entity] call RadioChannels_fnc_condNetwork;
                    _effectiveNetwork = _ownNetwork;
                    _own = [_entity] call _fnc_hasCond;
                    _tooltip pushBack format ["Faction: %1", _text];
                    _tooltip pushBack format ["Network: %1", [_ownNetwork] call _networkText];
                };
                case (_entity isEqualType grpNull): {
                    _text = groupId _entity;
                    _ownNetwork = [_entity] call RadioChannels_fnc_ownNetwork;
                    ([_entity] call RadioChannels_fnc_groupNetwork) params ["_groupNetwork", "_source"];
                    _effectiveNetwork = _groupNetwork;
                    _own = _channel in ([_entity, "TMF_Channellist"] call RadioChannels_fnc_getAttr);
                    _leader = _channel in ([_entity, "TMF_ChannellistLeader"] call RadioChannels_fnc_getAttr);
                    _tooltip pushBack format ["Group: %1", _text];
                    _tooltip pushBack format ["Network: %1%2", [_groupNetwork] call _networkText, ["", format [", from its %1", _source]] select (_source in ["faction", "side"])];
                };
                default {
                    _text = [_entity] call RadioChannels_fnc_unitName;
                    _ownNetwork = [_entity] call RadioChannels_fnc_ownNetwork;
                    (_unitNetworks get get3DENEntityID _entity) params ["_unitNetwork", "_source"];
                    _effectiveNetwork = _unitNetwork;
                    _tooltip pushBack format ["Unit: %1", _text];
                    _tooltip pushBack format ["Network: %1%2", [_unitNetwork] call _networkText, ["", format [", from its %1", _source]] select (_source in ["group", "faction", "side"])];
                };
            };
            if (_ownNetwork != -1) then {
                _text = format ["%1  [%2]", _text, _ownNetwork + 1];
            };

            private _status = call {
                if (_onNetwork isEqualTo [] || {_channel == -1}) exitWith {STATUS_OFF};
                if (_own || {_hasCount == count _onNetwork}) exitWith {STATUS_ALL};
                if (_leader) exitWith {STATUS_LEADER};
                if (_hasCount > 0) exitWith {STATUS_SOME};
                STATUS_NONE
            };
            if (_channel != -1) then {
                _tooltip pushBack (switch (_status) do {
                    case STATUS_OFF: {format ["Not on the network you are editing, so it can't get %1", _channelName]};
                    case STATUS_ALL: {format ["Has %1", _channelName]};
                    case STATUS_LEADER: {format ["The leader has %1", _channelName]};
                    case STATUS_SOME: {format ["Some have %1", _channelName]};
                    default {format ["Doesn't have %1", _channelName]};
                });
            };

            _ctrlTree tvSetText [_path, _text];
            _ctrlTree tvSetTooltip [_path, _tooltip joinString "\n"];
            _ctrlTree tvSetColor [_path, call {
                if (!(_entity isEqualTypeAny [west, ""]) && {_effectiveNetwork == -1}) exitWith {COLOR_NO_NETWORK};
                if (_onNetwork isEqualTo []) exitWith {COLOR_OTHER_NETWORK};
                COLOR_NORMAL
            }];
            _ctrlTree tvSetPictureRight [_path, if (_status == STATUS_OFF) then {""} else {STATUS_ICONS select _status}];
            // The icons look alike, so colour them: green has it, amber some or the leader, faint none
            _ctrlTree tvSetPictureRightColor [_path, [[1,1,1,0.25], [1,0.7,0.2,1], [1,0.7,0.2,1], [0.4,0.9,0.4,1]] select (_status max 0)];
        } forEach RadioChannels_nodes;
    };

    // Selected items, without those whose ancestor is selected too
    RadioChannels_fnc_selectedNodes = {
        private _ctrlTree = RadioChannels_ctrlGroup controlsGroupCtrl IDC_TREE;
        private _paths = tvSelection _ctrlTree;
        if (_paths isEqualTo []) then { _paths = [tvCurSel _ctrlTree] - [[]]; };
        _paths = _paths select {
            private _path = _x;
            (_paths findIf {count _x < count _path && {(_path select [0, count _x]) isEqualTo _x}}) == -1
        };
        _paths apply {_ctrlTree tvValue _x}
    };

    // All node indices below a node
    RadioChannels_fnc_descendants = {
        params ["_node"];
        private _result = [];
        {
            _result pushBack _x;
            _result append ([_x] call RadioChannels_fnc_descendants);
        } forEach ((RadioChannels_nodes select _node) select 3);
        _result
    };

    // Index of the node's parent, or -1
    RadioChannels_fnc_parent = {
        params ["_node"];
        (RadioChannels_nodes select _node) select 7
    };

    // ====================================================================================
    // Changes

    // Gives or takes the channel on one node only, nothing above or below it
    RadioChannels_fnc_setOwn = {
        params ["_node", "_channel", "_give", ["_leader", false]];
        private _entity = (RadioChannels_nodes select _node) select 0;
        if (_entity isEqualTypeAny [west, ""]) exitWith {
            private _channelData = (call RadioChannels_fnc_channels) select _channel;
            private _conds = (_channelData param [3, []]) select {!(_x isEqualType _entity && {_x == _entity})};
            if (_give) then { _conds pushBack _entity; };
            _channelData set [3, _conds];
        };
        private _attributes = if (_entity isEqualType grpNull) then {
            if (_leader) then {["TMF_ChannellistLeader"]} else {
                if (_give) then {["TMF_Channellist"]} else {["TMF_Channellist", "TMF_ChannellistLeader"]}
            }
        } else {
            ["TMF_Channellist"]
        };
        {
            private _list = [_entity, _x] call RadioChannels_fnc_getAttr;
            private _new = _list - [_channel];
            if (_give) then { _new pushBack _channel; _new sort true; };
            if (_new isNotEqualTo _list) then { [_entity, _x, _new] call RadioChannels_fnc_setAttr; };
        } forEach _attributes;
    };

    // Whether the node itself has the channel, not through its parent
    RadioChannels_fnc_hasOwn = {
        params ["_node", "_channel", ["_forUnit", objNull]];
        private _entity = (RadioChannels_nodes select _node) select 0;
        if (_entity isEqualTypeAny [west, ""]) exitWith {
            ((((call RadioChannels_fnc_channels) select _channel) param [3, []]) findIf {_x isEqualType _entity && {_x == _entity}}) != -1
        };
        if (_channel in ([_entity, "TMF_Channellist"] call RadioChannels_fnc_getAttr)) exitWith {true};
        _entity isEqualType grpNull && {!isNull _forUnit} && {leader _entity == _forUnit} && {_channel in ([_entity, "TMF_ChannellistLeader"] call RadioChannels_fnc_getAttr)}
    };

    RadioChannels_fnc_give = {
        params ["_leader"];
        private _channel = RadioChannels_currentChannel;
        if (_channel < 0) exitWith {};
        {
            private _node = _x;
            if (_leader) then {
                // Leaders of the selected groups, or of every group below a selected side or faction
                private _groups = ([_node] + ([_node] call RadioChannels_fnc_descendants)) select {((RadioChannels_nodes select _x) select 0) isEqualType grpNull};
                { [_x, _channel, true, true] call RadioChannels_fnc_setOwn; } forEach _groups;
            } else {
                [_node, _channel, true] call RadioChannels_fnc_setOwn;
            };
        } forEach (call RadioChannels_fnc_selectedNodes);
    };

    // Takes the channel away from the node and everything below it. If a parent gives it, the parent's other children keep it.
    RadioChannels_fnc_remove = {
        private _channel = RadioChannels_currentChannel;
        if (_channel < 0) exitWith {};
        {
            private _node = _x;
            private _entity = (RadioChannels_nodes select _node) select 0;
            private _forUnit = [objNull, _entity] select (_entity isEqualType objNull);

            // Ancestors, top first
            private _ancestors = [];
            private _parent = [_node] call RadioChannels_fnc_parent;
            while {_parent != -1} do {
                _ancestors insert [0, [_parent]];
                _parent = [_parent] call RadioChannels_fnc_parent;
            };
            private _chain = _ancestors + [_node];
            // Once a parent gives it, every level below on the way to the node has to give it to the other children instead
            private _granted = false;
            {
                private _ancestor = _x;
                if (_granted || {[_ancestor, _channel, _forUnit] call RadioChannels_fnc_hasOwn}) then {
                    // False when only the group leader has it, which the leader alone loses
                    _granted = _granted || {[_ancestor, _channel] call RadioChannels_fnc_hasOwn};
                    [_ancestor, _channel, false] call RadioChannels_fnc_setOwn;
                    if (_granted) then {
                        private _next = _chain select (_forEachIndex + 1);
                        {
                            if (_x != _next) then { [_x, _channel, true] call RadioChannels_fnc_setOwn; };
                        } forEach ((RadioChannels_nodes select _ancestor) select 3);
                    };
                };
            } forEach _ancestors;

            { [_x, _channel, false] call RadioChannels_fnc_setOwn; } forEach ([_node] + ([_node] call RadioChannels_fnc_descendants));
        } forEach (call RadioChannels_fnc_selectedNodes);
    };

    // Puts the selected nodes on a network, or -1 for none. A side or faction also clears the networks set below it.
    RadioChannels_fnc_setNetwork = {
        params ["_network"];
        private _nodes = call RadioChannels_fnc_selectedNodes;
        if (_nodes isEqualTo []) exitWith {};
        private _before = call RadioChannels_fnc_snapshot;
        {
            private _node = _x;
            private _entity = (RadioChannels_nodes select _node) select 0;
            private _below = [_node] call RadioChannels_fnc_descendants;
            if (_entity isEqualTypeAny [west, ""]) then {
                {
                    _x set [0, (_x select 0) select {!(_x isEqualType _entity && {_x == _entity})}];
                } forEach RadioChannelArray;
                if (_network != -1) then { ((RadioChannelArray select _network) select 0) pushBack _entity; };
            } else {
                [_entity, "TMF_Network", _network] call RadioChannels_fnc_setAttr;
            };
            {
                private _child = (RadioChannels_nodes select _x) select 0;
                if (_child isEqualType "") then {
                    { _x set [0, (_x select 0) select {!(_x isEqualType _child && {_x == _child})}]; } forEach RadioChannelArray;
                } else {
                    if ([_child] call RadioChannels_fnc_ownNetwork != -1) then { [_child, "TMF_Network", -1] call RadioChannels_fnc_setAttr; };
                };
            } forEach _below;
        } forEach _nodes;
        [_before] call RadioChannels_fnc_clearMoved;
    };

    RadioChannels_fnc_newNetwork = {
        RadioCurrentNetwork = RadioChannelArray pushBack [[], [], ""];
        RadioChannels_currentChannel = -1;
        RadioCurrentNetwork
    };

    // Magnifier while the search is empty, a cross to clear it otherwise
    RadioChannels_fnc_updateSearchIcon = {
        private _empty = RadioChannels_search == "";
        private _ctrlButton = RadioChannels_ctrlGroup controlsGroupCtrl IDC_TREE_SEARCH_CLEAR;
        _ctrlButton ctrlSetText (["\a3\3DEN\Data\Displays\Display3DEN\search_end_ca.paa", "\a3\3DEN\Data\Displays\Display3DEN\search_start_ca.paa"] select _empty);
        _ctrlButton ctrlSetTooltip (["Clear the search", "Search by side, faction, group or role"] select _empty);
    };

    RadioChannels_fnc_refreshAll = {
        call RadioChannels_fnc_fillNetworkCombos;
        call RadioChannels_fnc_refreshChannels;
        call RadioChannels_fnc_updateTree;
    };

    RadioChannels_fnc_openChannelEditor = {
        params ["_channel"];
        RadioChannels_editChannel = _channel;
        private _display = (ctrlParent RadioChannels_ctrlGroup) createDisplay QGVAR(channelEditor);
        private _ctrlRadio = _display displayCtrl IDC_EDITOR_RADIO;
        {
            private _index = _ctrlRadio lbAdd getText (configFile >> "CfgWeapons" >> _x >> "displayName");
            _ctrlRadio lbSetPicture [_index, getText (configFile >> "CfgWeapons" >> _x >> "picture")];
        } forEach RADIO_CLASSNAMES;
        if (_channel == -1) then {
            (_display displayCtrl IDC_EDITOR_TITLE) ctrlSetText "Add channel";
            _ctrlRadio lbSetCurSel 0;
            (_display displayCtrl IDC_EDITOR_OK) ctrlEnable false;
        } else {
            ((call RadioChannels_fnc_channels) select _channel) params ["_shortName", "_longName", "_radio", "", ["_shared", false]];
            (_display displayCtrl IDC_EDITOR_TITLE) ctrlSetText "Edit channel";
            (_display displayCtrl IDC_EDITOR_SHORT) ctrlSetText _shortName;
            (_display displayCtrl IDC_EDITOR_LONG) ctrlSetText _longName;
            _ctrlRadio lbSetCurSel ((RADIO_CLASSNAMES find _radio) max 0);
            (_display displayCtrl IDC_EDITOR_SHARED) cbSetChecked _shared;
            (_display displayCtrl IDC_EDITOR_OK) ctrlEnable (trim _shortName != "");
        };
    };

    RadioChannels_fnc_openNetworkName = {
        private _display = (ctrlParent RadioChannels_ctrlGroup) createDisplay QGVAR(networkName);
        (_display displayCtrl IDC_EDITOR_SHORT) ctrlSetText ((RadioChannelArray select RadioCurrentNetwork) param [2, ""]);
    };

    // ====================================================================================

    switch (_mode) do {
        case "onLoad": {
            private _ctrlGroup = _params select 0;
            RadioChannels_ctrlGroup = _ctrlGroup;

            private _playableUnits = playableUnits;
            _playableUnits pushBackUnique player;
            cacheAllPlayerGroups = allGroups select {(units _x) findIf {_x in _playableUnits} != -1};

            RadioChannels_drafts = createHashMap;
            RadioChannels_filling = false;

            RadioChannelArray = "TMF_MissionAcre2Attributes" get3DENMissionAttribute "TMF_AcreSettings";
            if (RadioChannelArray isEqualType "") then { RadioChannelArray = call compile RadioChannelArray; };
            if (isNil "RadioChannelArray" || {!(RadioChannelArray isEqualType [])}) then { RadioChannelArray = []; };

            // Sides are saved as numbers
            private _fnc_toSide = {
                _this apply {if (_x isEqualType 0) then {_x call COMMON_FNC(numToSide)} else {_x}}
            };
            {
                _x params [["_conds", []], ["_channels", []]];
                _x set [0, _conds call _fnc_toSide];
                _x set [1, _channels];
                { _x set [3, (_x param [3, []]) call _fnc_toSide]; } forEach _channels;
            } forEach RadioChannelArray;

            RadioCurrentNetwork = [-1, 0] select (RadioChannelArray isNotEqualTo []);
            RadioChannels_currentChannel = 0;

            _ctrlGroup ctrlAddEventHandler ["SetFocus", {with uiNamespace do {RadioChannels_ctrlGroup = _this select 0;};}];
            (_ctrlGroup controlsGroupCtrl IDC_TREE) ctrlAddEventHandler ["KeyDown", {['keyDown', _this] call (uiNamespace getVariable 'RadioChannels_script')}];

            RadioChannels_treeBuilt = nil;
            RadioChannels_search = "";
            call RadioChannels_fnc_updateSearchIcon;
            [""] call RadioChannels_fnc_buildTree;
            call RadioChannels_fnc_refreshAll;
        };

        case "attributeLoad": {
            // Done in onLoad
        };

        case "attributeSave": {
            if (isNil "RadioChannelArray") exitWith {
                _return = "TMF_MissionAcre2Attributes" get3DENMissionAttribute "TMF_AcreSettings";
            };
            {
                _x params ["", "_attribute"];
                _y params ["_entity", "_value"];
                if ((_entity get3DENAttribute _attribute) isNotEqualTo [_value]) then {
                    _entity set3DENAttribute [_attribute, _value];
                };
            } forEach (uiNamespace getVariable ["RadioChannels_drafts", createHashMap]);
            RadioChannels_drafts = createHashMap;

            // Sides are saved as numbers. A network without a name is saved as before, as [conditions, channels].
            private _fnc_toNum = {
                _this apply {if (_x isEqualType west) then {_x call COMMON_FNC(sideToNum)} else {_x}}
            };
            private _array = +RadioChannelArray;
            {
                _x set [0, (_x select 0) call _fnc_toNum];
                { _x set [3, (_x param [3, []]) call _fnc_toNum]; } forEach (_x select 1);
                if (count _x > 2 && {(_x select 2) isEqualTo ""}) then { _x resize 2; };
            } forEach _array;
            _return = str _array;
        };

        case "networkComboChanged": {
            if (RadioChannels_filling) exitWith {};
            _params params ["", "_index"];
            if (_index < 0 || {_index >= count RadioChannelArray}) exitWith {};
            RadioCurrentNetwork = _index;
            RadioChannels_currentChannel = 0;
            call RadioChannels_fnc_refreshChannels;
            call RadioChannels_fnc_updateTree;
        };

        case "networkNewClick": {
            call RadioChannels_fnc_newNetwork;
            call RadioChannels_fnc_refreshAll;
            call RadioChannels_fnc_openNetworkName;
        };

        case "networkRenameClick": {
            if (RadioCurrentNetwork < 0) exitWith {};
            call RadioChannels_fnc_openNetworkName;
        };

        case "networkNameOk": {
            _params params ["_display"];
            if (RadioCurrentNetwork >= 0) then {
                (RadioChannelArray select RadioCurrentNetwork) set [2, trim ctrlText (_display displayCtrl IDC_EDITOR_SHORT)];
            };
            _display closeDisplay 1;
            call RadioChannels_fnc_refreshAll;
        };

        case "networkDeleteClick": {
            private _deleted = RadioCurrentNetwork;
            if (_deleted < 0) exitWith {};
            private _before = call RadioChannels_fnc_snapshot;
            RadioChannelArray deleteAt _deleted;
            private _entities = +cacheAllPlayerGroups;
            { _entities append (units _x); } forEach cacheAllPlayerGroups;
            // Groups and units keep their network by index, so move the later ones down
            {
                private _network = [_x, "TMF_Network"] call RadioChannels_fnc_getAttr;
                if (_network == _deleted) then { [_x, "TMF_Network", -1] call RadioChannels_fnc_setAttr; };
                if (_network > _deleted) then { [_x, "TMF_Network", _network - 1] call RadioChannels_fnc_setAttr; };
            } forEach _entities;
            private _mapping = [];
            for "_i" from 0 to _deleted do { _mapping pushBack ([_i, -99] select (_i == _deleted)); }; // -99: its channels are gone
            for "_i" from _deleted to (count RadioChannelArray - 1) do { _mapping pushBack _i; };
            [_before, _mapping] call RadioChannels_fnc_clearMoved;
            RadioCurrentNetwork = (_deleted min (count RadioChannelArray - 1));
            RadioChannels_currentChannel = 0;
            call RadioChannels_fnc_refreshAll;
        };

        case "channelSelChanged": {
            if (RadioChannels_filling) exitWith {};
            _params params ["", "_row"];
            if ((call RadioChannels_fnc_channels) isEqualTo []) exitWith {};
            RadioChannels_currentChannel = _row;
            call RadioChannels_fnc_updateButtons;
            call RadioChannels_fnc_updateTree;
        };

        case "channelAddClick": {
            if (RadioCurrentNetwork < 0) exitWith {};
            [-1] call RadioChannels_fnc_openChannelEditor;
        };

        case "channelEditClick": {
            if (RadioChannels_currentChannel < 0) exitWith {};
            [RadioChannels_currentChannel] call RadioChannels_fnc_openChannelEditor;
        };

        case "channelEditorOk": {
            _params params ["_display"];
            private _shortName = trim ctrlText (_display displayCtrl IDC_EDITOR_SHORT);
            if (_shortName == "") exitWith {};
            private _radio = RADIO_CLASSNAMES select ((lbCurSel (_display displayCtrl IDC_EDITOR_RADIO)) max 0);
            private _longName = trim ctrlText (_display displayCtrl IDC_EDITOR_LONG);
            private _shared = cbChecked (_display displayCtrl IDC_EDITOR_SHARED);
            private _channels = call RadioChannels_fnc_channels;
            if (RadioChannels_editChannel == -1) then {
                RadioChannels_currentChannel = _channels pushBack [_shortName, _longName, _radio, [], _shared];
            } else {
                private _channel = _channels select RadioChannels_editChannel;
                _channel set [0, _shortName];
                _channel set [1, _longName];
                _channel set [2, _radio];
                _channel set [4, _shared];
            };
            _display closeDisplay 1;
            call RadioChannels_fnc_refreshAll;
        };

        case "channelDelClick": {
            private _deleted = RadioChannels_currentChannel;
            if (_deleted < 0) exitWith {};
            private _channels = call RadioChannels_fnc_channels;
            private _mapping = [];
            for "_i" from 0 to (count _channels - 1) do { _mapping pushBack ([[_i, _i - 1] select (_i > _deleted), -1] select (_i == _deleted)); };
            _channels deleteAt _deleted;
            [RadioCurrentNetwork, _mapping] call RadioChannels_fnc_remapChannels;
            call RadioChannels_fnc_refreshAll;
        };

        case "channelUp";
        case "channelDown": {
            private _from = RadioChannels_currentChannel;
            private _to = _from + ([1, -1] select (_mode == "channelUp"));
            private _channels = call RadioChannels_fnc_channels;
            if (_from < 0 || {_to < 0} || {_to >= count _channels}) exitWith {};
            private _channel = _channels select _from;
            _channels set [_from, _channels select _to];
            _channels set [_to, _channel];
            private _mapping = [];
            for "_i" from 0 to (count _channels - 1) do { _mapping pushBack _i; };
            _mapping set [_from, _to];
            _mapping set [_to, _from];
            [RadioCurrentNetwork, _mapping] call RadioChannels_fnc_remapChannels;
            RadioChannels_currentChannel = _to;
            call RadioChannels_fnc_refreshChannels;
            call RadioChannels_fnc_updateTree;
        };

        case "channelTreeGive": {
            [false] call RadioChannels_fnc_give;
            call RadioChannels_fnc_updateTree;
        };

        case "channelTreeLeader": {
            [true] call RadioChannels_fnc_give;
            call RadioChannels_fnc_updateTree;
        };

        case "channelTreeRemove": {
            call RadioChannels_fnc_remove;
            call RadioChannels_fnc_updateTree;
        };

        case "treeNetworkChanged": {
            if (RadioChannels_filling) exitWith {};
            _params params ["_ctrlCombo", "_index"];
            private _network = _ctrlCombo lbValue _index;
            RadioChannels_filling = true;
            _ctrlCombo lbSetCurSel 0;
            RadioChannels_filling = false;
            if (_network == NETWORK_PLACEHOLDER) exitWith {};
            if ((call RadioChannels_fnc_selectedNodes) isEqualTo []) exitWith {};
            if (_network == NETWORK_NEW) then {
                _network = call RadioChannels_fnc_newNetwork;
            };
            [_network] call RadioChannels_fnc_setNetwork;
            call RadioChannels_fnc_refreshAll;
        };

        case "searchChanged": {
            _params params ["", "_text"];
            if (_text isEqualTo RadioChannels_search) exitWith {};
            RadioChannels_search = _text;
            call RadioChannels_fnc_updateSearchIcon;
            [_text] call RadioChannels_fnc_buildTree;
            call RadioChannels_fnc_updateTree;
        };

        case "searchClear": {
            (RadioChannels_ctrlGroup controlsGroupCtrl IDC_TREE_SEARCH) ctrlSetText "";
            RadioChannels_search = "";
            call RadioChannels_fnc_updateSearchIcon;
            [""] call RadioChannels_fnc_buildTree;
            call RadioChannels_fnc_updateTree;
        };

        case "keyDown": {
            _params params ["", "_key", "_shift", "_ctrl", "_alt"];
            if (_shift || _ctrl || _alt) exitWith {};
            private _number = [DIK_1, DIK_2, DIK_3, DIK_4, DIK_5, DIK_6, DIK_7, DIK_8, DIK_9] find _key;
            if (_number != -1) exitWith {
                if (_number < count RadioChannelArray) then {
                    [_number] call RadioChannels_fnc_setNetwork;
                    call RadioChannels_fnc_refreshAll;
                };
                _return = true;
            };
            if (_key == DIK_0) exitWith {
                [-1] call RadioChannels_fnc_setNetwork;
                call RadioChannels_fnc_refreshAll;
                _return = true;
            };
            if (_key == DIK_DELETE) exitWith {
                call RadioChannels_fnc_remove;
                call RadioChannels_fnc_updateTree;
                _return = true;
            };
        };
    };
};

_return
