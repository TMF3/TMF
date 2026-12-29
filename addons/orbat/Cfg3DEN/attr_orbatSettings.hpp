// Layout of the ORBAT window, in grid units
// ORBAT_W: width from x = SIZE_M to the right edge. ORBAT_TREE_Y is in rows
#define ORBAT_W (ATTRIBUTE_TITLE_W + ATTRIBUTE_CONTENT_W - SIZE_M)
#define ORBAT_GAP 1
#define ORBAT_BUTTON_W ((ORBAT_W - 3 * ORBAT_GAP) / 4)
#define ORBAT_ARROW_W (1.2 * SIZE_M)
#define ORBAT_TREE_Y 3.75
#define ORBAT_HALF_W ((ORBAT_W - ORBAT_GAP) / 2)
#define ORBAT_ICON_W SIZE_M

class ORBATSettings : Toolbox
{
    scriptName = "ORBATSettings";
    scriptPath = "TMF_orbat";
    onLoad = "['onLoad',_this,'ORBATSettings','TMF_orbat',false] call (uinamespace getvariable 'BIS_fnc_initDisplay');"; // 3rd param is the path PATH\scriptName.sqf

    attributeLoad = "['attributeLoad',_this] call (uinamespace getvariable 'ORBATSettings_script');";
    attributeSave = "['attributeSave',_this] call (uinamespace getvariable 'ORBATSettings_script');";

    w = QUOTE((ATTRIBUTE_TITLE_W + ATTRIBUTE_CONTENT_W) * GRID_W);
    h = QUOTE(25 * SIZE_M * GRID_H); //20
    class Controls
    {
        class LangTitle : ctrlStatic
        {
            text = "Split ORBATs by:";
            style = ST_RIGHT;
            w = QUOTE(ATTRIBUTE_TITLE_W * GRID_W);
            h = QUOTE(1 * SIZE_M * GRID_H);
            y = 0;
            x = 0;
            colorBackground[] = {0,0,0,0};
            tooltip = "Use this to control whether group markers are shared with everyone on the same faction or instead on the same side. The hierarchy is converted when you change this, and you are asked first.";
        };
        class Value: ctrlToolbox
        {
            idc = 100;
            x = QUOTE(ATTRIBUTE_TITLE_W * GRID_W);
            w = QUOTE(ATTRIBUTE_CONTENT_W * GRID_W);
            style = ST_CENTER + ST_KEEP_ASPECT_RATIO; //ST_PICTURE +
            y = 0;
            h = QUOTE(1 * SIZE_M * GRID_H);
            rows = 1;
            columns = 2;
            strings[] = {"Side", "Faction"};
            tooltips[] = {"Side", "Faction"};
            values[] = {0, 1};

            onToolboxSelChanged = "['orbatBinChanged',_this] call (uinamespace getvariable 'ORBATSettings_script');"; // missionnamespace setvariable ['Rank_value',_this select 1];
        };
        class orbatBinCombo : ctrlCombo
        {
            idc = 101;
            x = QUOTE(SIZE_M * GRID_W);
            y = QUOTE(1.25 * SIZE_M * GRID_H);
            w = QUOTE(ORBAT_HALF_W * GRID_W);
            h = QUOTE(SIZE_M * GRID_H);
            onLBSelChanged = "['orbatComboChanged',_this] call (uinamespace getvariable 'ORBATSettings_script');";
            tooltip = "The side or faction whose ORBAT you are editing. Only sides and factions with playable units are listed.";
        };

        // Search next to the side/faction dropdown, filters as you type
        class TreeSearch : ctrlEdit
        {
            idc = 129;
            x = QUOTE((SIZE_M + ORBAT_HALF_W + ORBAT_GAP) * GRID_W);
            y = QUOTE(1.25 * SIZE_M * GRID_H);
            w = QUOTE((ORBAT_HALF_W - ORBAT_ICON_W - ORBAT_GAP) * GRID_W);
            h = QUOTE(SIZE_M * GRID_H);
            onEditChanged = "['searchChanged',_this] call (uinamespace getvariable 'ORBATSettings_script');";
            tooltip = "Search the ORBAT. A match shows everything under it.";
        };
        class TreeSearchClear : ctrlButtonPictureKeepAspect
        {
            idc = 130;
            text = "\a3\3DEN\Data\Displays\Display3DEN\search_start_ca.paa"; // Becomes the clear button once there is text, see fn_updateSearchIcon
            x = QUOTE((SIZE_M + ORBAT_W - ORBAT_ICON_W) * GRID_W);
            y = QUOTE(1.25 * SIZE_M * GRID_H);
            w = QUOTE(ORBAT_ICON_W * GRID_W);
            h = QUOTE(SIZE_M * GRID_H);
            colorBackground[] = {0,0,0,0.3};
            colorBackgroundActive[] = {1,1,1,0.15};
            colorFocused[] = {0,0,0,0.3};
            colorText[] = {1,1,1,0.8};
            colorTextActive[] = {1,1,1,1};
            onButtonClick = "['searchClear',_this] call (uinamespace getvariable 'ORBATSettings_script');";
            tooltip = "Type in the box to search";
        };

        class TreeMove : ctrlButton
        {
            idc = 104;
            text = "Move";
            x = QUOTE(SIZE_M * GRID_W);
            y = QUOTE(2.5 * SIZE_M * GRID_H);
            w = QUOTE(ORBAT_BUTTON_W * GRID_W);
            h = QUOTE(SIZE_M * GRID_H);
            onButtonClick = "['treeMoveClick',_this] call (uinamespace getvariable 'ORBATSettings_script');";
            tooltip = "Move the selected elements to a new parent. Hold Ctrl or Shift to select several";
        };
        class TreeAdd : TreeMove
        {
            idc = 105;
            text = "Add";
            x = QUOTE((SIZE_M + 1 * (ORBAT_BUTTON_W + ORBAT_GAP)) * GRID_W);
            onButtonClick = "['treeAddClick',_this] call (uinamespace getvariable 'ORBATSettings_script');";
            tooltip = "Add a new virtual element as a child of the selected element. You can not create a virtual element on a real group.";
        };
        class TreeEdit : TreeMove
        {
            idc = 106;
            text = "Edit";
            x = QUOTE((SIZE_M + 2 * (ORBAT_BUTTON_W + ORBAT_GAP)) * GRID_W);
            onButtonClick = "['treeEditClick',_this] call (uinamespace getvariable 'ORBATSettings_script');";
            tooltip = "Edit the orbat settings for the selected element";
        };
        class TreeDel : TreeMove
        {
            idc = 107;
            text = "Delete";
            x = QUOTE((SIZE_M + 3 * (ORBAT_BUTTON_W + ORBAT_GAP)) * GRID_W);
            onButtonClick = "['treeDelClick',_this] call (uinamespace getvariable 'ORBATSettings_script');";
            tooltip = "Delete the virtual element. This will not delete real groups";
        };
        class OrbatTree : ctrlTree
        {
            idc = 102;
            x = QUOTE(SIZE_M * GRID_W);
            y = QUOTE(ORBAT_TREE_Y * SIZE_M * GRID_H);
            w = QUOTE((ORBAT_W - ORBAT_ARROW_W - ORBAT_GAP) * GRID_W);
            h = QUOTE((24 - ORBAT_TREE_Y) * SIZE_M * GRID_H);
            multiselectEnabled = 1;
            disableKeyboardSearch = 1;
            colorDisabled[] = {1,1,1,0.25};
            action = "['treeClick',_this] call (uinamespace getvariable 'ORBATSettings_script');";
            onTreeDblClick = "['treeDoubleClick',_this] call (uinamespace getvariable 'ORBATSettings_script');";
            colorBackground[] = {0,0,0,0.3};
        };

        // Column of arrows right next to the tree
        class TreeTop : ctrlButtonPictureKeepAspect
        {
            idc = 124;
            text = "\x\tmf\addons\orbat\ui\arrow_top_ca.paa";
            x = QUOTE((SIZE_M + ORBAT_W - ORBAT_ARROW_W) * GRID_W);
            y = QUOTE(ORBAT_TREE_Y * SIZE_M * GRID_H);
            w = QUOTE(ORBAT_ARROW_W * GRID_W);
            h = QUOTE(ORBAT_ARROW_W * GRID_H);
            colorBackground[] = {0,0,0,0.3}; // Same as the tree, so the arrows don't outshine it
            colorBackgroundActive[] = {1,1,1,0.15};
            colorFocused[] = {0,0,0,0.3};
            colorText[] = {1,1,1,0.8};
            colorTextActive[] = {1,1,1,1};
            onButtonClick = "['moveTop',_this] call (uinamespace getvariable 'ORBATSettings_script');";
            tooltip = "Move the selected entries to the top.";
        };
        class TreeUp : TreeTop
        {
            idc = 125;
            text = "\a3\ui_f\data\gui\Rsc\RscDisplayMultiplayer\arrow_up_ca.paa";
            y = QUOTE(ORBAT_TREE_Y * SIZE_M * GRID_H + 1 * (ORBAT_ARROW_W + ORBAT_GAP) * GRID_H);
            onButtonClick = "['moveUp',_this] call (uinamespace getvariable 'ORBATSettings_script');";
            tooltip = "Move the selected entries up.";
        };
        class TreeDown : TreeTop
        {
            idc = 126;
            text = "\a3\ui_f\data\gui\Rsc\RscDisplayMultiplayer\arrow_down_ca.paa";
            y = QUOTE(ORBAT_TREE_Y * SIZE_M * GRID_H + 2 * (ORBAT_ARROW_W + ORBAT_GAP) * GRID_H);
            onButtonClick = "['moveDown',_this] call (uinamespace getvariable 'ORBATSettings_script');";
            tooltip = "Move the selected entries down.";
        };
        class TreeBottom : TreeTop
        {
            idc = 127;
            text = "\x\tmf\addons\orbat\ui\arrow_bottom_ca.paa";
            y = QUOTE(ORBAT_TREE_Y * SIZE_M * GRID_H + 3 * (ORBAT_ARROW_W + ORBAT_GAP) * GRID_H);
            onButtonClick = "['moveBottom',_this] call (uinamespace getvariable 'ORBATSettings_script');";
            tooltip = "Move the selected entries to the bottom.";
        };

        // Opens the Find & Replace window, at the bottom of the arrow column
        class TreeRename : TreeTop
        {
            idc = 128;
            text = "\a3\3DEN\Data\Displays\Display3DEN\PanelRight\customcomposition_edit_ca.paa"; // Not the magnifier, which the search box uses
            y = QUOTE((24 * SIZE_M - ORBAT_ARROW_W) * GRID_H);
            onButtonClick = "(ctrlParent (_this select 0)) createDisplay 'tmf_orbat_renamer';";
            tooltip = "Find & Replace in group callsigns and unit role descriptions, e.g. 'NATO' with 'US Army'.";
        };

        //Move GUI
        class MoveTitle : LangTitle
        {
            idc = 120;
            text = "Select the new parent (double click)";
            w = QUOTE(ORBAT_HALF_W * GRID_W);
            x = QUOTE(SIZE_M * GRID_W);
            style = ST_LEFT;
            y = QUOTE(1.25 * SIZE_M * GRID_H);
            tooltip = "Hierarchy tree of ORBAT";
        };

        class MoveSearch : TreeSearch
        {
            idc = 131;
            onEditChanged = "['moveSearchChanged',_this] call (uinamespace getvariable 'ORBATSettings_script');";
            tooltip = "Search for the new parent";
        };
        class MoveSearchClear : TreeSearchClear
        {
            idc = 132;
            onButtonClick = "['moveSearchClear',_this] call (uinamespace getvariable 'ORBATSettings_script');";
        };

        class MoveTree : ctrlTree
        {
            idc = 108;
            x = QUOTE(SIZE_M * GRID_W);
            w = QUOTE(ORBAT_W * GRID_W);
            y = QUOTE(2.5 * SIZE_M * GRID_H);
            h = QUOTE(21 * SIZE_M * GRID_H);
            multiselectEnabled = 0; // Only one new parent
            disableKeyboardSearch = 1;
            colorDisabled[] = {1,1,1,0.25};
            onTreeDblClick = "['moveTreeDoubleClick',_this] call (uinamespace getvariable 'ORBATSettings_script');";
            colorBackground[] = {0,0,0,0.3};
        };
        class moveOrbatCancel : TreeMove
        {
            idc = 121;
            text = "Cancel";
            y = QUOTE(24 * SIZE_M * GRID_H);
            x = QUOTE((SIZE_M + ORBAT_W - ORBAT_BUTTON_W) * GRID_W);
            onButtonClick = "['editOrbatEntryClickCancel',_this] call (uinamespace getvariable 'ORBATSettings_script');";
            tooltip = "Cancel moving the element.";
        };

        //Edit/Add GUI
        class EditTitle : LangTitle
        {
            idc = 109;
            text = "Add/Edit heirarchy piece:";
            x = QUOTE(SIZE_M * GRID_W);
            style = ST_LEFT;
            y = QUOTE(3 * SIZE_M * GRID_H);
            tooltip = "Hierarchy tree of ORBAT";
        };
        class GmTitle: ctrlStatic
        {
            idc = 110;
            x = 0;
            w = QUOTE(ATTRIBUTE_TITLE_W * GRID_W);
            h = QUOTE(SIZE_M * GRID_H);
            y = QUOTE(4 * SIZE_M * GRID_H);
            colorBackground[] = {0,0,0,0};
            style = ST_RIGHT;
            text = "Marker icon";
            tooltip = "Choose icon to use for this group. Use the empty icon to not use an icon";
        };
        class Icon: ctrlToolbox
        {
            idc = 111;
            x = QUOTE(ATTRIBUTE_TITLE_W * GRID_W);
            w = QUOTE(ATTRIBUTE_CONTENT_W * GRID_W);
            style = ST_CENTER + ST_PICTURE + ST_KEEP_ASPECT_RATIO;
            h = QUOTE(12.25 * SIZE_M * GRID_H);
            y = QUOTE(4 * SIZE_M * GRID_H);
            rows = 7;
            columns = 7;
            strings[] = {GROUP_MARKER_PREVIEW};
            tooltips[] = {GROUP_MARKER_DESCRIPTIONS};
            values[] = {GROUP_MARKER_POSTFIX};

            onToolboxSelChanged = ""; // missionnamespace setvariable ['Rank_value',_this select 1];
        };


        // Colours
        class ColourTitle: GmTitle
        {
            idc = 112;
            y = QUOTE((4+12.25+0.15) * SIZE_M * GRID_H);
            text = "Marker colour";
            tooltip = "Select the colour to use for the marker";
        };
        class ColourValue: ctrlToolbox
        {
            idc = 113;
            x = QUOTE(ATTRIBUTE_TITLE_W * GRID_W);
            w = QUOTE(ATTRIBUTE_CONTENT_W * GRID_W);
            style = ST_CENTER + ST_PICTURE + ST_KEEP_ASPECT_RATIO;
            y = QUOTE((4+12.25+0.15) * SIZE_M * GRID_H);
            h = QUOTE(1.75 * SIZE_M * GRID_H);

            rows = 1;
            columns = 7;
            strings[] = {
                "x\tmf\addons\orbat\textures\yellow_blank.paa",
                "x\tmf\addons\orbat\textures\blue_blank.paa",
                "x\tmf\addons\orbat\textures\green_blank.paa",
                "x\tmf\addons\orbat\textures\red_blank.paa",
                "x\tmf\addons\orbat\textures\orange_blank.paa",
                "x\tmf\addons\orbat\textures\gray_blank.paa",
                "x\tmf\addons\orbat\textures\purple_blank.paa"
            };
            tooltips[] = {
                "Yellow",
                "Blue",
                "Green",
                "Red",
                "Orange",
                "Gray",
                "Purple"
            };
            values[] = {
                "yellow",
                "blue",
                "green",
                "red",
                "orange",
                "gray",
                "purple"
            };

            onToolboxSelChanged = ""; // missionnamespace setvariable ['Rank_value',_this select 1];
        };
        // MARKER TEXT
        class MarkerTitle: GmTitle
        {
            idc = 114;
            y = QUOTE((4+14+0.3) * SIZE_M * GRID_H);
            text = "Marker text";
            tooltip = "Text to display alongside the marker. This should ideally be a short string e.g. 'A'";
        };
        class EditMarkerTitleValue : ctrlEdit
        {
            y = QUOTE((4+14+0.3) * SIZE_M * GRID_H);
            idc = 115;
            x = QUOTE(ATTRIBUTE_TITLE_W * GRID_W);
            w = QUOTE(ATTRIBUTE_CONTENT_W * GRID_W);
            h = QUOTE(SIZE_M * GRID_H);
        };
        class FullTitle: MarkerTitle
        {
            idc = 122;
            y = QUOTE((4+15+0.45) * SIZE_M * GRID_H);
            text = "Briefing text";
            tooltip = "Text to display for this entry in the briefing. E.g. 'Alpha Squad', '1st Platoon'";
        };
        class EditFullTitleValue : EditMarkerTitleValue
        {
            y = QUOTE((4+15+0.45) * SIZE_M * GRID_H);
            idc = 123;
            x = QUOTE(ATTRIBUTE_TITLE_W * GRID_W);
        };
        // Size
        class sizeTitle: GmTitle
        {
            idc = 116;
            y = QUOTE((4+16+0.6) * SIZE_M * GRID_H);
            text = "Marker size modifier";
            tooltip = "Size modifier";
        };
        class sizeValue: ctrlToolbox
        {
            idc = 117;
            x = QUOTE(ATTRIBUTE_TITLE_W * GRID_W);
            w = QUOTE(ATTRIBUTE_CONTENT_W * GRID_W);
            style = ST_CENTER + ST_PICTURE + ST_KEEP_ASPECT_RATIO;
            y = QUOTE((4+16+0.6) * SIZE_M * GRID_H);
            h = QUOTE(1.75 * SIZE_M * GRID_H);
            colorBackground[] = {1,1,1,0.3};

            rows = 1;
            columns = 6;
            strings[] = {
                "x\tmf\addons\orbat\textures\empty.paa",
                "x\tmf\addons\orbat\textures\modif_o.paa",
                "x\tmf\addons\orbat\textures\modif_dot.paa",
                "x\tmf\addons\orbat\textures\modif_2dot.paa",
                "x\tmf\addons\orbat\textures\modif_3dot.paa",
                "x\tmf\addons\orbat\textures\modif_company.paa"
            };
            tooltips[] = {"None",
                "Fireteam (~3-6 soldiers)",
                "Squad (~7-14 soldiers)",
                "Half Platoon (US Section) (~14-21 soldiers)",
                "Platoon (~22-50 soldiers)",
                "Company (~60-150 soldiers)"
            };
            values[] = {
                "",
                "x\tmf\addons\orbat\textures\modif_o.paa",
                "x\tmf\addons\orbat\textures\modif_dot.paa",
                "x\tmf\addons\orbat\textures\modif_2dot.paa",
                "x\tmf\addons\orbat\textures\modif_3dot.paa",
                "x\tmf\addons\orbat\textures\modif_company.paa"
            };

            onToolboxSelChanged = ""; // missionnamespace setvariable ['Rank_value',_this select 1];
        };

        class EditOrbatEntryOk : ctrlButton
        {
            idc = 118;
            text = "Ok";
            y = QUOTE(23.5 * SIZE_M * GRID_H);
            w = QUOTE(ORBAT_BUTTON_W * GRID_W);
            x = QUOTE((SIZE_M + ORBAT_W - 2 * ORBAT_BUTTON_W - ORBAT_GAP) * GRID_W);
            h = QUOTE(SIZE_M * GRID_H);
            onButtonClick = "['editOrbatEntryClickOkay',_this] call (uinamespace getvariable 'ORBATSettings_script');";
        };
        class EditOrbatEntryCancel : EditOrbatEntryOk
        {
            idc = 119;
            text = "Cancel";
            x = QUOTE((SIZE_M + ORBAT_W - ORBAT_BUTTON_W) * GRID_W);
            onButtonClick = "['editOrbatEntryClickCancel',_this] call (uinamespace getvariable 'ORBATSettings_script');";
        };

    };
};
