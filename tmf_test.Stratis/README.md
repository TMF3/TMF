# TMF test mission

Covers the pull request checklist. Not part of the released mod.

| Run | How |
|---|---|
| Automatic checks only (about 90 s, no game window) | `hemtt build`, then `.\tools\test_server.ps1 -Auto` |
| Full test with a headless client | `hemtt build`, then `.\tools\test_server.ps1`, and log in with `#login tmf` |
| With a test player on CSAT, in a second window on the same PC | `.\tools\test_server.ps1 -Players 2` |
| In Eden | `hemtt launch test` |

## Automatic checks
They run on the server when the mission starts and write `TMF TEST PASS/FAIL/SKIP` to the log and chat. The info stand at the start position shows them again.

- Version has a build date
- Safestart starts and ends by itself
- Garrison and ambient vehicles spawn, garrison units are on their group's side
- Waves, on the server and on a headless client: trigger, T key, pressing T twice, timer, unit sides, drivers, leaders and waypoints

`-Auto` runs without a headless client, so those checks are skipped there.

## Steps in the game
Open the map and pick **PR tests**. The info stand has shortcuts, for example to start a safe start or injure all players.

## Steps in Eden
- **ORBAT settings:** NATO CO, A and B and CSAT A have parents. Switch Side/Faction and press Switch in the warning: the tree stays the same. Cancel in the settings window goes back to Faction, OK keeps Side.
- **Autotest:** it should warn about `testLongInit` (long init field) and report `HC3_not_playable` (headless client that is not playable). Both are placed on purpose.
- **Ambient vehicles:** move and delete `testAmbient` in Agia Marina, the vehicles follow and disappear.
- **AssignGear, ACRE2 settings and patrol:** use any of the player units.

## Not covered
- A mission made with the 2020 Workshop version, that needs an old mission file
- `#heal all` with ACE, load ACE as well for that
