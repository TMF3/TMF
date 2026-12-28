#include "\x\tmf\addons\spectator\script_component.hpp"
if(!([] call FUNC(isOpen))) exitWith {};
disableSerialization;
private _treeView = (uiNamespace getVariable [QGVAR(unitlist),controlNull]);

if(GVAR(clearGroups)) then {
    GVAR(clearGroups) = false;
    tvClear _treeView;
};
private _grps = allGroups select {side _x in GVAR(sides) && (units _x) findIf {alive _x} >= 0};
if (GVAR(playersOnly)) then {
   _grps = _grps arrayIntersect (playableUnits apply {group _x});
};
private _lookupGroups = _grps apply {[_x call BIS_fnc_netId, _x]};

private _toDelete = [];
private _foundGroups = [];
private _items = [];
for "_index" from 0 to (_treeView tvCount []) do {
    private _netId = _treeView tvData [_index];

    private _grpIndex = _lookupGroups findIf {(_x # 0) == _netId };
    if(_grpIndex >= 0) then {
        private _grp = ((_lookupGroups # _grpIndex) # 1);
        _foundGroups pushBack _grp;
        if(((units _grp) findIf {alive _x}) >= 0) then {
            [_grp, _index] call FUNC(updateGroupNode);
            private _deleteRows = [];
            private _listedUnits = [];
            for "_childIndex" from 0 to (_treeView tvCount [_index]) do {
                private _unitId = _treeView tvData [_index, _childIndex];
                private _unit = _unitId call BIS_fnc_objectFromNetId;
                if(!alive _unit || (group _unit) != _grp) then {
                    _deleteRows pushBack _childIndex;
                } else {
                    _listedUnits pushBack _unit;
                    private _icon = getText (configOf (vehicle _unit) >> "icon");
                    if (isText (configFile >> "CfgVehicleIcons" >> _icon )) then {
                        _icon = getText (configFile >> "CfgVehicleIcons" >> _icon );
                    };
                    _treeView tvSetPicture [[_index, _childIndex], _icon];
                }
            };
            reverse _deleteRows; // From the bottom, so the other rows keep their index
            {
                _treeView tvDelete [_index, _x];
            } forEach _deleteRows;
            // Units that joined the group, for example after a respawn
            {
                [_x, _index] call FUNC(createUnitNode);
            } forEach ((units _grp select {alive _x}) - _listedUnits);
        } else {
            _toDelete pushBack _index;
        };
    } else {
        _toDelete pushBack _index;
    };
};

reverse _toDelete;
{
    _treeView tvDelete [_x];
} forEach _toDelete;

{
    [_x] call FUNC(createGroupNode);
} forEach (_grps - _foundGroups);
