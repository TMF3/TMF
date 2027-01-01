# Your first mission

This walks through a mission from the TMF template to a first test.

## 1. Start from the template

The template mission sets up the files TMF expects: `description.ext`, the briefing scripts and an example loadout.

1. Download the [`tmf_template.vr`](https://github.com/TMF3/TMF/tree/dev/tmf_template.vr) folder from GitHub.
2. Copy it into your missions folder, usually `Documents\Arma 3 - Other Profiles\<profile>\missions\`.
3. Rename it to `<mission_name>.<terrain>`, for example `op_daybreak.Altis`. The part after the dot must be the terrain's class name.
4. Open it in Eden.

!!! warning
    Keep `tmf_version` and the `#include` lines in `description.ext`. TMF uses them to load loadouts and debriefing sections.

## 2. Place playable units

Place your players' groups and mark the units **Playable**. Only playable units appear in the ORBAT and get radios.

## 3. Give everyone gear

Open a unit's attributes and set **TMF: Assign Gear**: pick a faction and a role, such as `Rifleman` or `Squad Leader`. You can select many units at once. See [gear](../mission-making/gear.md) for loadouts of your own.

## 4. Set up the briefing, radios and ORBAT

The **TMF** menu in Eden's menu bar holds the mission-wide settings:

- **TMF Briefing Settings** picks which briefing file each side, faction or group gets. See [briefing](../mission-making/briefing.md).
- **TMF ACRE2 Settings** sets up radio networks and channels. See [radios](../mission-making/radios.md).
- **TMF ORBAT Settings** sets the order of battle and its markers. See [ORBAT](../mission-making/orbat.md).

Edit the files in the mission's `briefing` folder to write the briefing itself.

## 5. Add modules

TMF's modules are under **Systems → Modules → Teamwork**. A [Safe Start](../mission-making/modules.md#safe-start) module is a good first one. See [modules](../mission-making/modules.md) for the rest.

## 6. Test it

Play the mission in multiplayer from Eden to check gear, radios and the briefing. The **TMF Autotest** item in the TMF menu checks the mission for common mistakes.

Set endings in `description.ext` under `CfgDebriefing`. The template has `Success`, `Failed` and one custom ending to start from.
