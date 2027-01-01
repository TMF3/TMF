# Modules

TMF's modules are in Eden under **Systems → Modules → Teamwork**. Hover a module or its settings in Eden for a description of each field.

Many modules work on the units or areas they are synced to. To sync, right-click the module, pick **Connect → Sync to** and click the other object.

## Players

### Safe Start

Stops players from shooting or throwing grenades at the start of the mission, so nobody fires by accident while the mission gets going.

- **Duration** is how long it lasts, in seconds. Set it to 0 to keep safe start on until an admin ends it.
- Sync it to a server-side trigger to start it from the trigger.

More options, such as freezing AI or a countdown sound, are in CBA's addon options under **TMF → Safestart**. Those settings can also run safe start in missions with no module.

### Map-Click Teleport

Gives players a scroll-wheel action to pick a spot on the map and teleport there. Use it to let players choose where to insert.

- **Apply to** sets who gets the action.
- **Time limit** is how long the action stays available.
- **Parachute** drops them in by parachute from the set **Altitude**.
- **Group Teleport** moves the whole group, and only the leader gets the action.

### Deploy in Parachute

Drops the units it applies to by parachute around the module's position, once the mission has started or when a synced trigger fires.

## AI

### Wave Spawner

Removes the synced units at mission start and spawns them later in waves, with their loadouts and waypoints. Waves start after a delay or when a synced trigger fires.

- Set the number of waves, the time between them, and the share of losses before the next wave.
- **Mission layers** adds the units in those Eden layers, as an alternative to syncing.
- **Wave init code** runs each time a wave spawns.
- Sync it to a headless client to spawn the waves there.

### Garrison

Fills buildings in an area with AI. Sync it to a **TMF Area** module to set where. **Hold position** keeps them in place, and **Enable wakeup** lets them move when enemies come close.

**Garrison (Legacy)** is the older version, kept for old missions.

### AI Hunt

Sends a group of AI, the **hunters**, after a chosen side within a set radius of the module.

### Artillery

Has synced artillery fire on synced **TMF Area** modules. Set the time between shots, the number of salvos and the rounds per salvo.

### AI Gear Macro

Gives a TMF loadout to AI of a chosen faction as they spawn, without setting each unit. **Apply retroactively** also covers AI that already exist when the module runs.

## Areas and helpers

### TMF Area

Marks an area for other modules, such as Garrison, Artillery and Ambient Vehicles. Comes in ellipse and rectangle versions.

### Rearm Area

Gives players in a vehicle inside the area a **Rearm** action, when the engine is off.

### Ambient Vehicles

Parks vehicles and objects along the roads in a synced **TMF Area**. Sync the vehicles or objects to use as templates. With a repeatable trigger, vehicles far from all players despawn when the trigger turns off.

### Spectator: Show Objective

Shows an icon and text at this spot in TMF's spectator, for example on an objective.

## Patrols

Select a group in Eden, right-click and pick **Generate patrol** to give it patrol waypoints.
