class RscTitles {
    class GVAR(dialog) {
        idd = DIALOG_IDD;
        duration = 999999999;
        fadein = 0;
        fadeout = 0;
        onLoad = "uiNamespace setVariable ['TMF_safestart_display',_this select 0];";
        movingEnable = 0;
        class controls {
            class Text : RscText
            {
                idc = 101;
                text = "SAFESTART ACTIVE"; //--- ToDo: Localize;
                x = QUOTE((0.50-0.5/2) * safeZoneW + safeZoneX);
                y = "safeZoneY + 0.5 * ((((safeZoneW / safeZoneH) min 1.2) / 1.2) / 25)";
                w = QUOTE(0.5 * safeZoneW);
                h = "2.5 * ((((safeZoneW / safeZoneH) min 1.2) / 1.2) / 25)";
                style = 0x02;
                SizeEx = "(((((safeZoneW / safeZoneH) min 1.2) / 1.2) / 25) * 2)";
                colorText[] = {1,1,1,1};
                shadow = 2;
                font = "PuristaBold";
            };
        };
    };
    class GVAR(refusefire) {
        idd = -1;
        duration = 0.3;
        fadein = 0;
        fadeout = 0.3;
        onLoad = QUOTE(uiNamespace setVariable [ARR_2(QUOTE(QGVAR(refusefire)),_this select 0)];);
        movingEnable = 0;
        class controls {
            // Moved to the crosshair by FUNC(showRefuseFire)
            class Cross : RscPicture
            {
                idc = 101;
                text = "\a3\ui_f\data\GUI\Rsc\RscDisplayArcadeMap\icon_exit_cross_ca.paa";
                x = "0.5 - 0.75 * ((((safeZoneW / safeZoneH) min 1.2) / 40))";
                y = "0.5 - 0.75 * ((((safeZoneW / safeZoneH) min 1.2) / 1.2) / 25)";
                w = "1.5 * ((((safeZoneW / safeZoneH) min 1.2) / 40))";
                h = "1.5 * ((((safeZoneW / safeZoneH) min 1.2) / 1.2) / 25)";
                colorText[] = {1,1,1,1};
                shadow = 2;
            };
        };
    };
};
