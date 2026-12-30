
#include "\a3\3DEN\UI\macros.inc"
#include "\a3\3DEN\UI\resincl.inc"

class ctrlStatic;// : ctrlDefaultText;
class ctrlListNBox;// : ctrlDefaultText;
class ctrlTree;// : ctrlDefaultText;
class ctrlEdit;// : ctrlDefaultText;
class ctrlCombo;
class ctrlButton;
class ctrlButtonPictureKeepAspect;



class CfgScriptPaths 
{
    TMF_acre2 = "x\tmf\addons\acre2\ui_scripts\"; //"
};

class Cfg3DEN
{
    class Mission
    {
        class TMF_MissionAcre2Attributes // Custom section class, everything inside will be opened in one window (MySection)
        {
            displayName = "ACRE2 attributes"; // Text visible in the window title as "Edit <displayName>"
            //display = "Display3DENEditAttributesPreview"; // Optional - display for attributes window. Must have the same structure and IDCs as the default Display3DENEditAttributes
            class AttributeCategories
            {
                class TMF_AcreGeneralSettings
                {
                    displayName = "TMF: General ACRE2 settings"; // Category name visible in Edit Attributes window
                    collapsed = 0; // When 1, the category is collapsed by default
                    class Attributes
                    {
                        class Network_Enabled
                        {
                            property = "TMF_AcreNetworkEnabled";
                            displayName = "Enable custom networks";
                            control = "Checkbox";
                            //expression = "missionNamespace setVariable ['TMF_NetworkEnabled',_value];";
                            tooltip = "Enable the custom ACRE network and channel feature. Configure this in the 'Radios' section below. If disabled the below networks and channels will not be created.";
                            defaultValue = QUOTE(false);
                            condition = "1";
                        };
                        class Babel_Enabled
                        {
                            property = "TMF_AcreBabelEnabled";
                            displayName = "Babel enabled:";
                            control = "Checkbox";
                            //expression = "missionNamespace setVariable ['TMF_BabelEnabled',_value];";
                            tooltip = "Enable ACRE's Babel feature? Configure this is in the next section";
                            defaultValue = QUOTE(false);
                            condition = "1";
                        };
                        class Action_Radios
                        {
                            property = "TMF_AcreAddRadioActions";
                            displayName = "Action radios:";
                            control = "TMF_AcreAddRadioActions";
                            //expression = "missionNamespace setVariable ['TMF_AcreAddRadioActions',_value];";
                            tooltip = "These radios will be available for selection (via scroll wheel action) for the first 5 minutes after the player has spawned.";
                            defaultValue = "['ACRE_PRC343','ACRE_PRC148']";
                            condition = "1";
                        };
                    };
                };
                class TMF_AcreBabelSettings
                {
                    displayName = "TMF: Languages (Babel System)"; // Category name visible in Edit Attributes window
                    collapsed = 1; // When 1, the category is collapsed by default
                    class Attributes
                    {
                        class Languages
                        {
                            property = "TMF_AcreBabelSettings";
                            control = "BabelSettings";
                            //expression = "missionNamespace setVariable ['TMF_BabelArray',_value];";
                            tooltip = "";
                            defaultValue = "[]";
                            condition = "1";
                            wikiType = "[[String]]";
                        };
                    };
                };
                // The following structure is the same as the one used for entity attributes
                class TMF_AcreSettings
                {
                    displayName = "TMF: Radios"; // Category name visible in Edit Attributes window
                    collapsed = 1; // When 1, the category is collapsed by default
                    class Attributes
                    {
                        class RadioChannels
                        {
                            property = "TMF_AcreSettings";
                            control = "RadioChannels";
                            displayName = "";
                            tooltip = "";
                            //expression = "missionNamespace setVariable ['TMF_RadioArray', _value];";
                            defaultValue = "[]";
                            condition = "1";
                            wikiType = "[[String]]";
                        };
                    };
                };
            };
        };
    };
    class Group
    {
        // Categories collapsible in "Edit Attributes" window
        class AttributeCategories
        {
            // Category class, can be anything
            class TeamworkMarker
            {
                class Attributes
                {
                    class TMF_BabelLanguages
                    {
                        displayName = "Babel languages"; // Name assigned to UI control class Title
                        tooltip = ""; // Tooltip assigned to UI control class Title
                        property = "TMF_BabelLanguages"; // Unique config property name saved in SQM
                        control = "None"; // UI control base class displayed in Edit Attributes window, points to Cfg3DEN >> Attributes
                        expression = "[_this,'TMF_BabelLanguages',_value] call tmf_common_fnc_initGroupVar;";// "_this setVariable ['TMF_BabelLanguages',_value,true];";
                        wikiType = "[[String]]";
                        defaultValue = "[]";
                    };
                    class TMF_Network
                    {
                        displayName = "Radio Network"; // Name assigned to UI control class Title
                        tooltip = ""; // Tooltip assigned to UI control class Title
                        property = "TMF_Network"; // Unique config property name saved in SQM
                        control = "None"; // UI control base class displayed in Edit Attributes window, points to Cfg3DEN >> Attributes
                        expression = "[_this,'TMF_Network',_value] call tmf_common_fnc_initGroupVar;";// expression = "_this setVariable ['TMF_Network',_value,true];";
                        wikiType = "[[Number]]";
                        defaultValue = -1;                        
                    };
                    class TMF_Channellist
                    {
                        displayName = "Radio channel list"; // Name assigned to UI control class Title
                        tooltip = ""; // Tooltip assigned to UI control class Title
                        property = "TMF_Channellist"; // Unique config property name saved in SQM
                        control = "None"; // UI control base class displayed in Edit Attributes window, points to Cfg3DEN >> Attributes
                        expression = "[_this,'TMF_Channellist',_value] call tmf_common_fnc_initGroupVar;";// expression = "_this setVariable ['TMF_Channellist',_value,true];";
                        defaultValue = "[]";
                        wikiType = "[[String]]";
                    };
                    class TMF_ChannellistLeader
                    {
                        displayName = "Leader radio channel list"; // Name assigned to UI control class Title
                        tooltip = ""; // Tooltip assigned to UI control class Title
                        property = "TMF_ChannellistLeader"; // Unique config property name saved in SQM
                        control = "None"; // UI control base class displayed in Edit Attributes window, points to Cfg3DEN >> Attributes
                        expression = "[_this,'TMF_ChannellistLeader',_value] call tmf_common_fnc_initGroupVar;";// expression = "_this setVariable ['TMF_ChannellistLeader',_value,true];";
                        defaultValue = "[]";
                        wikiType = "[[String]]";
                    };
                };
            };
        };
    };
    // Configuration of all objects
    class Object
    {
        // Categories collapsible in "Edit Attributes" window
        class AttributeCategories
        {
            // Category class, can be anything
            class TeamworkMarker
            {
                //displayName = "TMF: Marker"; // Category name visible in Edit Attributes window
                //collapsed = 1; // When 1, the category is collapsed by default
                class Attributes
                {
                    class TMF_Network
                    {
                        displayName = "Radio Network"; // Name assigned to UI control class Title
                        tooltip = ""; // Tooltip assigned to UI control class Title
                        property = "TMF_Network"; // Unique config property name saved in SQM
                        control = "None"; // UI control base class displayed in Edit Attributes window, points to Cfg3DEN >> Attributes
                        expression = "_this setVariable ['TMF_Network',_value,true];";
                        wikiType = "[[Number]]";
                        defaultValue = -1;
                        condition = "objectBrain"; // Condition for attribute to appear (see the table below)
                    };
                    class TMF_Channellist
                    {
                        displayName = "Radio channel list"; // Name assigned to UI control class Title
                        tooltip = ""; // Tooltip assigned to UI control class Title
                        property = "TMF_Channellist"; // Unique config property name saved in SQM
                        control = "None"; // UI control base class displayed in Edit Attributes window, points to Cfg3DEN >> Attributes
                        expression = "_this setVariable ['TMF_Channellist',_value,true];";
                        defaultValue = "[]";
                        wikiType = "[[String]]";
                        condition = "objectBrain"; // Condition for attribute to appear (see the table below)
                    };
                    class TMF_BabelLanguages
                    {
                        displayName = "Babel languages"; // Name assigned to UI control class Title
                        tooltip = ""; // Tooltip assigned to UI control class Title
                        property = "TMF_BabelLanguages"; // Unique config property name saved in SQM
                        control = "None"; // UI control base class displayed in Edit Attributes window, points to Cfg3DEN >> Attributes
                        expression = "_this setVariable ['TMF_BabelLanguages',_value,true];";
                        wikiType = "[[String]]";
                        defaultValue = "[]";
                        condition = "objectBrain"; // Condition for attribute to appear (see the table below)
                    };
                };
            };
        };
    };

    class Attributes
    {
        class Toolbox; //class Toolbox: Title
        
        class TMF_AcreAddRadioActions : Toolbox {
            scriptName = "AcreAddRadioActions";
            scriptPath = "TMF_acre2";
            onLoad = "['onLoad',_this,'AcreAddRadioActions','TMF_acre2',false] call (uinamespace getvariable 'BIS_fnc_initDisplay');"; // 3rd param is the path PATH\scriptName.sqf
            onUnload = "['onUnload',_this,'AcreAddRadioActions','TMF_acre2',false] call (uinamespace getvariable 'BIS_fnc_initDisplay');";
            
            attributeLoad = "['attributeLoad',_this] call (uinamespace getvariable 'AcreAddRadioActions_script');";
            attributeSave = "['attributeSave',_this] call (uinamespace getvariable 'AcreAddRadioActions_script');";
            
            w = QUOTE((ATTRIBUTE_TITLE_W + ATTRIBUTE_CONTENT_W) * GRID_W);
            h = QUOTE(6 * SIZE_M * GRID_H);
            class Controls
            {
                class ActionTitle : ctrlStatic
                {
                    text = "Radios available via action:";
                    style = ST_RIGHT;
                    w = QUOTE(ATTRIBUTE_TITLE_W * GRID_W);
                    x = 0;
                    h = QUOTE(1 * SIZE_M * GRID_H);                    
                    y = 0;
                    colorBackground[] = {0,0,0,0};
                    tooltip = "These radios will be available for selection (via scroll wheel action) for the first 5 minutes after the player has spawned.";
                };
                class ActionListBackground : ctrlStatic
                {
                    idc = 313208;
                    x = QUOTE((ATTRIBUTE_TITLE_W) * GRID_W);
                    y = QUOTE(0 * SIZE_M * GRID_H);
                    w = QUOTE(((ATTRIBUTE_CONTENT_W) - SIZE_M ) * GRID_W); //(ATTRIBUTE_TITLE_W + ATTRIBUTE_CONTENT_W - SIZE_M) * GRID_W;
                    h = QUOTE(6 * SIZE_M * GRID_H);
                    colorBackground[] = {0.33,0.33,0.33,1};
                };
                class ActionList: ctrlListNBox
                {
                    idc = 101;
                    x = QUOTE((ATTRIBUTE_TITLE_W) * GRID_W);
                    y = QUOTE(0 * SIZE_M * GRID_H);
                    w = QUOTE(((ATTRIBUTE_CONTENT_W) - SIZE_M ) * GRID_W); //(ATTRIBUTE_TITLE_W + ATTRIBUTE_CONTENT_W - SIZE_M) * GRID_W;
                    h = QUOTE(6 * SIZE_M * GRID_H);
                    drawSideArrows = 0;//1;
                    idcLeft = -1;
                    idcRight = -1;
                    columns[] = {0,0}; //0.05,0.15,0.85};
                    disableOverflow = 1;
                };

            };
        };
        
        #include "attr_babelSettings.hpp"
        #include "attr_radioChannels.hpp"
        
    };
};
