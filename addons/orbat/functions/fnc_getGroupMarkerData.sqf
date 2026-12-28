#include "\x\tmf\addons\orbat\script_component.hpp"

params ["_group"];

// Only use the cached data while it is still correct, groups made during the mission get their data after they are created
private _cacheKey = [
    _group getVariable ["TMF_groupMarker",[]],
    _group getVariable ["TMF_OrbatParent",-1],
    groupId _group,
    side _group,
    [_group] call FUNC(getFaction)
];
(_group getVariable ["TMF_groupMarker_Cached",[]]) params [["_cachedKey",[]],["_cachedData",[]]];
if (_cachedKey isNotEqualTo _cacheKey) exitWith {
    private _data = _group getVariable ["TMF_groupMarker",[]];
    if(_data isEqualType "") then {
        _data = call compile _data;
    };
    _data = +_data;
    
    private _useParentTexture = false;
    
    if (count _data == 0) then { 
        _useParentTexture = true;
    } else {
        if ((_data select 0) isEqualTo "") then {
            _useParentTexture = true;
            _data = [];
        };
    };
        
    if (_useParentTexture) then {
        private _parentData = [_group] call FUNC(findOrbatParent);
        //while {count _parentData > 0} do {

        _parentData params ["_parentMarkerData"];
        _parentMarkerData params ["","_parentMarkerShortName","_parentMarkerTexture","_parentMarkerSizeTexture"];
        if (_parentMarkerTexture != "") exitWith {
            _data = [_parentmarkerTexture,(groupId _group),""];
        }
        //  private _parentData = [_group] call FUNC(findOrbatParent);
       // };
    };
    
    if (count _data > 0) then {
        
        //Replace the icon depending on side.
        private _path = _data select 0;
        private _side = side _group;
        private _targetColor = switch (_side) do {
            case west: {"blue_"};
            case east: {"red_"};
            case resistance: {"green_"};
            default {"yellow_"};
        };
        call {
            if (_path find "yellow_" != -1) exitWith {
                private _idx = _path find "yellow_";
                _path = (_path select [0,_idx]) + _targetColor + (_path select [_idx+7]);
            };
            if (_path find "red_" != -1) exitWith {
                private _idx = _path find "red_";
                _path = (_path select [0,_idx]) + _targetColor + (_path select [_idx+4]);
            };
            if (_path find "green_" != -1) exitWith {
                private _idx = _path find "green_";
                _path = (_path select [0,_idx]) + _targetColor + (_path select [_idx+6]);
            };
             if (_path find "blue_" != -1) exitWith {
                private _idx = _path find "blue_";
                _path = (_path select [0,_idx]) + _targetColor + (_path select [_idx+5]);
            };
        };
        
        _data set [0,_path];
    };
    if (count _data > 3) then {
        _data resize 3;
    };
    _group setVariable ["TMF_groupMarker_Cached", [_cacheKey, _data]];
    _data;
};

_cachedData;
