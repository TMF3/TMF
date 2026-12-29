// Find & Replace window, opened from the ORBAT settings
class ctrlStaticBackgroundDisableTiles;
class ctrlStaticTitle;
class ctrlStaticBackground;
class ctrlStaticFooter;
class ctrlButtonCancel;

#define RENAMER_W 120
#define RENAMER_X (0.5 - (RENAMER_W / 2) * GRID_W)
#define RENAMER_Y (0.5 - 17 * GRID_H)

class GVAR(renamer)
{
    idd = -1;
    movingEnable = 0;
    enableSimulation = 1;
    onLoad = "ctrlSetFocus ((_this select 0) displayCtrl 100);";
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
            text = "Find & Replace";
            x = QUOTE(RENAMER_X);
            y = QUOTE(RENAMER_Y);
            w = QUOTE(RENAMER_W * GRID_W);
            h = QUOTE(5 * GRID_H);
        };
        class Background : ctrlStaticBackground
        {
            x = QUOTE(RENAMER_X);
            y = QUOTE(RENAMER_Y + 5 * GRID_H);
            w = QUOTE(RENAMER_W * GRID_W);
            h = QUOTE(23 * GRID_H);
        };
        class Help : ctrlStatic
        {
            text = "Changes every group callsign and unit role description. Undo with Ctrl+Z.";
            x = QUOTE(RENAMER_X + 2 * GRID_W);
            y = QUOTE(RENAMER_Y + 7 * GRID_H);
            w = QUOTE((RENAMER_W - 4) * GRID_W);
            h = QUOTE(5 * GRID_H);
        };
        class FindTitle : ctrlStatic
        {
            text = "Find what:";
            style = ST_RIGHT;
            x = QUOTE(RENAMER_X + 2 * GRID_W);
            y = QUOTE(RENAMER_Y + 14 * GRID_H);
            w = QUOTE(28 * GRID_W);
            h = QUOTE(5 * GRID_H);
        };
        class ReplaceTitle : FindTitle
        {
            text = "Replace with:";
            y = QUOTE(RENAMER_Y + 21 * GRID_H);
        };
        class Find : ctrlEdit
        {
            idc = 100;
            x = QUOTE(RENAMER_X + 31 * GRID_W);
            y = QUOTE(RENAMER_Y + 14 * GRID_H);
            w = QUOTE((RENAMER_W - 33) * GRID_W);
            h = QUOTE(5 * GRID_H);
            tooltip = "Text to look for, e.g. NATO";
        };
        class Replace : Find
        {
            idc = 101;
            y = QUOTE(RENAMER_Y + 21 * GRID_H);
            tooltip = "Text to put in its place, e.g. US Army";
        };
        class Footer : ctrlStaticFooter
        {
            x = QUOTE(RENAMER_X);
            y = QUOTE(RENAMER_Y + 28 * GRID_H);
            w = QUOTE(RENAMER_W * GRID_W);
            h = QUOTE(7 * GRID_H);
        };
        class ButtonReplace : ctrlButton
        {
            text = "Replace all";
            x = QUOTE(RENAMER_X + (RENAMER_W - 2 * 30 - 2) * GRID_W);
            y = QUOTE(RENAMER_Y + 29 * GRID_H);
            w = QUOTE(30 * GRID_W);
            h = QUOTE(5 * GRID_H);
            onButtonClick = "private _display = ctrlParent (_this select 0); [ctrlText (_display displayCtrl 100), ctrlText (_display displayCtrl 101)] call (missionNamespace getVariable 'tmf_orbat_fnc_renameUnitAndGroups'); _display closeDisplay 1;";
        };
        class ButtonClose : ctrlButtonCancel
        {
            text = "Close";
            x = QUOTE(RENAMER_X + (RENAMER_W - 30 - 1) * GRID_W);
            y = QUOTE(RENAMER_Y + 29 * GRID_H);
            w = QUOTE(30 * GRID_W);
            h = QUOTE(5 * GRID_H);
        };
    };
};
