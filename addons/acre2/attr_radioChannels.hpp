// Radio networks window, in the TMF ACRE2 Settings. Same style as the ORBAT window.
// Layout in grid units. RC_W is the width from x = SIZE_M to the right edge. The *_Y and *_H values are in rows of SIZE_M.
#define RC_W (ATTRIBUTE_TITLE_W + ATTRIBUTE_CONTENT_W - SIZE_M)
#define RC_GAP 1
#define RC_ICON_W (1.2 * SIZE_M)
#define RC_BUTTON3_W ((RC_W - 2 * RC_GAP) / 3)
#define RC_BUTTON4_W ((RC_W - 3 * RC_GAP) / 4)
#define RC_LIST_Y 2.5
#define RC_LIST_H 7.5
#define RC_TREE_BUTTONS_Y 10.5
#define RC_SEARCH_Y 11.75
#define RC_TREE_Y 13
#define RC_TREE_H 13.75

class RadioChannels : Toolbox
{
    scriptName = "RadioChannels";
    scriptPath = "TMF_acre2";
    onLoad = "['onLoad',_this,'RadioChannels','TMF_acre2',false] call (uinamespace getvariable 'BIS_fnc_initDisplay');"; // 3rd param is the path PATH\scriptName.sqf
    onUnload = "['onUnload',_this,'RadioChannels','TMF_acre2',false] call (uinamespace getvariable 'BIS_fnc_initDisplay');";

    attributeLoad = "['attributeLoad', _this, _value] call (uinamespace getvariable 'RadioChannels_script');";
    attributeSave = "['attributeSave',_this] call (uinamespace getvariable 'RadioChannels_script');";

    w = QUOTE((ATTRIBUTE_TITLE_W + ATTRIBUTE_CONTENT_W) * GRID_W);
    h = QUOTE(27 * SIZE_M * GRID_H);

    class Controls
    {
        // Network row: dropdown, then New, Rename and Delete
        class NetworkCombo : ctrlCombo
        {
            idc = 1502;
            x = QUOTE(SIZE_M * GRID_W);
            y = 0;
            w = QUOTE((RC_W - 3 * (RC_ICON_W + RC_GAP)) * GRID_W);
            h = QUOTE(SIZE_M * GRID_H);
            onLBSelChanged = "['networkComboChanged',_this] call (uiNamespace getVariable 'RadioChannels_script');";
            tooltip = "The radio network you are editing. A network is a set of channels, and every player is on one network.";
        };
        class NetworkNew : ctrlButtonPictureKeepAspect
        {
            idc = 1510;
            text = "\a3\3DEN\Data\Displays\Display3DEN\PanelRight\customcomposition_add_ca.paa";
            x = QUOTE((SIZE_M + RC_W - 3 * RC_ICON_W - 2 * RC_GAP) * GRID_W);
            y = 0;
            w = QUOTE(RC_ICON_W * GRID_W);
            h = QUOTE(SIZE_M * GRID_H);
            colorBackground[] = {0,0,0,0.3};
            colorBackgroundActive[] = {1,1,1,0.15};
            colorFocused[] = {0,0,0,0.3};
            colorText[] = {1,1,1,0.8};
            colorTextActive[] = {1,1,1,1};
            onButtonClick = "['networkNewClick',_this] call (uiNamespace getVariable 'RadioChannels_script');";
            tooltip = "Add a network";
        };
        class NetworkRename : NetworkNew
        {
            idc = 1511;
            text = "\a3\3DEN\Data\Displays\Display3DEN\PanelRight\customcomposition_edit_ca.paa";
            x = QUOTE((SIZE_M + RC_W - 2 * RC_ICON_W - RC_GAP) * GRID_W);
            onButtonClick = "['networkRenameClick',_this] call (uiNamespace getVariable 'RadioChannels_script');";
            tooltip = "Rename the network. The name is shown here and in the admin menu.";
        };
        class NetworkDelete : NetworkNew
        {
            idc = 1512;
            text = "\a3\3DEN\Data\Displays\Display3DEN\PanelLeft\entityList_delete_ca.paa";
            x = QUOTE((SIZE_M + RC_W - RC_ICON_W) * GRID_W);
            onButtonClick = "['networkDeleteClick',_this] call (uiNamespace getVariable 'RadioChannels_script');";
            tooltip = "Delete the network and its channels. Its players are left without a network. Cancel undoes it.";
        };

        // Channels of the network
        class ChannelAdd : ctrlButton
        {
            idc = 1520;
            text = "Add";
            x = QUOTE(SIZE_M * GRID_W);
            y = QUOTE(1.25 * SIZE_M * GRID_H);
            w = QUOTE(RC_BUTTON3_W * GRID_W);
            h = QUOTE(SIZE_M * GRID_H);
            onButtonClick = "['channelAddClick',_this] call (uiNamespace getVariable 'RadioChannels_script');";
            tooltip = "Add a channel to the network";
        };
        class ChannelEdit : ChannelAdd
        {
            idc = 1521;
            text = "Edit";
            x = QUOTE((SIZE_M + RC_BUTTON3_W + RC_GAP) * GRID_W);
            onButtonClick = "['channelEditClick',_this] call (uiNamespace getVariable 'RadioChannels_script');";
            tooltip = "Edit the selected channel. Double-clicking it does the same.";
        };
        class ChannelDelete : ChannelAdd
        {
            idc = 1522;
            text = "Delete";
            x = QUOTE((SIZE_M + 2 * (RC_BUTTON3_W + RC_GAP)) * GRID_W);
            onButtonClick = "['channelDelClick',_this] call (uiNamespace getVariable 'RadioChannels_script');";
            tooltip = "Delete the selected channel. Cancel undoes it.";
        };
        class List : ctrlListNBox
        {
            idc = 101;
            x = QUOTE(SIZE_M * GRID_W);
            y = QUOTE(RC_LIST_Y * SIZE_M * GRID_H);
            w = QUOTE((RC_W - RC_ICON_W - RC_GAP) * GRID_W);
            h = QUOTE(RC_LIST_H * SIZE_M * GRID_H);
            drawSideArrows = 0;
            idcLeft = -1;
            idcRight = -1;
            columns[] = {0, 0.11, 0.25, 0.47};
            disableOverflow = 1;
            colorBackground[] = {0,0,0,0.3};
            onLBSelChanged = "['channelSelChanged',_this] call (uiNamespace getVariable 'RadioChannels_script');";
            onLBDblClick = "['channelEditClick',_this] call (uiNamespace getVariable 'RadioChannels_script');";
        };
        class ChannelUp : NetworkNew
        {
            idc = 1530;
            text = "\a3\ui_f\data\gui\Rsc\RscDisplayMultiplayer\arrow_up_ca.paa";
            x = QUOTE((SIZE_M + RC_W - RC_ICON_W) * GRID_W);
            y = QUOTE(RC_LIST_Y * SIZE_M * GRID_H);
            w = QUOTE(RC_ICON_W * GRID_W);
            h = QUOTE(RC_ICON_W * GRID_H);
            onButtonClick = "['channelUp',_this] call (uiNamespace getVariable 'RadioChannels_script');";
            tooltip = "Move the channel up. This changes its channel number on the radio.";
        };
        class ChannelDown : ChannelUp
        {
            idc = 1531;
            text = "\a3\ui_f\data\gui\Rsc\RscDisplayMultiplayer\arrow_down_ca.paa";
            y = QUOTE(RC_LIST_Y * SIZE_M * GRID_H + (RC_ICON_W + RC_GAP) * GRID_H);
            onButtonClick = "['channelDown',_this] call (uiNamespace getVariable 'RadioChannels_script');";
            tooltip = "Move the channel down. This changes its channel number on the radio.";
        };

        // Who has the selected channel, and who is on which network
        class TreeGive : ChannelAdd
        {
            idc = 1540;
            text = "Give";
            y = QUOTE(RC_TREE_BUTTONS_Y * SIZE_M * GRID_H);
            w = QUOTE(RC_BUTTON4_W * GRID_W);
            onButtonClick = "['channelTreeGive',_this] call (uiNamespace getVariable 'RadioChannels_script');";
            tooltip = "Give the selected channel to everything selected below. Hold Ctrl or Shift to select several.";
        };
        class TreeLeader : TreeGive
        {
            idc = 1541;
            text = "Leader";
            x = QUOTE((SIZE_M + RC_BUTTON4_W + RC_GAP) * GRID_W);
            onButtonClick = "['channelTreeLeader',_this] call (uiNamespace getVariable 'RadioChannels_script');";
            tooltip = "Give the selected channel to the leaders of the selected groups";
        };
        class TreeRemove : TreeGive
        {
            idc = 1542;
            text = "Remove";
            x = QUOTE((SIZE_M + 2 * (RC_BUTTON4_W + RC_GAP)) * GRID_W);
            onButtonClick = "['channelTreeRemove',_this] call (uiNamespace getVariable 'RadioChannels_script');";
            tooltip = "Take the selected channel away from everything selected below";
        };
        class TreeNetwork : ctrlCombo
        {
            idc = 1543;
            x = QUOTE((SIZE_M + 3 * (RC_BUTTON4_W + RC_GAP)) * GRID_W);
            y = QUOTE(RC_TREE_BUTTONS_Y * SIZE_M * GRID_H);
            w = QUOTE(RC_BUTTON4_W * GRID_W);
            h = QUOTE(SIZE_M * GRID_H);
            onLBSelChanged = "['treeNetworkChanged',_this] call (uiNamespace getVariable 'RadioChannels_script');";
            tooltip = "Put everything selected below on a network. A unit's own network wins over its group's, a group's over its faction's and a faction's over its side's. Keys 1 to 9 do the same.";
        };
        class TreeSearch : ctrlEdit
        {
            idc = 1552;
            x = QUOTE(SIZE_M * GRID_W);
            y = QUOTE(RC_SEARCH_Y * SIZE_M * GRID_H);
            w = QUOTE((RC_W - RC_ICON_W - RC_GAP) * GRID_W);
            h = QUOTE(SIZE_M * GRID_H);
            onEditChanged = "['searchChanged',_this] call (uiNamespace getVariable 'RadioChannels_script');";
            tooltip = "Search by side, faction, group or role. A match shows everything under it.";
        };
        class TreeSearchClear : NetworkNew
        {
            idc = 1553;
            text = "\a3\3DEN\Data\Displays\Display3DEN\search_end_ca.paa";
            x = QUOTE((SIZE_M + RC_W - RC_ICON_W) * GRID_W);
            y = QUOTE(RC_SEARCH_Y * SIZE_M * GRID_H);
            onButtonClick = "['searchClear',_this] call (uiNamespace getVariable 'RadioChannels_script');";
            tooltip = "Clear the search";
        };
        class Value : ctrlTree
        {
            idc = 189437;
            x = QUOTE(SIZE_M * GRID_W);
            y = QUOTE(RC_TREE_Y * SIZE_M * GRID_H);
            w = QUOTE((RC_W - RC_ICON_W - RC_GAP) * GRID_W);
            h = QUOTE(RC_TREE_H * SIZE_M * GRID_H);
            multiselectEnabled = 1;
            disableKeyboardSearch = 1;
            colorDisabled[] = {1,1,1,0.25};
            colorBackground[] = {0,0,0,0.3};
        };
        class TreeExpand : ChannelUp
        {
            idc = 1550;
            text = "\a3\3DEN\Data\Displays\Display3DEN\tree_expand_ca.paa";
            y = QUOTE(RC_TREE_Y * SIZE_M * GRID_H);
            onButtonClick = "tvExpandAll ((ctrlParentControlsGroup (_this select 0)) controlsGroupCtrl 189437);";
            tooltip = "Expand all";
        };
        class TreeCollapse : TreeExpand
        {
            idc = 1551;
            text = "\a3\3DEN\Data\Displays\Display3DEN\tree_collapse_ca.paa";
            y = QUOTE(RC_TREE_Y * SIZE_M * GRID_H + (RC_ICON_W + RC_GAP) * GRID_H);
            onButtonClick = "tvCollapseAll ((ctrlParentControlsGroup (_this select 0)) controlsGroupCtrl 189437);";
            tooltip = "Collapse all";
        };
    };
};
