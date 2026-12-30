// Small windows opened from the radio networks window: add or edit a channel, and name a network.
// The OK buttons call RadioChannels.sqf, which reads the fields and closes the window. Enter does the same, Escape cancels.
class ctrlStaticBackgroundDisableTiles;
class ctrlStaticTitle;
class ctrlStaticBackground;
class ctrlStaticFooter;
class ctrlButtonCancel;
class ctrlCheckbox;

#define RC_EDITOR_W 120
#define RC_EDITOR_X (0.5 - (RC_EDITOR_W / 2) * GRID_W)
#define RC_EDITOR_Y (0.5 - 22 * GRID_H)
#define RC_LABEL_W 34
#define RC_FIELD_X (RC_EDITOR_X + (RC_LABEL_W + 3) * GRID_W)
#define RC_FIELD_W (RC_EDITOR_W - RC_LABEL_W - 5)

class GVAR(channelEditor)
{
    idd = -1;
    movingEnable = 0;
    enableSimulation = 1;
    onLoad = "ctrlSetFocus ((_this select 0) displayCtrl 100);";
    onKeyDown = "params ['_display', '_key']; if (_key in [28, 156]) then { ['channelEditorOk', [_display]] call (uiNamespace getVariable 'RadioChannels_script'); true } else { false }";
    class Controls
    {
        class Back : ctrlStaticBackgroundDisableTiles
        {
            x = QUOTE(safeZoneX);
            y = QUOTE(safeZoneY);
            w = QUOTE(safeZoneW);
            h = QUOTE(safeZoneH);
        };
        class Title : ctrlStaticTitle
        {
            idc = 104;
            text = "Add channel";
            x = QUOTE(RC_EDITOR_X);
            y = QUOTE(RC_EDITOR_Y);
            w = QUOTE(RC_EDITOR_W * GRID_W);
            h = QUOTE(5 * GRID_H);
        };
        class Background : ctrlStaticBackground
        {
            x = QUOTE(RC_EDITOR_X);
            y = QUOTE(RC_EDITOR_Y + 5 * GRID_H);
            w = QUOTE(RC_EDITOR_W * GRID_W);
            h = QUOTE(30 * GRID_H);
        };
        class ShortTitle : ctrlStatic
        {
            text = "Name:";
            style = ST_RIGHT;
            x = QUOTE(RC_EDITOR_X + 2 * GRID_W);
            y = QUOTE(RC_EDITOR_Y + 7 * GRID_H);
            w = QUOTE(RC_LABEL_W * GRID_W);
            h = QUOTE(5 * GRID_H);
            tooltip = "Short name, shown on the radio and in the list. E.g. Alpha";
        };
        class LongTitle : ShortTitle
        {
            text = "Briefing name:";
            y = QUOTE(RC_EDITOR_Y + 14 * GRID_H);
            tooltip = "Longer name for the briefing. E.g. Alpha squad net";
        };
        class RadioTitle : ShortTitle
        {
            text = "Radio:";
            y = QUOTE(RC_EDITOR_Y + 21 * GRID_H);
            tooltip = "Players who get this channel get this radio, unless their loadout already has one of the same kind";
        };
        class SharedTitle : ShortTitle
        {
            text = "Shared:";
            y = QUOTE(RC_EDITOR_Y + 28 * GRID_H);
            tooltip = "Use the same frequency on every network that has a shared channel with this name and radio, so different networks can talk to each other";
        };
        class Short : ctrlEdit
        {
            idc = 100;
            x = QUOTE(RC_FIELD_X);
            y = QUOTE(RC_EDITOR_Y + 7 * GRID_H);
            w = QUOTE(RC_FIELD_W * GRID_W);
            h = QUOTE(5 * GRID_H);
            onEditChanged = "params ['_ctrl', '_text']; ((ctrlParent _ctrl) displayCtrl 105) ctrlEnable ((trim _text) != '');";
        };
        class Long : Short
        {
            idc = 101;
            y = QUOTE(RC_EDITOR_Y + 14 * GRID_H);
            onEditChanged = "";
        };
        class Radio : ctrlCombo
        {
            idc = 102;
            x = QUOTE(RC_FIELD_X);
            y = QUOTE(RC_EDITOR_Y + 21 * GRID_H);
            w = QUOTE(RC_FIELD_W * GRID_W);
            h = QUOTE(5 * GRID_H);
        };
        class Shared : ctrlCheckbox
        {
            idc = 103;
            x = QUOTE(RC_FIELD_X);
            y = QUOTE(RC_EDITOR_Y + 28 * GRID_H);
            w = QUOTE(5 * GRID_W);
            h = QUOTE(5 * GRID_H);
        };
        class Footer : ctrlStaticFooter
        {
            x = QUOTE(RC_EDITOR_X);
            y = QUOTE(RC_EDITOR_Y + 35 * GRID_H);
            w = QUOTE(RC_EDITOR_W * GRID_W);
            h = QUOTE(7 * GRID_H);
        };
        class ButtonOk : ctrlButton
        {
            idc = 105;
            text = "OK";
            x = QUOTE(RC_EDITOR_X + (RC_EDITOR_W - 2 * 30 - 2) * GRID_W);
            y = QUOTE(RC_EDITOR_Y + 36 * GRID_H);
            w = QUOTE(30 * GRID_W);
            h = QUOTE(5 * GRID_H);
            onButtonClick = "['channelEditorOk', [ctrlParent (_this select 0)]] call (uiNamespace getVariable 'RadioChannels_script');";
        };
        class ButtonClose : ctrlButtonCancel
        {
            text = "Cancel";
            x = QUOTE(RC_EDITOR_X + (RC_EDITOR_W - 30 - 1) * GRID_W);
            y = QUOTE(RC_EDITOR_Y + 36 * GRID_H);
            w = QUOTE(30 * GRID_W);
            h = QUOTE(5 * GRID_H);
        };
    };
};

class GVAR(networkName) : GVAR(channelEditor)
{
    onKeyDown = "params ['_display', '_key']; if (_key in [28, 156]) then { ['networkNameOk', [_display]] call (uiNamespace getVariable 'RadioChannels_script'); true } else { false }";
    class Controls : Controls
    {
        class Title : Title
        {
            text = "Rename network";
            y = QUOTE(RC_EDITOR_Y + 14 * GRID_H);
        };
        class Background : Background
        {
            y = QUOTE(RC_EDITOR_Y + 19 * GRID_H);
            h = QUOTE(9 * GRID_H);
        };
        class ShortTitle : ShortTitle
        {
            y = QUOTE(RC_EDITOR_Y + 21 * GRID_H);
            tooltip = "E.g. 1st Platoon. Leave empty to describe the network by its sides and factions.";
        };
        class Short : Short
        {
            y = QUOTE(RC_EDITOR_Y + 21 * GRID_H);
            onEditChanged = "";
        };
        class LongTitle : LongTitle { show = 0; };
        class RadioTitle : RadioTitle { show = 0; };
        class SharedTitle : SharedTitle { show = 0; };
        class Long : Long { show = 0; };
        class Radio : Radio { show = 0; };
        class Shared : Shared { show = 0; };
        class Footer : Footer
        {
            y = QUOTE(RC_EDITOR_Y + 28 * GRID_H);
        };
        class ButtonOk : ButtonOk
        {
            y = QUOTE(RC_EDITOR_Y + 29 * GRID_H);
            onButtonClick = "['networkNameOk', [ctrlParent (_this select 0)]] call (uiNamespace getVariable 'RadioChannels_script');";
        };
        class ButtonClose : ButtonClose
        {
            y = QUOTE(RC_EDITOR_Y + 29 * GRID_H);
        };
    };
};

class GVAR(babelName) : GVAR(networkName)
{
    onKeyDown = "params ['_display', '_key']; if (_key in [28, 156]) then { ['langNameOk', [_display]] call (uiNamespace getVariable 'BabelSettings_script'); true } else { false }";
    class Controls : Controls
    {
        class Title : Title
        {
            text = "Add language";
        };
        class ShortTitle : ShortTitle
        {
            tooltip = "E.g. Russian";
        };
        class Short : Short
        {
            onEditChanged = "params ['_ctrl', '_text']; ((ctrlParent _ctrl) displayCtrl 105) ctrlEnable ((trim _text) != '');";
        };
        class ButtonOk : ButtonOk
        {
            onButtonClick = "['langNameOk', [ctrlParent (_this select 0)]] call (uiNamespace getVariable 'BabelSettings_script');";
        };
    };
};
