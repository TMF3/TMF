# Server admins

## Install and update

1. Load TMF, CBA_A3 and ACRE2 on the server and on any headless clients.
2. Copy the `.bikey` from TMF's `keys` folder into the server's `keys` folder.

!!! warning
    Every TMF release is signed with a new key. Install the new `.bikey` each time you update, or players with the new version are kicked.

## Briefings on dedicated servers

TMF's briefing files are `.sqf` files that the game loads as HTML. On a dedicated server, add `sqf` to the allowed extensions in `server.cfg`, or briefings may not load:

```cpp
allowedHTMLLoadExtensions[] = {"htm","html","xml","txt","sqf"};
```

## Server settings

TMF's settings are in CBA's addon options under **TMF**, and can be forced for the server with CBA's settings system. They include:

- **Spectator**: join in progress, allowed cameras, and whether spectators see all sides;
- **Safestart**: countdown sounds, AI freeze, and safe start in missions with no module;
- **Chat Commands**: when players may use `#heal`, `#rp`, `#tp` and `#whisper`;
- **Adminmenu**: which admin log entries show in chat, and saving the log to the server's RPT.

## Debug console

The template mission sets `enableDebugConsole = 1`, so the logged-in admin can use the debug console.
