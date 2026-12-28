// In-game steps for the pull request checklist, under "PR tests" on the map screen
waitUntil { !isNull player };

player createDiarySubject ["TMFTest", "PR tests"];

// Records are shown newest first, so add them in reverse
private _records = [
    ["1. Start here", "The automatic checks take about 80 seconds. Read the result on the info stand next to the start position, every line should say PASS.<br/><br/>Log in as admin (#login tmf on the test server) for the admin menu steps. The info stand also has shortcuts for the steps below."],
    ["2. Briefing", "The credits page shows version 2.0.0 and a build date.<br/><br/>The ORBAT page shows NATO CO, A and B with their markers, and an icon for the launchers of the AT soldiers."],
    ["3. Safe start", "Use the stand to start a safe start. The banner and countdown are not cut off, and trying to fire shows a cross on the crosshair.<br/><br/>When it ends you can fire again."],
    ["4. Chat", "Injure all players at the stand, then write #heal all. Everyone is healed and 'Healed everyone' shows once.<br/><br/>Repeat with ACE loaded.<br/><br/>#loadout finds your faction."],
    ["5. Admin menu: players", "Teleport a player on foot, then one sitting in the Hunter without a gun.<br/><br/>Heal a player and use quick respawn on a dead player."],
    ["6. Admin menu: radios", "You are on network 2 (blu_f), CSAT players are on network 1 (opf_f). In the radio tool, tick a radio, tick the network box, select network 2 and give it to a CSAT player.<br/><br/>Use Show the radio frequencies of all players on the info stand. The new radio is on NATO, the one they already had is still on CSAT."],
    ["7. Admin Eye: waves", "Two wave spawners south of the start wait for the T key. testWave_T runs on the server and testWave_THC on the headless client.<br/><br/>Select one and press T twice quickly. One wave of 6 units spawns, and the next comes 60 seconds later. Nobody shoots at each other or at you."],
    ["8. Garrison", "Use the stand to go to the town. Soldiers stand still in the houses until you get close, then they start to move."],
    ["9. Rearm", "Get in the Hunter with a machine gun as driver, with the engine off. After up to 5 seconds the Rearm action shows, and it fills the ammo (it starts at 20 percent)."],
    ["10. Respawn and spectator", "Use the stand to kill yourself. Check name tags, the unit list and the zoom of the follow camera.<br/><br/>Have an admin respawn you from the respawn menu, and check its map icons."]
];
reverse _records;
{
    player createDiaryRecord ["TMFTest", _x];
} forEach _records;
