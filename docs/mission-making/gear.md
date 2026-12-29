# Gear

TMF gives units gear from loadout configs instead of saving gear in the mission. A loadout is a set of roles, such as rifleman or medic, for one faction.

## Give a unit gear

1. Select one or more units in Eden and open **Attributes**.
2. Under **TMF: Assign Gear**, tick **Enabled**.
3. Pick a **Category**, a **Faction** and a **Role**.

The unit gets its gear when the mission starts. Factions come from two places:

- loadouts built into TMF, which update when TMF updates;
- loadouts in your mission's `description.ext`, under `CfgLoadouts`.

## Write your own loadout

The template mission has an example in `loadouts/example_loadout.hpp`. It is included in `description.ext` like this:

```cpp
// DO NOT REMOVE. Include the macros for custom loadouts.
#include "\x\tmf\addons\assigngear\loadouts\macros.inc"

class CfgLoadouts
{
    class EXAMPLE_LOADOUT
    {
        displayName = "Example Loadout";
        #include "loadouts\example_loadout.hpp"
    };
};
```

Copy the example file, rename the class and change `displayName`. After saving, reopen the mission in Eden so the new faction shows up in the list.

### Roles

Each role is a class. Roles inherit from each other, so a grenadier only lists what differs from a rifleman:

```cpp
class r : baseMan
{
    displayName = "Rifleman";
    primaryWeapon[] = {"arifle_MX_F"};
    scope[] = {"optic_Holosight"};
    magazines[] =
    {
        LIST_11("30Rnd_65x39_caseless_mag"),
        LIST_2("HandGrenade")
    };
};
class g : r
{
    displayName = "Grenadier";
    primaryWeapon[] = {"arifle_MX_GL_F"};
    magazines[] +=
    {
        LIST_8("1Rnd_HE_Grenade_shell")
    };
};
```

Use `+=` to add to the parent's list instead of replacing it. `LIST_N("item")` repeats an item N times.

Keep the role class names from the example (`r`, `g`, `ar`, `sl`, `co` and so on). TMF's built-in factions use the same names, and units store the role's class name, so matching names make it easy to move a mission to another faction.

### Fields

| Field | What it does |
|---|---|
| `uniform[]`, `vest[]`, `backpack[]`, `headgear[]`, `goggles[]`, `hmd[]` | One is picked at random. Empty removes the item. `"default"` keeps the unit's own. |
| `faces[]`, `insignias[]` | Picked at random. Empty leaves them unchanged. `"faceset:african"` picks from a face set. |
| `primaryWeapon[]`, `scope[]`, `bipod[]`, `attachment[]`, `silencer[]` | One is picked at random. |
| `secondaryWeapon[]`, `secondaryAttachments[]` | Launcher and its attachments. |
| `sidearmWeapon[]`, `sidearmAttachments[]` | Pistol and its attachments. |
| `magazines[]`, `items[]` | Put in the uniform or vest. |
| `linkedItems[]` | Map, compass, radio, watch, GPS and similar slots. |
| `backpackItems[]` | Put in the backpack. |
| `code` | SQF run on the unit after it gets its gear. `_this` is the unit. |

!!! tip
    To find class names, build the kit in the Virtual Arsenal and export it.

## Vehicle gear

Vehicles and crates have a **TMF: Vehicle Gear** attribute. Pick a faction, then set what goes in the vehicle's cargo. The server fills the cargo when the mission starts.

## AI gear

The **AI Gear Macro** module gives TMF loadouts to AI of a chosen faction. See [modules](modules.md).
