# Briefing

A TMF briefing is a set of SQF files in the mission's `briefing` folder. You choose in Eden who gets which file. TMF adds pages of its own, such as each player's loadout, the ORBAT and the radios.

## Write the briefing

The template has one file per side, such as `briefing_nato.sqf` and `briefing_csat.sqf`, and an `admin.sqf`. Each file has sections for situation, mission, execution and so on, with notes on what to write in each.

Briefing text uses the HTML-like markup of [`createDiaryRecord`](https://community.bistudio.com/wiki/createDiaryRecord):

```sqf
private _situation = ["diary", ["Situation","
<font size='18'>ENEMY FORCES</font>
<br/>
Two squads hold the village.
"]];
```

!!! warning
    Do not use `"` inside the briefing text. Use `'` instead, as in `<font size='18'>`.

For images, use `<img image='file.jpg'/>`. Note that it is `image`, not `src`.

## Choose who gets which briefing

Open **TMF → TMF Briefing Settings** in Eden.

1. Add a briefing and pick its file.
2. Select sides, factions or groups in the list and assign them the briefing.
3. Tick **Create loadout page** to add a page listing the gear of the player and their group.

## Admin briefing

`briefing/admin.sqf` is shown to the logged-in admin. Use it for anything the admin needs to run the mission, such as how it ends if it has no automatic ending.

!!! note "Dedicated servers"
    If briefings do not load on a dedicated server, add `sqf` to `allowedHTMLLoadExtensions` in `server.cfg`. See [server admins](../server-admins.md).
