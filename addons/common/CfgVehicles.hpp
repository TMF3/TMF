class CBA_Extended_EventHandlers_base;

class CfgVehicles {
    class Logic;
    class GVAR(hideMapObjects) : Logic {
        displayName = "[TMF] Hide Map Objects";
        class EventHandlers {
            class CBA_Extended_EventHandlers: CBA_Extended_EventHandlers_base {};
        };
    };
};
