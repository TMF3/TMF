// Babel languages window, in the TMF ACRE2 Settings. Same layout as the radio window, see attr_radioChannels.hpp.
#define BABEL_W (ATTRIBUTE_TITLE_W + ATTRIBUTE_CONTENT_W - SIZE_M)
#define BABEL_GAP 1
#define BABEL_ICON_W (1.2 * SIZE_M)
#define BABEL_BUTTON3_W ((BABEL_W - 2 * BABEL_GAP) / 3)
#define BABEL_BUTTON2_W ((BABEL_W - BABEL_GAP) / 2)
#define BABEL_LIST_Y 1.25
#define BABEL_LIST_H 6
#define BABEL_TREE_BUTTONS_Y 7.75
#define BABEL_SEARCH_Y 9
#define BABEL_TREE_Y 10.25
#define BABEL_TREE_H 13

class BabelSettings : Toolbox
{
    scriptName = "BabelSettings";
    scriptPath = "TMF_acre2";
    onLoad = "['onLoad',_this,'BabelSettings','TMF_acre2',false] call (uinamespace getvariable 'BIS_fnc_initDisplay');"; // 3rd param is the path PATH\scriptName.sqf
    onUnload = "['onUnload',_this,'BabelSettings','TMF_acre2',false] call (uinamespace getvariable 'BIS_fnc_initDisplay');";

    attributeLoad = "['attributeLoad',_this] call (uinamespace getvariable 'BabelSettings_script');";
    attributeSave = "['attributeSave',_this] call (uinamespace getvariable 'BabelSettings_script');";

    w = QUOTE((ATTRIBUTE_TITLE_W + ATTRIBUTE_CONTENT_W) * GRID_W);
    h = QUOTE((BABEL_TREE_Y + BABEL_TREE_H + 0.25) * SIZE_M * GRID_H);

    class Controls
    {
        class LangAdd : ctrlButton
        {
            idc = 1520;
            text = "Add";
            x = QUOTE(SIZE_M * GRID_W);
            y = 0;
            w = QUOTE(BABEL_BUTTON3_W * GRID_W);
            h = QUOTE(SIZE_M * GRID_H);
            onButtonClick = "['langAddClick',_this] call (uiNamespace getVariable 'BabelSettings_script');";
            tooltip = "Add a language";
        };
        class LangEdit : LangAdd
        {
            idc = 1521;
            text = "Rename";
            x = QUOTE((SIZE_M + BABEL_BUTTON3_W + BABEL_GAP) * GRID_W);
            onButtonClick = "['langEditClick',_this] call (uiNamespace getVariable 'BabelSettings_script');";
            tooltip = "Rename the selected language. Double-clicking it does the same.";
        };
        class LangDelete : LangAdd
        {
            idc = 1522;
            text = "Delete";
            x = QUOTE((SIZE_M + 2 * (BABEL_BUTTON3_W + BABEL_GAP)) * GRID_W);
            onButtonClick = "['langDelClick',_this] call (uiNamespace getVariable 'BabelSettings_script');";
            tooltip = "Delete the selected language. Cancel undoes it.";
        };
        class List : ctrlListNBox
        {
            idc = 101;
            x = QUOTE(SIZE_M * GRID_W);
            y = QUOTE(BABEL_LIST_Y * SIZE_M * GRID_H);
            w = QUOTE((BABEL_W - BABEL_ICON_W - BABEL_GAP) * GRID_W);
            h = QUOTE(BABEL_LIST_H * SIZE_M * GRID_H);
            drawSideArrows = 0;
            idcLeft = -1;
            idcRight = -1;
            columns[] = {0, 0.6};
            disableOverflow = 1;
            colorBackground[] = {0,0,0,0.3};
            onLBSelChanged = "['langSelChanged',_this] call (uiNamespace getVariable 'BabelSettings_script');";
            onLBDblClick = "['langEditClick',_this] call (uiNamespace getVariable 'BabelSettings_script');";
        };
        class LangUp : ctrlButtonPictureKeepAspect
        {
            idc = 1530;
            text = "\a3\ui_f\data\gui\Rsc\RscDisplayMultiplayer\arrow_up_ca.paa";
            x = QUOTE((SIZE_M + BABEL_W - BABEL_ICON_W) * GRID_W);
            y = QUOTE(BABEL_LIST_Y * SIZE_M * GRID_H);
            w = QUOTE(BABEL_ICON_W * GRID_W);
            h = QUOTE(BABEL_ICON_W * GRID_H);
            colorBackground[] = {0,0,0,0.3};
            colorBackgroundActive[] = {1,1,1,0.15};
            colorFocused[] = {0,0,0,0.3};
            colorText[] = {1,1,1,0.8};
            colorTextActive[] = {1,1,1,1};
            onButtonClick = "['langUp',_this] call (uiNamespace getVariable 'BabelSettings_script');";
            tooltip = "Move the language up. A player speaks the first of their languages at the start.";
        };
        class LangDown : LangUp
        {
            idc = 1531;
            text = "\a3\ui_f\data\gui\Rsc\RscDisplayMultiplayer\arrow_down_ca.paa";
            y = QUOTE(BABEL_LIST_Y * SIZE_M * GRID_H + (BABEL_ICON_W + BABEL_GAP) * GRID_H);
            onButtonClick = "['langDown',_this] call (uiNamespace getVariable 'BabelSettings_script');";
            tooltip = "Move the language down. A player speaks the first of their languages at the start.";
        };

        class TreeGive : LangAdd
        {
            idc = 1540;
            text = "Grant";
            y = QUOTE(BABEL_TREE_BUTTONS_Y * SIZE_M * GRID_H);
            w = QUOTE(BABEL_BUTTON2_W * GRID_W);
            onButtonClick = "['langTreeGive',_this] call (uiNamespace getVariable 'BabelSettings_script');";
            tooltip = "Let everything selected below speak the selected language. Hold Ctrl or Shift to select several.";
        };
        class TreeRemove : TreeGive
        {
            idc = 1542;
            text = "Remove";
            x = QUOTE((SIZE_M + BABEL_BUTTON2_W + BABEL_GAP) * GRID_W);
            onButtonClick = "['langTreeRemove',_this] call (uiNamespace getVariable 'BabelSettings_script');";
            tooltip = "Take the selected language away from everything selected below";
        };
        class TreeSearch : ctrlEdit
        {
            idc = 1552;
            x = QUOTE(SIZE_M * GRID_W);
            y = QUOTE(BABEL_SEARCH_Y * SIZE_M * GRID_H);
            w = QUOTE((BABEL_W - BABEL_ICON_W - BABEL_GAP) * GRID_W);
            h = QUOTE(SIZE_M * GRID_H);
            onEditChanged = "['searchChanged',_this] call (uiNamespace getVariable 'BabelSettings_script');";
            tooltip = "Search by side, faction, group or role. A match shows everything under it.";
        };
        class TreeSearchClear : LangUp
        {
            idc = 1553;
            text = "\a3\3DEN\Data\Displays\Display3DEN\search_start_ca.paa";
            y = QUOTE(BABEL_SEARCH_Y * SIZE_M * GRID_H);
            h = QUOTE(SIZE_M * GRID_H);
            onButtonClick = "['searchClear',_this] call (uiNamespace getVariable 'BabelSettings_script');";
            tooltip = "Search by side, faction, group or role";
        };
        class Value : ctrlTree
        {
            idc = 189437;
            x = QUOTE(SIZE_M * GRID_W);
            y = QUOTE(BABEL_TREE_Y * SIZE_M * GRID_H);
            w = QUOTE((BABEL_W - BABEL_ICON_W - BABEL_GAP) * GRID_W);
            h = QUOTE(BABEL_TREE_H * SIZE_M * GRID_H);
            multiselectEnabled = 1;
            disableKeyboardSearch = 1;
            colorDisabled[] = {1,1,1,0.25};
            colorBackground[] = {0,0,0,0.3};
        };
        class TreeExpand : LangUp
        {
            idc = 1550;
            text = "\a3\3DEN\Data\Displays\Display3DEN\tree_expand_ca.paa";
            y = QUOTE(BABEL_TREE_Y * SIZE_M * GRID_H);
            onButtonClick = "tvExpandAll ((ctrlParentControlsGroup (_this select 0)) controlsGroupCtrl 189437);";
            tooltip = "Expand all";
        };
        class TreeCollapse : TreeExpand
        {
            idc = 1551;
            text = "\a3\3DEN\Data\Displays\Display3DEN\tree_collapse_ca.paa";
            y = QUOTE(BABEL_TREE_Y * SIZE_M * GRID_H + (BABEL_ICON_W + BABEL_GAP) * GRID_H);
            onButtonClick = "tvCollapseAll ((ctrlParentControlsGroup (_this select 0)) controlsGroupCtrl 189437);";
            tooltip = "Collapse all";
        };
    };
};
