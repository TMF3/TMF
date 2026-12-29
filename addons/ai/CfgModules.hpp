class CBA_Extended_EventHandlers_base;

class CfgVehicles
{
    class Logic;
    class Module_F: Logic
    {
        class AttributesBase
        {
            class Default;
            class Edit;
            class ModuleDescription;
        };
        class ArgumentsBaseUnits
        {
        };
        class ModuleDescription
        {
        };
        class EventHandlers;
    };
    #include "modules\area.hpp"
    #include "modules\waveSpawner.hpp"
    #include "modules\huntModule.hpp"
    #include "modules\rearm.hpp"
    #include "modules\garrison.hpp"
    #include "modules\arty.hpp"
};
