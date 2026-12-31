## PRODUCT REQUIREMENTS DOCUMENT

## COUNTRYBALL WORLD

# Explore Countries, Build Your Cozy World!

Version: v2.6

Date: 31 December 2026

Initial platform: PC Web Browser

Engine: Godot 3.5.x

Language: GDScript

Renderer: Godot 3.5.1 GLES2 (selected: the same shaders run in the browser, on PC and on the console)

Final target platforms: PC Web Browser and Nintendo Switch (native port; final Switch package target: `.nsp`, subject to Nintendo authorization and SDK requirements)

Mandatory final deliverable: A native Nintendo Switch release package (`CountryballWorld.nsp`) created through Nintendo's authorized development, signing, packaging, submission, and approval process. A browser build alone does not satisfy the final product requirement.

Release rule: The project is not considered fully complete until the authorized Nintendo Switch `.nsp` deliverable is produced and the Switch version passes platform QA. The PC browser version is an early playable development target, not the final endpoint.

---

1. Product Overview

Countryball World is a cozy 3D sandbox game where players explore different countries, build towns and villages, customize Countryball characters, discover authentic architecture, and enjoy a living world with transportation, animals, NPCs, and environmental activities.

The game combines:

- Cozy sandbox building.
- Countryball characters.
- Country exploration.
- Authentic national architecture.
- Living World simulation.
- Transportation simulation.
- Unique national landmarks.
The experience should be relaxing, creative, family-friendly, and easy to play.

2. Initial Country Scope

The initial release must contain exactly three countries:

1. Indonesia 🇮🇩
1. Malaysia 🇲🇾
1. Saudi Arabia 🇸🇦
All three countries must be selectable from the beginning. Other countries may be added in future expansions.

Each country must have:

- A separate 3D world scene.
- An authentic architecture collection.
- One unique national landmark.
- Country-specific environments.
- Countryball characters.
- Country-specific transportation.
- Living World activities.
- Separate save data.
3. Country World Design

# 3.1 Indonesia World

Environment:

- Tropical village.
- Rice fields.
- Mountains.
- Beaches.
- Modern city.
- Traditional settlements.
Architecture:

- Joglo.
- Limasan.
- Rumah Gadang.
- Tongkonan.
- Balinese traditional houses.
- Modern Indonesian buildings.
Transportation:

- Angkot.
- Bajaj.
- Becak.
- Bus.
- KRL.
- Passenger trains.
- Cars and motorcycles.
Animals:

- Cows.
- Chickens.
- Cats.
- Birds.
- Other suitable local animals.
Activities:

- Traditional markets.
- Village activities.
- Parks.
- Public squares.
- Local festivals.
# 3.2 Malaysia World

Environment:

- Tropical villages.
- Kuala Lumpur-inspired urban area.
- Rivers.
- Coastal areas.
- Tropical forests.
Architecture:

- Traditional Malay Kampung houses.
- Malay architectural buildings.
- Shophouses.
- Colonial-era architecture.
- Modern Malaysian buildings.
Transportation:

- LRT.
- MRT.
- Buses.
- Taxis.
- Cars.
- Boats.
Animals:

- Monkeys.
- Cats.
- Birds.
- Other suitable local animals.
Activities:

- Traditional markets.
- Night markets.
- Parks.
- Public spaces.
- Cultural festivals.
# 3.3 Saudi Arabia World

Environment:

- Desert.
- Oasis.
- Date palm gardens.
- Traditional settlements.
- Modern Riyadh-inspired city.
- Mountain and rocky landscapes.
Architecture:

- Traditional Najdi architecture.
- Mud-brick houses.
- Traditional Saudi buildings.
- Modern Saudi buildings.
- Appropriate religious and cultural architecture.
Transportation:

- Cars.
- Taxis.
- Buses.
- Trains.
- Aircraft.
Animals:

- Camels.
- Horses.
- Cats.
- Desert birds.
- Other suitable local animals.
Activities:

- Traditional markets.
- Outdoor gathering spaces.
- Oasis activities.
- Cultural events.
Religious and culturally significant places must be represented accurately and respectfully.

4. Unique National Landmark System

This is a core feature of Countryball World. Each country must have exactly one signature national landmark. The landmark is a unique asset and cannot be duplicated within the same country world.

# 4.1 Indonesia — Monas

Landmark: Monumen Nasional (Monas), Jakarta.

Requirements:

- Recognizable 3D representation.
- Appropriate proportions and recognizable monument shape.
- National Monument plaza.
- Outdoor garden and surrounding environment.
- Suitable pedestrian area.
- Landmark lighting for nighttime.
# 4.2 Malaysia — Petronas Twin Towers

Landmark: Petronas Twin Towers, Kuala Lumpur.

Requirements:

- Both towers represented as one landmark complex.
- Recognizable architectural shape.
- Connecting skybridge.
- Appropriate surrounding plaza.
- Outdoor landscaping.
- Night lighting.
The two towers and skybridge count as one landmark, not separate landmarks.

# 4.3 Saudi Arabia — Kaaba

Landmark: Kaaba, Masjid al-Haram, Mecca.

Requirements:

- Accurate and respectful visual representation.
- Appropriate proportions and recognizable structure.
- Respectful representation of the surrounding Masjid al-Haram environment.
- No inappropriate interactions or decorative treatment.
- No arbitrary recoloring or redesign.
The Kaaba must not be treated as an ordinary toy, decorative object, or freely customizable building. Its cultural and religious significance must be respected.

# 4.4 Landmark Uniqueness Rules

- Exactly one landmark per country.
- Indonesia has one Monas.
- Malaysia has one Petronas Twin Towers complex.
- Saudi Arabia has one Kaaba.
- No duplication or copy/paste.
- No second instance through the building menu.
- Landmark uniqueness must persist after saving and loading.
- Landmark must be included in the country's world data.
- Landmark must have unique metadata and asset references.
- Landmark must not be available in other countries.
The landmark should be a permanent part of its country world.

Players may move the landmark in Build Mode only if the country design allows it. Its unique identity and one-instance restriction must remain intact. For the Kaaba, use a dedicated respectful world placement and interaction design rather than ordinary free-placement behavior.

# 4.5 Landmark Building Menu

Create a special category called NATIONAL LANDMARK.

Each country's building menu displays only its own landmark:

- Indonesia: Monas.
- Malaysia: Petronas Twin Towers.
- Saudi Arabia: Kaaba.
Display a unique status:

- Not placed.
- Already placed.
If the landmark is already placed, the placement action must be disabled. For the Kaaba, use a dedicated respectful world placement and interaction design rather than ordinary free-placement behavior.

# 4.6 Landmark Validation

Implement a reusable `LandmarkManager`.

The system must:

- Check the current country ID.
- Check landmark ID.
- Check persistent placement state.
- Prevent duplicate placement.
- Validate landmark placement before spawning.
- Save landmark state.
- Restore landmark state after world reload.
Do not rely only on checking visible scene nodes. Save data must contain a persistent unique landmark record.

Example:

{
  "country_id": "ID",
  "landmark": {
    "id": "monas",
    "placed": true,
    "position": [0, 0, 0],
    "rotation": 0
  }
}

5. Globe World

The game starts with a 3D globe.

Features:

- Rotate globe.
- Zoom in and out.
- Select countries.
- Highlight selected country.
- Show flag.
- Show country name.
- Show landmark preview.
- Show country environment preview.
- Enter Country World button.
Only three countries are selectable in the initial release.

6. Countryball Character System

All characters must be spherical Countryballs. Never create human-shaped NPCs.

Character features:

- Country flag texture.
- Eyes and expressions.
- Rolling.
- Jumping.
- Bouncing.
- Sleeping.
- Dancing.
- Greeting.
- Happy and sad expressions.
Player and NPCs use the same reusable character system.

Avatar accessories:

- Hats.
- Glasses.
- Scarves.
- Capes.
- Backpacks.
- Flowers.
- Medals.
- Cultural accessories.
Accessories may be combined across nationalities without forced cultural restrictions.

7. Hybrid Building System

Support two placement modes.

Free Placement:

- Decorations.
- Trees.
- Rocks.
- Benches.
- Lamps.
- Outdoor objects.
Grid Placement:

- Buildings.
- Roads.
- Sidewalks.
- Railway tracks.
- Structured infrastructure.
Required features:

- Object preview.
- Placement validation.
- Grid snapping.
- Toggle grid.
- Rotate.
- Move.
- Duplicate.
- Delete.
- Save and load.
- Undo and redo where practical.
Building categories:

- Houses.
- Landmarks.
- Roads.
- Transportation.
- Nature.
- Outdoor furniture.
- Decorations.
- Infrastructure.
All buildings are exterior-only.

Do not implement:

- Interior gameplay.
- Enterable houses.
- Interior furniture.
- Interior decoration.
8. Living World System

The world must feel alive even when the player is not moving.

# Countryball NPC AI

NPC activities:

- Walking.
- Wandering.
- Socializing.
- Visiting shops.
- Visiting parks.
- Playing.
- Sleeping.
- Interacting.
# Animal AI

Animals:

- Wander.
- Eat.
- Sleep.
- Make sounds.
- Interact with the environment.
# Transportation AI

Vehicles automatically move along designated paths.

Road traffic:

- Cars.
- Buses.
- Motorcycles.
- Taxis.
- Trucks.
- Country-specific vehicles.
Rail:

- Passenger trains.
- Local trains.
- High-speed trains where appropriate.
Water:

- Boats.
- Ferries.
- Passenger ships.
Air:

- Passenger aircraft.
- Small aircraft.
- Helicopters.
Transportation systems must include:

- Waypoints.
- Vehicle paths.
- Stops.
- Traffic lights.
- Pedestrian crossings.
- Parking areas.
- Railway routes.
- Water routes.
- Airport routes.
# Day and Night

- Morning.
- Day.
- Afternoon.
- Night.
- Dynamic lighting.
- Street lights.
- Building lights.
- Time-dependent NPC activities.
# Weather

- Sunny.
- Cloudy.
- Rain.
- Fog.
- Snow where appropriate.
# Ambient Sound

- Birds.
- Wind.
- Traffic.
- Markets.
- Trains.
- Water.
- Waves.
- City ambience.
# Environment Animation

- Flowing rivers.
- Moving waves.
- Fountains.
- Moving trees.
- Moving clouds.
- Flying birds.
# Public Activities

- Markets.
- Parks.
- Public squares.
- Festivals.
- Parades.
- Fireworks.
- Seasonal events.
9. Transportation and Travel

Players can build transportation infrastructure:

- Roads.
- Bridges.
- Railways.
- Stations.
- Bus stops.
- Ports.
- Airports.
- Runways.
Future features:

- Ride vehicles.
- Drive selected vehicles.
- Ride trains.
- Travel between countries.
- Transportation tourism.
Direct vehicle driving is not required in the first prototype.

10. Photo Mode

Features:

- Free camera.
- Camera zoom.
- Camera rotation.
- Countryball poses.
- Emotes.
- Screenshot capture.
- Photo filters where practical.
11. Multiplayer

Future development:

- Local two-player.
- Shared camera.
- Split-screen.
- Shared world building.
- Shared interactions.
Multiplayer is not required in the first prototype.

12. Save System

Each country has independent save data.

Example:

WorldSaves/
├── ID/
├── MY/
└── SA/

Save:

- Country ID.
- World ID.
- Buildings.
- Object transforms.
- Colors.
- Player character.
- NPCs.
- Accessories.
- Time.
- Weather.
- Transportation.
- Landmark state.
- World settings.
Requirements:

- Autosave.
- Manual save.
- Multiple save slots.
- Versioning.
- Import/export backup.
Landmark uniqueness must persist after every save/load operation.

13. Technical Architecture

Engine: Godot 3.5.x.

Language: GDScript.

Renderer: Compatibility.

Development platform: PC Browser first. Final console target: Nintendo Switch, delivered as an authorized native Nintendo Switch package (`.nsp`) after porting, testing, signing, and platform approval.

Use:

- Modular scenes.
- Reusable managers.
- Data-driven country configurations.
- Shared gameplay systems.
- Country-specific asset packs.
Suggested folders:

CountryballWorld/
├── project.godot
├── scenes/
│   ├── main_menu/
│   ├── globe/
│   ├── countries/
│   │   ├── indonesia/
│   │   ├── malaysia/
│   │   └── saudi_arabia/
│   ├── characters/
│   ├── building/
│   ├── architecture/
│   ├── landmarks/
│   ├── transportation/
│   ├── living_world/
│   └── ui/
├── scripts/
│   ├── core/
│   ├── globe/
│   ├── country/
│   ├── character/
│   ├── building/
│   ├── landmark/
│   ├── npc/
│   ├── transportation/
│   ├── animals/
│   ├── environment/
│   ├── save/
│   └── ui/
├── assets/
│   ├── indonesia/
│   ├── malaysia/
│   ├── saudi_arabia/
│   ├── countryballs/
│   ├── landmarks/
│   ├── transportation/
│   ├── accessories/
│   ├── environment/
│   └── audio/
└── data/
    ├── countries/
    ├── architecture/
    ├── landmarks/
    ├── transportation/
    └── characters/

14. Performance Requirements

Optimize for browser performance.

Use:

- Low-poly meshes.
- Shared materials.
- LOD.
- Object pooling.
- Limited shadows.
- Scene streaming.
- Distance-based NPC simulation.
- Simplified vehicle path following.
- Limited active agents.
Initial test targets:

- 2–5 active NPCs.
- 3–8 active vehicles.
- 1–3 active animals (v2.6: the 22 new countries have up to 5; measured together with everything else and still smooth on the reference PC).
- 30–50 placed objects.
These are initial profiling targets, not guaranteed performance limits.

Do not load all three detailed country worlds simultaneously.

15. Development Roadmap

Prototype 0.1: Indonesia World, player, camera, ground, Joglo.

Prototype 0.2: Hybrid building system.

Prototype 0.3: Countryball NPCs and basic interactions.

Prototype 0.4: Indonesia transportation and traffic.

Prototype 0.5: Indonesia Living World.

Prototype 0.6: Malaysia World and authentic assets.

Prototype 0.7: Saudi Arabia World and authentic assets.

Prototype 0.8: Unique landmark integration: Monas, Petronas Twin Towers, and Kaaba.

Prototype 0.9: Three-country globe, save system, and complete country selection.

Prototype 1.0: Web optimization, QA, and initial browser release.

Console 1.1: Nintendo Switch native port, controller/UI adaptation, performance optimization, save integration, and platform QA.

Console 1.2: Final authorized Nintendo Switch package (`.nsp`) preparation, submission, approval, and release.

16. Non-Negotiable Design Rules

1. Exactly three initial countries: Indonesia, Malaysia, Saudi Arabia.
1. All three countries selectable from the beginning.
1. Countryballs must be spherical.
1. All Countryballs use national flags.
1. No human-shaped NPCs.
1. No combat.
1. No death.
1. No survival mechanics.
1. No resource grinding.
10. No mandatory missions.

11. No building interiors.

12. All buildings are exterior-only.

13. Authentic architecture is required.

14. Exactly one unique national landmark per country.

15. Landmarks cannot be duplicated.

16. Landmark state must persist in save data.

17. The Kaaba must be represented respectfully.

18. Living World must be optimized for browser performance.

19. All gameplay systems must be modular and reusable.

20. The project must remain compatible with a future authorized Nintendo Switch port.

17. Definition of Done

A feature is complete only when:

- Its scene and scripts exist.
- It runs in the pinned Godot 3.5.x version.
- Required references are valid.
- It works in the actual game.
- Save/load works where applicable.
- It does not break other country worlds.
- It has been tested or clearly marked as untested.
A placeholder must never be described as a finished feature.

18. Nintendo Switch Final Release Requirement

Nintendo Switch is an official target platform for the final game, not merely a future idea. The intended final deliverable is a native Nintendo Switch game package with the `.nsp` extension, produced through the authorized Nintendo development and publishing process.

# 18.1 Final Deliverables

The completed project is expected to produce:

1. A playable PC browser build (HTML5/WebAssembly).
1. A native Nintendo Switch build.
1. An authorized, installable Nintendo Switch package (`.nsp`) for the final release.
1. Release-ready game assets and configuration.
1. Platform-specific save, input, and performance integration.
1. QA and compatibility reports for supported target configurations.
The `.nsp` is a final platform package, not a normal Godot export preset or a file that can be generated from the browser build.

# 18.2 Nintendo Switch Porting Requirements

The Switch version must be treated as a native port. Do not assume that the Godot Web export can be converted directly into an `.nsp`.

The port requires:

- Appropriate Nintendo developer authorization and access to the official Nintendo SDK and documentation.
- Authorized development hardware or an approved development environment.
- A supported Godot-to-Switch native porting solution or an authorized porting partner.
- Platform-specific build, signing, packaging, and submission tools.
- Compliance with Nintendo technical requirements and release policies.
Do not attempt to bypass Nintendo security, signing, licensing, or platform restrictions. Do not use unofficial methods to create or install console packages.

If the development team does not have the required Nintendo access, continue development and testing on PC/Web and prepare a portable codebase. The actual `.nsp` generation must wait until an authorized Switch development route is available.

# 18.3 Cross-Platform Architecture

Keep gameplay systems and country content platform-independent wherever possible.

Separate platform-specific services behind interfaces/adapters:

- Input adapter.
- Save-data adapter.
- Screenshot/photo adapter.
- Audio and system settings adapter.
- Platform lifecycle and suspend/resume adapter.
Do not make core gameplay depend on browser-only APIs.

The Switch port must adapt:

- Joy-Con and Nintendo Switch Pro Controller input.
- Controller-first menus and navigation.
- Handheld and docked display modes.
- Safe-area and readable UI layouts.
- Console save-data conventions.
- Suspend/resume behavior.
- Platform-specific performance and memory limits.
# 18.4 Nintendo Switch Performance and QA

The Switch version must be profiled independently from the browser version.

Test:

- Stable frame pacing and target frame rate.
- Memory use and scene transitions.
- Globe and country loading.
- Dense Living World scenes.
- Vehicle and NPC simulation.
- Building placement and save/load.
- Long play sessions.
- Handheld and docked modes.
- Controller navigation across every menu.
- Suspend/resume and save integrity.
Reduce visual effects, NPC counts, traffic density, shadow quality, or asset complexity where required while preserving the game's core identity.

# 18.5 Nintendo Switch Definition of Done

The Nintendo Switch release is complete only when:

- The game has been ported to a native Switch build.
- All three countries are playable.
- Monas, Petronas Twin Towers, and Kaaba are implemented with the one-landmark-per-country rule.
- Core building and Living World systems work.
- Save/load works using the platform-appropriate save system.
- Controller input and all menus work.
- Performance and stability tests pass.
- Platform-specific requirements have been addressed.
- The authorized `.nsp` package has been built, signed, submitted, and approved through the official process.
A PC browser build, an HTML5 export, or a generic Godot project is not an `.nsp` and must never be described as one.

19. Updated Non-Negotiable Platform Rules

21. PC browser is the first development and playable target.

22. Nintendo Switch is the final console target.

23. The intended final Switch deliverable is an authorized native `.nsp` package.

24. Never claim an `.nsp` can be generated directly from the Godot Web export.

25. Nintendo Switch packaging must use an authorized SDK, signing, and release workflow.

26. Keep gameplay and content systems portable so the native port can reuse them.

27. Test the Switch port independently; browser performance does not guarantee Switch performance.

20. Final Product Output — Nintendo Switch NSP

This section is the definitive final-output requirement for the project and takes precedence over any wording that could imply that the browser build is the final release.

# 20.1 Required Final Output

The final product must be a native Nintendo Switch game distributed as an authorized `.nsp` package.

Expected final package name:

`CountryballWorld.nsp`

The package must contain the completed and tested Nintendo Switch version of Countryball World, including:

- Indonesia World.
- Malaysia World.
- Saudi Arabia World.
- Monas as Indonesia's one unique national landmark.
- Petronas Twin Towers as Malaysia's one unique national landmark.
- Kaaba as Saudi Arabia's one unique national landmark, represented respectfully.
- Countryball player and NPC systems.
- Hybrid building system.
- Living World simulation.
- Transportation and ambient activities.
- Country-specific environments and architecture.
- Nintendo Switch controller support.
- Nintendo Switch-compatible save/load.
- Handheld and docked display support.
# 20.2 Browser Build Is Not the Final Deliverable

The HTML5/WebAssembly build is required for early development, browser playtesting, and iteration.

It is not the final console product and must not be renamed or represented as an `.nsp`.

The final Switch version must be built as a native port using an authorized Nintendo development workflow. Do not assume that a Godot Web export can be converted directly into an `.nsp`.

# 20.3 Required Release Gate

The project may be called fully released only after:

1. The three-country game is implemented and tested.
1. The native Nintendo Switch port is complete.
1. Controller, save data, suspend/resume, handheld, and docked behavior are tested.
1. Performance, stability, and content checks pass.
1. The authorized Nintendo Switch package is built and signed using the official workflow.
1. Nintendo's applicable submission and approval process is completed.
If Nintendo developer access, SDK access, or an authorized porting solution is not yet available, mark the Switch package as pending authorized porting. Continue maintaining a portable codebase, but do not claim that the `.nsp` has been generated.

# 20.4 Required Claude/Developer Instruction

Do not stop development at the PC browser version. Architect the project from the beginning for a future native Nintendo Switch port. Keep platform-specific input, save, lifecycle, and system integration behind replaceable adapters. The final acceptance criterion is an authorized, tested Nintendo Switch `.nsp` release, not merely a playable web build.

21. Living World 2.0 — Dynamic Country Life

Living World 2.0 expands the existing Living World system so every country feels like an active, inhabited place. The world must not feel like a static collection of buildings or NPCs that only wander randomly.

Core principle:

Every place should have its own life and activity.

Examples:

- Stations have trains, arriving and departing passengers, and platform activity.
- Markets have vendors and visitors.
- Parks have Countryballs relaxing, playing, and socializing.
- Roads have moving traffic.
- Beaches have waves, birds, and boats.
- Landmarks have visitors taking photos.
- Villages have animals and everyday community activities.
All activities remain cozy, optional, non-combat, and free of mandatory missions.

# 21.1 Daily Countryball Activities

Countryball NPCs must have simple goals and varied daily routines instead of only random walking.

Possible activities:

- Visit a market.
- Buy or browse food.
- Sit in a park.
- Play football.
- Talk with other Countryballs.
- Walk around town.
- Take photos.
- Visit tourist attractions.
- Wait at a bus stop or station.
- Return home or to a rest area.
NPCs should have varied schedules so they do not all perform the same activity at the same time.

# 21.2 NPC Social Interaction

Countryballs should be able to interact with one another.

Examples:

- Two Countryballs meet and greet each other.
- One Countryball invites another to play.
- Groups gather in parks and public squares.
- Countryballs watch trains pass.
- Countryballs take photos near landmarks.
- NPCs react when the player approaches.
Use simple expression and animation states:

- Laugh.
- Surprise.
- Happy.
- Wave.
- Dance.
- Greet.
- Play.
- Watch.
- Take photo.
Interactions must be non-verbal or use simple icon/emote feedback where practical. Do not require complex dialogue systems for the initial implementation.

# 21.3 More Realistic Transportation Activity

Vehicles must have behaviors beyond continuously following a loop.

Examples:

- Buses stop at bus stops and wait for passengers.
- Taxis stop at designated pickup/drop-off areas.
- Cars obey traffic lights and stop at crossings.
- Trains stop at stations before departing.
- Boats arrive at and depart from ports.
- Aircraft taxi and use designated airport routes.
- Bicycles and different vehicle types use appropriate speeds.
Use waypoint routes, stop points, simple traffic rules, and scheduled or randomized departure intervals.

Passenger boarding can initially be represented with simple NPC movement and visual effects; complex vehicle interiors are not required.

# 21.4 Country-Specific Daily Life

## Indonesia

- Traditional market activity.
- Farmers working around rice fields.
- Countryballs playing in village fields.
- Angkot stopping to pick up and drop off passengers.
- Village and town public-square activities.
- Passenger trains passing and stopping at stations.
## Malaysia

- Pasar malam activity.
- Traditional Malay village activities.
- LRT and MRT trains passing and stopping.
- City park activities.
- Food market and outdoor dining activity.
## Saudi Arabia

- Traditional souq activity.
- Date-palm garden and oasis activities.
- Camels moving in suitable environments.
- Modern city public-space activities.
- Outdoor gathering spaces and culturally appropriate community activities.
Activities must be researched and represented appropriately. Do not assume that every activity occurs everywhere in a country.

# 21.5 Random World Events

Add optional ambient events that make play sessions feel different.

Examples:

- Parade: Countryballs gather along a route.
- Rain: NPCs move toward sheltered outdoor areas.
- Train arrival: passengers move toward the platform.
- Festival: activity increases in a designated public area.
- Fireworks: nearby NPCs look toward the sky.
- Strong wind: trees and flags react.
- Flock of birds: birds move together.
- Busy market period: more visitors appear.
World events are ambient and optional. They must not become mandatory missions, timed challenges, or punitive events.

Use configurable event schedules and cooldowns to avoid excessive repetition.

# 21.6 World Reaction System

The world should respond to the player's presence and actions.

Examples:

- Nearby Countryballs greet the player.
- NPCs wave back when the player waves.
- NPCs may join a ball game initiated by the player.
- Animals may approach or move away depending on the animal type.
- NPCs react to a vehicle horn where appropriate.
- Visitors near landmarks may take photos.
- Nearby NPCs can look toward interesting events.
Interactions should be simple, readable, and suitable for children.

# 21.7 Environmental Details

Add small ambient details that improve the sense of life:

- Birds fly, land on trees, and move between perches.
- Flags flutter.
- Water fountains animate.
- Fans and suitable outdoor machinery rotate.
- Rivers flow.
- Waves move.
- Trees respond to wind.
- Clouds move.
- Shop signs and exterior lights illuminate.
- Outdoor shop doors or shutters animate where appropriate.
- Cats sleep, dogs walk, and chickens forage in suitable settings.
These are outdoor environmental features. Do not add building interiors or indoor gameplay.

# 21.8 Contextual Ambient Audio

Audio should change according to location, weather, and time.

Examples:

- Village: chickens, birds, wind, and rural ambience.
- Market: vendor ambience and crowd murmur.
- Road: cars, motorcycles, and occasional horns.
- Station: train movement and station announcements.
- Beach: waves, wind, and seabirds.
- Desert: wind and appropriate desert ambience.
- Park: birds, leaves, and fountains.
- Night: suitable nighttime ambience.
Use soft background music and distinct ambient sound palettes for Indonesia, Malaysia, and Saudi Arabia.

Avoid excessive audio overlap. Provide volume controls and the ability to reduce or mute ambient audio.

# 21.9 Seasonal and Special Events

Add optional events and visual changes:

- Cultural festivals.
- New Year celebrations.
- Parades.
- Night markets.
- Public park events.
- Fireworks.
- Seasonal decorations.
Events must be appropriate to each country's cultural context. Religious activities and sacred places must not be reduced to generic decorative entertainment.

# 21.10 Player Activities

Players should have optional activities that do not require mission completion.

Examples:

- Play football.
- Take photos.
- Have a picnic.
- Ride a bicycle.
- Fish at suitable locations.
- Dance and use emotes.
- Watch trains, boats, or aircraft.
- Visit markets and public spaces.
- Interact with animals.
- Join suitable public activities.
Direct vehicle driving remains a later feature unless explicitly added to a future milestone.

# 21.11 Living World Simulation Levels

Use distance-based simulation to keep the browser and future Switch port performant.

| Simulation level | Behavior |

|---|---|

| Near Player | Full lightweight AI, interaction, and animation |

| Medium Distance | Simplified AI and reduced animation |

| Far Distance | Statistical or scheduled activity simulation |

| Outside Active World | Scene or simulation inactive |

Do not run full AI and animation for every NPC and vehicle in the world.

Use:

- Waypoints.
- Lightweight state machines.
- Activity schedules.
- Object pooling.
- Distance-based activation.
- Event cooldowns.
- Reusable interaction components.
# 21.12 Living World Managers

Extend the project architecture with:

LivingWorld/
├── NPCManager
├── NPCInteractionManager
├── NPCScheduleManager
├── TrafficManager
├── PublicActivityManager
├── AnimalManager
├── WorldEventManager
├── WorldReactionManager
├── AmbientAudioManager
├── WeatherManager
└── TimeManager

Managers should be modular and reusable across Indonesia, Malaysia, and Saudi Arabia. Country-specific activity data must be configurable rather than hardcoded into shared systems.

# 21.13 Living World Development Priority

## P1 — Required early priorities

- Countryballs walk and greet one another.
- Vehicles move along routes.
- Markets and parks have visible ambient activity.
- Day/night cycle.
- Contextual ambient audio.
## P2 — Secondary priorities

- NPC daily routines.
- Animals with simple behaviors.
- World Reaction system.
- Random World Events.
## P3 — Later enhancements

- Country-specific festivals.
- More player activities.
- Richer NPC social interactions.
- Expanded seasonal events.
22. Updated Living World Definition of Done

Living World is considered implemented only when:

- NPCs perform more than random wandering.
- At least several distinct ambient activities can be observed.
- NPCs can perform basic social interactions.
- Vehicles use routes and appropriate stop behavior.
- Public areas have context-appropriate activities.
- Environmental animations and ambient audio respond to location or conditions.
- Player proximity or simple actions can trigger world reactions.
- Simulation is distance-aware and profiled for target platforms.
- Country-specific activity configurations work independently.
- No interior gameplay is introduced.
- The systems remain compatible with the intended native Nintendo Switch port.
23. Updated Development Roadmap

The following additions extend the existing roadmap without removing the three-country and Nintendo Switch requirements.

Living World 2.0 P1: Daily NPC movement, greetings, route-based traffic, market/park activity, day/night, and ambient sound.

Living World 2.0 P2: NPC schedules, animal behaviors, world reactions, and random ambient events.

Living World 2.0 P3: Country-specific festivals, expanded social interactions, and optional player activities.

Nintendo Switch QA: Profile the expanded simulation independently on authorized Switch development hardware and reduce active agents or effects where required.

24. Updated Non-Negotiable Design Rules

28. Every public place should have context-appropriate ambient activity.

29. Countryball NPCs should have varied routines and simple social interactions, not only random wandering.

30. Transportation must use routes and appropriate stop behavior.

31. The world should react to player proximity and selected player actions.

32. Random world events must remain optional and non-punitive.

33. Country-specific activities must be culturally and geographically appropriate.

34. Living World simulation must use distance-based optimization.

35. Ambient audio must be contextual and adjustable.

36. No Living World feature may introduce building interiors or indoor gameplay.

25. Icon-First Simulation Game UI

The user interface must follow the visual language of modern cozy simulation, sandbox, and city-building games. Menus should be icon-first, clean, visual, and easy for children to understand.

The goal is to avoid text-heavy menus. Use recognizable illustrated icons as the primary navigation method, with short labels only where needed.

# 25.1 Core UI Principles

- Prefer icons over long text labels.
- Use simple, consistent, friendly 2D icons.
- Use a cohesive icon family with matching stroke weight, proportions, and visual style.
- Use color and shape to distinguish categories.
- Keep the main gameplay screen clean and uncluttered.
- Show only relevant controls for the current context.
- Use short tooltips or small labels on hover, focus, or selection.
- Support mouse, keyboard, and controller navigation.
- Make icons large enough to recognize on a TV from a normal viewing distance.
- Avoid relying on color alone to communicate meaning.
- Use clear confirmation for destructive actions such as deleting placed objects.
- Keep important actions reachable with few interactions.
# 25.2 Main Gameplay HUD

Use a compact icon toolbar instead of large text menus.

Suggested main HUD icons:

- 🏠 Home / Main Menu.
- 🧱 Build Mode.
- 🌳 Nature and Decorations.
- 🏛️ Buildings and Landmarks.
- 🚗 Transportation.
- 🙂 Countryball and NPC interactions.
- 🎒 Avatar and Accessories.
- 📷 Photo Mode.
- 🌤️ Weather and Time.
- ⚙️ Settings.
These emoji are conceptual references only. In the actual game, use a consistent custom icon set or suitable vector/raster icon assets rather than mixing emoji styles.

# 25.3 Build Mode Icon Categories

The Build Menu should use large visual category tiles or tabs.

Categories:

- 🏠 Houses.
- 🏛️ National Landmark.
- 🛣️ Roads and Infrastructure.
- 🚆 Railways and Stations.
- 🚗 Vehicles and Transportation.
- 🌳 Nature.
- 🪑 Outdoor Furniture.
- 💡 Decorations and Lighting.
- 🐾 Animals and Habitat Objects.
Each category should display an icon and, when useful, a short localized label. Avoid long descriptions in the main menu.

Object cards should prioritize:

- 3D thumbnail or clear icon.
- Object name in a short label.
- Placement type indicator (free/grid/both).
- Unique or unavailable state where applicable.
# 25.4 Contextual Building Controls

When an object is selected, display a small contextual toolbar with icons:

- Move.
- Rotate left/right.
- Duplicate.
- Delete.
- Confirm.
- Cancel.
- Toggle grid snapping.
Do not show every tool when it is not relevant. For example, hide Duplicate when the selected object is a unique national landmark.

Use short tooltips and controller button hints.

# 25.5 National Landmark UI

Show each country's unique landmark as a large visual card:

- Indonesia: Monas.
- Malaysia: Petronas Twin Towers.
- Saudi Arabia: Kaaba.
The card should show a recognizable image or 3D thumbnail and a clear status icon:

- Available.
- Already placed.
Do not allow duplicate placement. The Kaaba must use its dedicated respectful placement and interaction rules.

# 25.6 Country Selection UI

The globe selection interface should be visual-first.

For each of the three countries, show:

- Country flag.
- Country name.
- Small world preview.
- Landmark preview.
- Enter World action.
Avoid text-heavy country descriptions. Use short labels and visual previews.

# 25.7 Icon and Tooltip Behavior

- Mouse hover: show a concise tooltip.
- Keyboard focus: show the same tooltip.
- Controller focus: show the same tooltip and button hint where appropriate.
- Touch input, if supported: use tap to select and a second contextual action where necessary.
- Icons must have accessible names for assistive technology where supported.
- Do not make essential actions depend on hover alone.
# 25.8 Visual Style

Use a friendly simulation-game UI:

- Rounded corners.
- Soft shadows or subtle outlines.
- Clear selected and disabled states.
- Warm, readable colors that fit the cozy world.
- Simple illustrations and silhouettes.
- Consistent spacing.
- Limited on-screen text.
- Subtle animations when opening menus or selecting tools.
Do not copy proprietary UI artwork from another game. Create an original visual system inspired by common cozy simulation and city-building conventions.

# 25.9 Nintendo Switch and Controller Requirements

The icon-first UI must work well with:

- Mouse and keyboard on PC.
- Joy-Con.
- Nintendo Switch Pro Controller.
Requirements:

- Every icon button must be reachable through controller focus.
- Provide visible focus states.
- Show contextual controller button hints.
- Support confirm and cancel conventions.
- Avoid tiny icons that are difficult to see in handheld or docked mode.
- Ensure menu navigation works without a mouse.
# 25.10 UI Definition of Done

The icon-first UI is complete when:

- Main gameplay actions are represented by recognizable icons.
- Main menus are not dominated by text.
- Build categories are visually identifiable.
- Contextual controls appear only when relevant.
- Tooltips or short labels clarify unfamiliar icons.
- Mouse, keyboard, and controller navigation work.
- Icons remain readable at target resolutions and TV viewing distances.
- The UI is consistent across Indonesia, Malaysia, and Saudi Arabia.
- The interface remains usable for children aged approximately 6–9.
26. Updated Non-Negotiable UI Rules

37. Use an icon-first interface inspired by cozy simulation and city-building games.

38. Avoid text-heavy menus and long text labels.

39. Use a consistent original icon family across the entire game.

40. Provide short tooltips or labels so icons remain understandable.

41. Make all important UI actions accessible by controller, not mouse hover alone.

42. Keep icons readable on both handheld screens and televisions.

43. Show contextual tools only when relevant to the current selection or mode.

27. Expanded Countryball Avatar and Outfit Customization

Avatar customization is a major feature that makes Countryballs feel personal, varied, expressive, and alive.

Players must be able to customize their own Countryball and, where supported, NPC Countryballs using a modular cosmetic system.

# 27.1 Core Character Shape Rule

All player characters and NPCs must remain recognizable spherical Countryballs.

- The base body remains a sphere with the country's flag.
- Accessories and clothing must be designed to fit around or attach to the spherical body.
- Clothing must not turn a Countryball into a human-shaped character.
- Do not add human arms, legs, torsos, or human anatomy.
- Use small stylized visual adaptations when an item normally belongs to a human outfit.
- Preserve visible flag identity wherever practical.
# 27.2 Avatar Customization Categories

Provide a modular wardrobe with the following categories:

## Head and Hair

- Hair tufts.
- Short stylized hair.
- Curly hair.
- Long hair adapted as a decorative wrap or stylized silhouette around the sphere.
- Side-swept hair.
- Spiky hair.
- Hair accessories.
- Headbands.
Hair must be a cosmetic layer attached to the spherical character, not a human head model.

## Eyewear

- Round glasses.
- Square glasses.
- Sunglasses.
- Sport glasses.
- Safety glasses.
- Monocles or novelty eyewear where suitable.
## Hats and Headwear

- Baseball caps.
- Beanies.
- Bucket hats.
- Cowboy hats.
- Berets.
- Top hats.
- Sun hats.
- Helmets.
- Blangkon and other optional cultural headwear.
- Other country-specific or themed hats.
## Clothing and Body Wear

- T-shirts.
- Hoodies.
- Sweaters.
- Jackets.
- Coats.
- Vests.
- Jerseys.
- Capes.
- Robes and jubah-style garments.
- Scarves.
- Ponchos.
Clothing must be represented as spherical wraps, fitted shells, decorative overlays, or compact accessories that preserve the Countryball silhouette.

## Lower-Body and Full Outfit Cosmetics

- Stylized pants wraps.
- Shorts wraps.
- Sport outfit shells.
- Pajama-style decorative wraps.
- Full outfit sets.
Do not create separate human legs or a humanoid lower body. Pants and shorts should be adapted into visual bands, wraps, or compact costume shells suitable for a sphere.

## Back and Side Accessories

- Backpacks.
- Small bags.
- Wings as fantasy cosmetics where appropriate.
- Capes.
- Flags.
- Musical instruments as carried props.
- Sports equipment.
- Travel accessories.
## Neck and Small Accessories

- Scarves.
- Bow ties.
- Ties.
- Medals.
- Neck decorations.
- Flowers.
- Badges.
- Small jewelry-style decorations.
## Special and Themed Items

- Festival accessories.
- Sports accessories.
- School-themed accessories.
- Travel-themed accessories.
- Seasonal accessories.
- Funny novelty items.
- Country-specific optional cultural accessories.
# 27.3 Modular Outfit Slots

Use independent cosmetic slots so players can combine items.

Suggested slots:

- Hair.
- Headwear.
- Eyewear.
- Face Decoration.
- Upper Outfit.
- Lower Outfit.
- Neck.
- Back.
- Side Accessory.
- Special.
Support compatible combinations while preventing obvious visual clipping.

Some items may occupy multiple slots. For example, a full jubah outfit may use both Upper Outfit and Lower Outfit slots, while a helmet may hide selected hair accessories.

# 27.4 Color and Style Variants

Where appropriate, cosmetic items may support:

- Multiple color variants.
- Material variants.
- Pattern variants.
- Seasonal variants.
Do not recolor national flag textures or distort the base country identity.

Some culturally significant clothing and symbols should retain respectful and accurate designs rather than being arbitrarily recolored.

# 27.5 Country-Specific and Universal Cosmetics

The wardrobe should contain both:

- Universal cosmetics that any Countryball can wear.
- Optional country-inspired cosmetics based on researched cultural references.
Examples:

- Indonesia: blangkon-inspired headwear, batik-inspired decorative wrap, local festival accessories.
- Malaysia: songkok-inspired headwear, baju Melayu-inspired spherical outfit, local cultural accessories.
- Saudi Arabia: ghutra/shemagh-inspired headwear, agal-inspired accessory, jubah-inspired spherical outfit.
These items are optional cosmetics, not mandatory national uniforms. Players may combine accessories across nationalities.

Represent cultural clothing respectfully. Do not turn religious garments or sacred symbols into jokes or inappropriate novelty items.

# 27.6 Avatar Editor UI

The Avatar Editor must follow the icon-first UI system.

Requirements:

- Large category icons.
- Character preview in the center.
- Item thumbnails.
- Rotate character preview.
- Zoom in and out.
- Equip and unequip items.
- Color variant selection where supported.
- Randomize outfit option.
- Save outfit presets.
- Reset to default appearance.
Use short labels and tooltips rather than text-heavy menus.

# 27.7 Outfit Presets

Allow players to save multiple outfit presets.

Example presets:

- Everyday.
- Sport.
- Travel.
- Festival.
- Formal.
- Sleep.
- Custom.
Presets must be saved per player profile and restored when loading the game.

# 27.8 NPC Visual Diversity

NPC Countryballs should use varied outfits so the world does not look populated by identical characters.

Requirements:

- Assign different cosmetic combinations to NPCs.
- Use country-appropriate and universal cosmetic pools.
- Avoid excessive repetition among nearby NPCs.
- Keep NPC cosmetic combinations deterministic or saveable where appropriate.
- Use a limited number of shared cosmetic assets to preserve browser and Switch performance.
NPC outfits may change according to activity:

- Sports accessories during play.
- Travel accessories near stations or airports.
- Weather-appropriate accessories during rain or cold conditions.
- Festival accessories during public events.
Do not force every NPC in a country to wear the same traditional clothing.

# 27.9 Animation and Cosmetic Compatibility

Accessories must remain attached correctly during:

- Idle.
- Rolling.
- Jumping.
- Bouncing.
- Sleeping.
- Dancing.
- Greeting.
- Emotes.
Use attachment points and reusable cosmetic scenes.

Check:

- Clipping.
- Floating accessories.
- Incorrect scale.
- Rotation errors.
- Flag visibility.
- Collision with the camera.
Cosmetics should not alter gameplay physics unless a future feature explicitly requires it.

# 27.10 Asset and Data Structure

Use data-driven cosmetic definitions.

Example:

{
  "id": "blangkon_001",
  "name": "Blangkon",
  "category": "headwear",
  "slot": "headwear",
  "scene": "res://scenes/avatar/headwear/blangkon.tscn",
  "compatible_countries": ["ID", "MY", "SA"],
  "color_variants": ["default"],
  "hide_slots": [],
  "is_cultural_item": true
}

Suggested folders:

assets/
└── avatar/
    ├── hair/
    ├── eyewear/
    ├── headwear/
    ├── upper_outfits/
    ├── lower_outfits/
    ├── full_outfits/
    ├── neck_accessories/
    ├── back_accessories/
    ├── side_accessories/
    └── special/

scenes/
└── avatar/
    ├── avatar_editor.tscn
    ├── cosmetic_attachment.tscn
    └── outfit_preview.tscn

scripts/
└── avatar/
    ├── avatar_manager.gd
    ├── cosmetic_manager.gd
    ├── outfit_preset_manager.gd
    └── npc_outfit_generator.gd

data/
└── accessories/
    ├── hair.json
    ├── eyewear.json
    ├── headwear.json
    ├── outfits.json
    └── accessories.json

# 27.11 Save Data

Save:

- Equipped cosmetic IDs.
- Color variants.
- Outfit presets.
- Player avatar configuration.
- NPC outfit assignments where persistence is required.
Do not save duplicate mesh data for each character. Save cosmetic IDs and configuration, then instantiate shared assets.

# 27.12 Performance Requirements

- Reuse cosmetic meshes and materials.
- Use shared resources.
- Limit simultaneous cosmetic variants on distant NPCs.
- Use simplified cosmetic rendering for distant NPCs.
- Avoid excessive transparent layers.
- Use LOD or reduced detail where appropriate.
- Keep the system compatible with browser and future Switch performance budgets.
# 27.13 Avatar Customization Definition of Done

The feature is complete when:

- Players can equip and remove cosmetics from multiple categories.
- Hair, glasses, hats, upper clothing, lower clothing, jubah/robe-style outfits, and accessories are supported.
- Countryballs remain spherical.
- Cosmetics remain attached during core animations.
- NPCs show varied cosmetic combinations.
- Outfit presets save and load correctly.
- The avatar editor uses icon-first navigation.
- Cultural items are optional and respectfully represented.
- The system works across Indonesia, Malaysia, and Saudi Arabia.
- Performance remains acceptable on the intended platforms.
28. Updated Non-Negotiable Avatar Rules

44. Countryballs must remain spherical even when wearing clothing or accessories.

45. Never convert Countryballs into humanoid characters.

46. Avatar cosmetics must be modular and combinable.

47. Support hair, glasses, hats, upper clothing, lower clothing, robes/jubah, and additional accessories.

48. NPCs must have visual variety and should not all look identical.

49. Cultural accessories are optional and must be represented respectfully.

50. Cosmetics must not obscure the national flag identity unnecessarily.

51. Cosmetic systems must be data-driven and reusable across all three countries.

52. Avatar customization must use the icon-first UI system.

29. Complete City Building and Urban Environment System

Countryball World must support building complete, believable towns and cities. A country world must not look empty or consist of only a few landmark buildings. Each country needs a broad collection of residential, commercial, public, civic, industrial, tourism, transport, utility, and outdoor assets.

The goal is to let players create anything from a small village to a busy modern city while preserving the authentic architectural identity of Indonesia, Malaysia, and Saudi Arabia.

All buildings and structures are exterior-focused. No enterable interiors, indoor gameplay, or interior furniture systems are required.

# 29.1 Building Variety and Density

Provide a large and varied collection of buildings for each country.

Requirements:

- Each country must have many building models, not just recolors of the same model.
- Include small, medium, and large building sizes.
- Include low-rise, mid-rise, and high-rise buildings where appropriate.
- Include traditional, contemporary, and modern architecture.
- Provide different facades, roof shapes, colors, materials, signage, and footprints.
- Provide modular building parts where practical.
- Include corner buildings, narrow lots, wide lots, and buildings designed for different street types.
- Use visual variation to prevent repeated-looking streets.
- Use procedural or rule-based placement for ambient city blocks where useful, while keeping player-built structures editable.
- Support dense downtown areas, suburban neighborhoods, traditional villages, commercial streets, and rural settlements.
Do not generate cities by repeating one building model many times. Reuse shared materials and modular parts for performance, but preserve visible architectural variety.

# 29.2 Residential Buildings

Include a broad range of homes and residential structures.

Categories:

- Small village houses.
- Traditional houses.
- Detached family houses.
- Semi-detached houses.
- Row houses and terraced houses.
- Townhouses.
- Low-rise apartment blocks.
- Mid-rise apartment buildings.
- High-rise residential towers.
- Luxury villas.
- Rural homes.
- Worker or staff housing where contextually appropriate.
- Residential compounds and gated neighborhoods.
- Student or shared accommodation buildings as exterior assets.
Each category should have multiple visual variants and country-appropriate architectural styles.

# 29.3 Commercial Buildings

Include everyday commercial buildings so streets look active.

Categories:

- Small shops.
- Convenience stores.
- Supermarkets.
- Traditional markets.
- Covered market halls.
- Night market stalls.
- Shopping malls.
- Department stores.
- Shophouses.
- Restaurants.
- Cafes.
- Bakeries.
- Food stalls and kiosks.
- Barbershops and salons.
- Clothing stores.
- Electronics stores.
- Bookshops and stationery shops.
- Pharmacies.
- Banks and ATMs.
- Petrol stations and EV charging stations.
- Car dealerships and repair shops.
- Warehouses and delivery depots.
- Office buildings and business centers.
Commercial buildings should have exterior signs, shopfronts, awnings, windows, entrances, outdoor seating, and suitable street props. Do not require enterable interiors.

# 29.4 Public, Civic, and Community Buildings

Include buildings and facilities needed for a functioning town or city.

Categories:

- City hall and municipal offices.
- Community halls.
- Libraries.
- Museums.
- Cultural centers.
- Convention and exhibition centers.
- Post offices.
- Police stations.
- Fire stations.
- Ambulance and emergency service stations.
- Courts and administrative buildings.
- Public toilets as exterior facilities.
- Shelters and information kiosks.
- Places of worship appropriate to the country and neighborhood.
- Cemeteries and memorial grounds where appropriate and respectfully represented.
Religious and culturally significant buildings must be represented accurately and respectfully. The Kaaba remains the unique Saudi national landmark and must follow its dedicated respectful placement rules.

# 29.5 Education Buildings

Include:

- Kindergartens and preschools.
- Primary schools.
- Secondary schools.
- Colleges.
- Universities.
- Training centers.
- Student activity and sports facilities.
Add exterior playgrounds, school yards, gates, signs, bicycle parking, and school bus stops where appropriate.

# 29.6 Healthcare Buildings

Include:

- Small clinics.
- Community health centers.
- Hospitals.
- Specialist medical centers.
- Dental clinics.
- Pharmacies.
- Veterinary clinics.
Include exterior ambulance bays, drop-off zones, parking, signs, and accessible pedestrian paths.

# 29.7 Recreation, Sports, and Tourism Buildings

Include:

- Sports halls.
- Football fields and stadiums.
- Badminton and basketball courts.
- Swimming pools as outdoor facilities.
- Gyms and fitness centers.
- Playgrounds.
- Parks and botanical gardens.
- Zoos and animal parks.
- Aquariums.
- Theme parks.
- Cinemas and entertainment centers.
- Tourist information centers.
- Hotels.
- Resorts.
- Hostels and guesthouses.
- Motels.
- Convention hotels.
- Observation towers.
- Scenic viewpoints.
- Public event stages.
Hotels and other buildings are exterior-only visual and simulation assets. Do not add room interiors or indoor gameplay.

# 29.8 Industrial, Agricultural, and Service Buildings

Include suitable exterior assets for the economy and surrounding environment:

- Factories.
- Workshops.
- Small production buildings.
- Industrial warehouses.
- Logistics centers.
- Distribution depots.
- Farms and barns.
- Greenhouses.
- Agricultural storage.
- Sawmills or other context-appropriate facilities.
- Water treatment facilities.
- Recycling centers.
- Waste collection depots.
- Maintenance yards.
Industrial facilities should be placed in suitable zones and should not dominate residential or scenic areas unless the player chooses to build an industrial district.

# 29.9 Transportation Buildings and Infrastructure

Include complete transportation facilities.

Road infrastructure:

- Local streets.
- Main roads.
- Highways.
- Roundabouts.
- Intersections.
- Bridges.
- Tunnels.
- Overpasses.
- Underpasses.
- Sidewalks.
- Crosswalks.
- Bicycle lanes.
- Bus lanes.
- Road barriers.
- Traffic signs.
- Road markings.
- Streetlights.
- Bus stops and shelters.
- Taxi stands.
- Parking lots and parking garages.
Rail infrastructure:

- Small local stations.
- Urban rail stations.
- Large passenger stations.
- Railway platforms.
- Railway crossings.
- Depots.
- Train maintenance facilities.
- Elevated rail structures.
- Underground station entrances as exterior assets.
Air and water infrastructure:

- Airports.
- Terminals as exterior assets.
- Runways and taxiways.
- Hangars.
- Control towers.
- Ports.
- Ferry terminals.
- Marinas.
- Docks.
- Lighthouses.
- Boat repair facilities.
The existing transport AI must connect to these facilities through routes, stops, and designated paths.

# 29.10 City Utilities and Essential Infrastructure

A believable city needs utility and service infrastructure.

Include:

- Electrical substations.
- Power plants where suitable.
- Solar farms.
- Water towers.
- Water treatment plants.
- Pumping stations.
- Reservoirs.
- Drainage channels.
- Storm drains.
- Sewage treatment facilities.
- Waste bins.
- Recycling points.
- Garbage collection vehicles.
- Street cleaning vehicles.
- Utility poles.
- Power lines.
- Telecommunications towers.
- Small cellular antennas.
- Internet and communication cabinets.
- Fire hydrants.
- Public lighting.
- Retaining walls and flood barriers where appropriate.
These assets should be visually integrated into streets and neighborhoods without overwhelming the scene.

# 29.11 Outdoor City Props and Streetscape

Provide many small outdoor assets to avoid empty streets.

Include:

- Trees and planters.
- Benches.
- Bus shelters.
- Street signs.
- Direction signs.
- Country flags.
- Banners.
- Billboards.
- Shop signs.
- Street clocks.
- Public art and statues.
- Fountains.
- Waste bins.
- Recycling bins.
- Mailboxes.
- Bicycle racks.
- Bollards.
- Fences and gates.
- Walls.
- Hedges.
- Street vendors.
- Outdoor tables and chairs.
- Umbrellas and awnings.
- Market stalls.
- Playground equipment.
- Sports equipment.
- Decorative lighting.
- Seasonal decorations.
# 29.12 Country-Specific Architecture and City Identity

The shared catalog must support country-specific building collections.

## Indonesia

Include:

- Traditional Javanese houses and compounds.
- Rumah Joglo and Limasan.
- Minangkabau Rumah Gadang.
- Toraja Tongkonan.
- Balinese architecture.
- Indonesian kampung houses.
- Modern Indonesian residential neighborhoods.
- Ruko and shophouses.
- Warungs and local food stalls.
- Pasar tradisional.
- Modern malls and office towers.
- Schools, clinics, hospitals, mosques, churches, temples, and other appropriate community facilities.
- Indonesian bus stops, stations, terminals, and transport facilities.
- Tropical drainage, roadside stalls, neighborhood gates, and local streetscape props.
## Malaysia

Include:

- Traditional Malay kampung houses.
- Stilt houses where appropriate.
- Malay timber architecture.
- Shophouses.
- Modern terrace houses.
- Condominiums and apartment towers.
- Shop lots.
- Hawker centers and pasar malam stalls.
- Shopping malls and office towers.
- Schools, clinics, hospitals, community facilities, and appropriate places of worship.
- LRT and MRT stations.
- Tropical urban parks and streetscape assets.
## Saudi Arabia

Include:

- Traditional Najdi houses.
- Mud-brick architecture.
- Courtyard-style exterior compounds.
- Modern villas.
- Apartment buildings.
- Modern office towers.
- Traditional souq buildings.
- Shopping centers.
- Hotels and resorts.
- Schools, clinics, hospitals, and civic buildings.
- Mosques and religious architecture represented respectfully.
- Desert road infrastructure.
- Date-palm farms, oasis facilities, and suitable agricultural buildings.
- Bus and railway stations.
- Airport and logistics facilities.
- Shade structures and climate-appropriate streetscape assets.
These are asset directions, not a requirement to put every building type in every neighborhood. Placement should reflect geography, local context, and plausible urban planning.

# 29.13 City Layout and Zoning Tools

Provide optional planning tools to help players create coherent cities.

Suggested zones:

- Residential.
- Commercial.
- Mixed-use.
- Civic and public services.
- Education.
- Healthcare.
- Recreation.
- Industrial and logistics.
- Agriculture.
- Tourism.
- Transport.
Zoning is a creative organization tool, not a compulsory management or resource system.

Support:

- Road-based block layouts.
- Neighborhood layouts.
- Main street and town center layouts.
- Traditional village layouts.
- Modern city layouts.
- Industrial districts.
- Waterfront districts.
- Parks and green corridors.
Players must remain free to place individual buildings manually. Do not force zoning rules or introduce city-management penalties.

# 29.14 Building Catalog and Asset Metadata

All buildings must use data-driven metadata.

Suggested fields:

- Building ID.
- Display name.
- Country compatibility.
- Architectural style.
- Category.
- Subcategory.
- Scene or prefab path.
- Footprint dimensions.
- Height class.
- Placement mode: free, grid, or both.
- Rotation support.
- Scale support if allowed.
- Recolor support if allowed.
- LOD references.
- Thumbnail reference.
- Optional zone tags.
- Unique landmark flag.
The catalog must support filtering by category, country, size, and architectural style.

# 29.15 City Variety and Procedural Dressing

To make towns feel populated:

- Use several building variants per category.
- Combine modular facades, roofs, windows, doors, signs, and materials.
- Vary building height and footprint.
- Add corner lots and street-facing commercial buildings.
- Add trees, poles, signs, parked vehicles, and street props.
- Use procedural dressing for background city blocks when useful.
- Keep important player-built objects editable and saveable.
- Avoid placing buildings in nonsensical locations, such as blocking roads or occupying water without a suitable foundation.
Procedural generation must respect country-specific asset pools and chosen environment types.

# 29.16 Building Interaction and Living World Integration

Buildings should contribute to the Living World even without interiors.

Examples:

- Countryballs visit shops and gather outside.
- Visitors take photos near landmarks and tourist attractions.
- Students gather near school entrances and playgrounds.
- Patients and visitors appear near clinic or hospital entrances in a non-medicalized, child-friendly way.
- Passengers wait near bus stops and stations.
- Customers gather around market stalls and cafes.
- Hotel guests appear in outdoor entrance and garden areas.
- Workers and delivery vehicles appear near warehouses and service facilities.
- Park visitors use benches, playgrounds, and outdoor sports areas.
Use simple exterior activity points and NPC destinations. Do not simulate indoor rooms or require NPCs to enter buildings.

# 29.17 Building Menu and Icon-First UX

The building catalog must follow the existing icon-first UI rules.

Use visual category icons and 3D thumbnails instead of long text lists.

Suggested top-level categories:

- Homes.
- Shops.
- Hotels.
- Offices.
- Public Buildings.
- Schools.
- Healthcare.
- Sports and Recreation.
- Tourism.
- Industry.
- Transport.
- Utilities.
- Roads.
- Nature.
- Decorations.
- National Landmark.
Use subcategory icons, filters, and short labels. Allow browsing with mouse, keyboard, and controller.

# 29.18 Asset Production Strategy

The game must support a large building catalog without requiring every asset to be handcrafted as a completely separate high-cost model.

Use:

- Modular building kits.
- Shared materials.
- Reusable window, door, roof, and facade components.
- Country-specific material and architectural kits.
- LOD variants.
- Simple background building variants.
- Higher-detail hero assets for important landmarks and signature buildings.
Prioritize a representative starter set for each country, then expand the catalog in batches.

Do not claim that a large catalog is complete until the actual assets exist and are integrated into the game.

# 29.19 Initial City Asset Coverage

The first playable release should have enough variety to create a believable small town and a basic city district in each country.

Minimum content targets for the initial full three-country release:

- At least 12 distinct residential building models per country.
- At least 10 distinct commercial building models per country.
- At least 8 distinct public, civic, education, or healthcare building models per country.
- At least 6 distinct recreation, tourism, industrial, or service building models per country.
- At least 20 outdoor props and streetscape assets per country.
- A shared infrastructure collection with country-specific visual variants.
- One unique national landmark per country, subject to the existing uniqueness rule.
These are minimum content targets for the full three-country release, not requirements for the first tiny vertical slice. Variants must be meaningfully different in silhouette, layout, facade, or function; simple recolors alone do not count as distinct models.

# 29.20 City System Definition of Done

The city building system is complete when:

- Players can build coherent villages and city districts.
- All major city needs have corresponding exterior building or infrastructure assets.
- Each country has its own authentic building collection.
- Residential, commercial, public, education, healthcare, recreation, tourism, industrial, transport, and utility categories are represented.
- Streets can be dressed with suitable outdoor props.
- Building variety prevents obvious repetition.
- NPC activities connect to relevant exterior buildings and public spaces.
- Building placement, save/load, and performance work.
- No interior gameplay or interior furniture is required.
- The three unique national landmarks remain protected from duplication.
30. Updated Non-Negotiable City Rules

53. Each country must have a broad and varied collection of houses, hotels, offices, shops, and public buildings.

54. The city catalog must cover residential, commercial, civic, education, healthcare, recreation, tourism, industrial, transportation, and utility needs.

55. Cities must support both traditional villages and modern urban districts.

56. Country-specific architecture must be authentic and visually varied.

57. Do not create dense cities by repeating one building model or using only recolors.

58. Include streetscape props and infrastructure so roads and public spaces do not look empty.

59. Buildings are exterior-only; do not add enterable interiors or indoor gameplay.

60. Zoning is optional and must not restrict creative building.

61. Building catalogs must be data-driven and use the icon-first UI.

62. NPC activities should use exterior destinations around appropriate buildings.

63. Preserve one unique national landmark per country.

31. Expanded Avatar Roster and Character Variety

# 31.1 Objective

Countryball World must offer a large, welcoming selection of distinct avatars so players can quickly find a character they like. Avatar variety is a core feature, not something limited to changing a hat or recoloring the same character.

Every avatar must retain the recognizable spherical Countryball body, country flag identity, and expressive eyes. Do not turn Countryballs into human-shaped characters.

# 31.2 Playable Avatar Selection

- Provide a broad avatar gallery at the start of the game.
- Players can choose an avatar before entering a country world and change it later.
- Avatar selection is separate from country/world selection: the player may choose any supported Countryball identity available in the game, while the selected world determines the environment.
- Provide many visual presets with clearly different silhouettes and personalities.
- Include friendly, funny, calm, energetic, sporty, adventurous, fashionable, scholarly, and imaginative visual themes.
- Do not lock basic avatar variety behind progression, currency, grinding, or mandatory missions.
- Provide a random avatar button and a favorites/recently used section.
- Support player 1 and player 2 choosing different avatars in local multiplayer.
# 31.3 Minimum Avatar Content Targets

For the initial full release:

- At least 30 distinct ready-to-use avatar presets across the supported Countryball identities.
- At least 10 distinct presets associated with each of the three launch countries: Indonesia, Malaysia, and Saudi Arabia.
- At least 20 additional cosmetic combinations that can be created through modular accessories and outfit slots; these combinations are additional to the 30 presets.
- A visually varied NPC roster, with at least 20 distinguishable NPC appearance presets across the three countries.
- Avoid making the roster feel like three copies of the same character with only different flag textures.
These are content targets for the full initial release, not a claim that the assets already exist. Each preset must be implemented, tested, and included in the avatar catalog before it is counted.

# 31.4 Distinct Avatar Design Dimensions

Create variety through meaningful combinations of:

Face and expression

- Different eye shapes, eye spacing, eyelid styles, eyebrows where compatible, and facial expressions.
- Expressions such as happy, curious, excited, relaxed, sleepy, surprised, cheeky, shy, and determined.
- Optional idle expression changes and simple emotes.
- Keep the flag texture readable and recognizable.
Body presentation

- Maintain a spherical base silhouette.
- Allow carefully designed differences in proportions or surface treatment only when they remain recognizably spherical Countryballs.
- Use optional cheek marks, freckles, blush, face decals, and subtle surface details where appropriate.
- Do not distort, replace, or obscure the national flag identity.
Hair and head accessories

- Expand the existing hair and headwear catalog with many distinct shapes and combinations.
- Include playful, sporty, formal, casual, travel, seasonal, and culturally inspired options.
- Ensure accessories remain attached during movement and animations.
Clothing and personal style

- Expand the existing modular outfit system with casual, sporty, formal, school-inspired, travel, outdoor, festival, cozy, and novelty sets.
- Outfit pieces must wrap or attach to the spherical character without creating human limbs or a human-shaped body.
- Support coordinated outfit presets as well as mix-and-match customization.
Accessories and props

- Include backpacks, small bags, scarves, glasses, hats, headphones, cameras, sports equipment, musical accessories, badges, and other suitable cosmetic items.
- Accessories must not obstruct the eyes or make the flag identity unrecognizable.
- Some accessories may be held or displayed during specific emotes, but must not require a human hand model.
# 31.5 Country-Inspired Avatar Collections

Provide optional, respectful cosmetic collections inspired by the launch countries:

- Indonesia: batik-inspired patterns, blangkon-inspired headwear, local festival and sports accessories, and other suitable Indonesian-inspired details.
- Malaysia: songkok-inspired headwear, baju Melayu-inspired styling, local festival and sports accessories, and other suitable Malaysian-inspired details.
- Saudi Arabia: ghutra/shemagh-inspired headwear, agal-inspired accessories, jubah-inspired styling, and other suitable Saudi-inspired details.
These are optional cosmetic inspirations, not mandatory uniforms. Use culturally appropriate designs and avoid caricatures or disrespectful combinations. Religious and culturally significant items must be represented respectfully.

# 31.6 Avatar Gallery and Editor UX

The avatar screen must be visual and icon-first:

- Show a large character preview.
- Display a gallery/grid of avatar presets with clear visual thumbnails.
- Allow rotate and zoom in the preview.
- Provide category icons for face, expression, hair, headwear, eyewear, outfit, neck, back, side accessories, and special items.
- Provide equip, unequip, randomize, save preset, rename preset where supported, and reset actions.
- Show selected and unavailable states clearly.
- Keep labels short and provide tooltips or accessible focus descriptions.
- Support mouse, keyboard, Joy-Con, and Pro Controller navigation.
- Ensure controls and thumbnails remain readable on television and handheld screens.
- Provide a quick way to return to the preset gallery without losing unsaved changes.
# 31.7 NPC Avatar Diversity

NPCs must use the same modular avatar system where practical:

- Give NPCs varied eye styles, expressions, headwear, outfits, and accessories.
- Assign visual presets by country, activity, and context where appropriate.
- Avoid repeated identical NPC appearances in the same visible area.
- Use a controlled pool of shared assets and preset combinations to protect performance.
- NPCs may wear context-appropriate sports, school, market, travel, work, festival, or weather outfits.
- Keep all NPCs spherical Countryballs; no human-shaped NPCs.
# 31.8 Animation and Technical Requirements

- Cosmetics must remain attached during idle, rolling, bouncing, jumping, sleeping, dancing, greeting, and emote animations.
- Define compatibility rules for slots so items do not visibly clip or overlap incorrectly.
- Support hide/show rules, such as a helmet hiding selected hair accessories.
- Store equipped cosmetic IDs, selected variants, and saved player presets rather than duplicating mesh data in save files.
- Use shared meshes, materials, atlases, and LOD where appropriate.
- Limit cosmetic complexity on distant NPCs and use simplified variants when needed.
- Test all avatar presets and major cosmetic combinations in browser and on the authorized Nintendo Switch target.
- Ensure avatar selection and customization work with both mouse/keyboard and controller input.
# 31.9 Avatar System Definition of Done

The expanded avatar system is complete when:

- The initial full release includes at least 30 genuinely distinct playable presets.
- Each launch country has at least 10 associated presets.
- Players can further customize avatars using modular cosmetics.
- Players can save and reselect avatar presets.
- Two local players can use different avatars.
- NPCs show meaningful visual variety without excessive performance cost.
- All avatars remain spherical Countryballs with recognizable flag identity.
- Cultural collections are respectful and optional.
- Avatar assets and combinations have been tested in the supported platforms.
32. Additional Non-Negotiable Avatar Rules

64. Provide a large avatar selection; do not rely only on a small number of presets.

65. Include at least 30 distinct playable avatar presets in the initial full release, with at least 10 associated with each launch country.

66. Avatar differences must include meaningful face, expression, accessory, and outfit variety—not only flag recolors.

67. All player and NPC characters must remain spherical Countryballs; do not introduce human-shaped characters.

68. Players must be able to change avatars and save custom presets without grinding or mandatory missions.

69. Support different avatar choices for both players in local multiplayer.

70. Keep national flag identity recognizable and represent cultural inspirations respectfully.

33. Full-Scale World and Map System

# 33.1 Design Goals

Countryball World targets a large, cozy, explorable sandbox world for each launch country. Each country world must feel like a coherent place with multiple connected districts and environments, not a small isolated diorama. The world must support exploration, construction, living-world simulation, transport, and future expansion.

# 33.2 World Structure

- Each launch country has its own independently saved world.
- Each country world is composed of a connected main landmass or coherent connected playable region with multiple districts.
- Use a world streaming/chunk system so the player can travel across large environments without loading the entire world at once.
- Districts may include city center, residential neighborhoods, traditional village, commercial streets, parks, transport hubs, countryside, coast, mountains, desert, oasis, or other country-appropriate environments.
- Use natural transitions between districts through roads, paths, railways, bridges, coastlines, and terrain.
- Do not create arbitrary invisible walls inside normal playable areas. Use believable geography or clearly signposted world boundaries.
- The initial release must include enough authored space and building assets to make each country feel substantial. Do not describe a target map as complete until the actual playable map exists and has been tested.
# 33.3 World Scale and Performance

- Define world dimensions during production using travel-time and performance tests rather than committing to an arbitrary kilometer value before the prototype.
- Establish a measurable traversal target for each major district and the full world.
- Use terrain chunks, object streaming, LOD, occlusion, instancing, and distance-based simulation.
- Keep far scenery visually convincing with simplified meshes and impostors where appropriate.
- Keep interactive objects and high-detail simulation active only near the player.
- Maintain stable frame pacing and memory budgets on the minimum supported browser hardware and the authorized Switch target.
- Provide a scalable world quality setting for browser builds where practical.
# 33.4 World Creation and Expansion

- Players can create multiple save slots/world instances for each country.
- Each world can have a name, thumbnail, creation date, last-played date, and optional description.
- Provide optional starting layouts such as Village, Coastal Town, Greenfield, Desert Settlement, or Empty Build Area, using country-appropriate variants.
- Players may expand buildable areas through clearly defined world editor tools. Expansion is a creative choice, not a grind or economic requirement.
- Empty build areas must have clear terrain and placement boundaries.
- Provide a reset-world action with a strong confirmation step and clear explanation of what will be lost.
- Provide duplicate-world functionality where storage limits permit.
# 33.5 Environment and Biome Rules

- Indonesia: tropical urban and rural areas, rice fields, volcanic/mountain scenery, beaches, rivers, and appropriate settlements.
- Malaysia: tropical city and village districts, rainforest, rivers, coastal areas, and appropriate highland scenery.
- Saudi Arabia: desert, rocky terrain, oasis/date farms, traditional settlements, and modern urban districts.
- Weather, vegetation, lighting, and ambient sound must be selected according to the district and country.
- Snow or other unusual weather must only appear in geographically plausible optional areas.
# 33.6 Definition of Done

- Each launch country has a substantial, coherent, explorable world.
- District transitions work without disruptive loading where technically possible.
- World streaming does not cause unacceptable stutter or memory growth.
- Players can create, name, load, duplicate, and reset worlds safely.
- Each world supports building, living-world simulation, transport, and saving.
34. Building Editor, District Tools, and City Planning

# 34.1 Building Placement and Editing

- Support free placement for props and grid-snapped placement for structured buildings and infrastructure.
- Provide placement preview with valid/invalid feedback, rotation, move, duplicate, delete, confirm, and cancel.
- Support undo and redo for recent editing operations, with a defined history limit.
- Provide optional snapping to road edges, lot boundaries, sidewalks, and neighboring structures.
- Prevent invalid placement such as floating buildings, overlapping protected objects, blocked critical transport paths, or placing ordinary structures in deep water.
- Allow supported building variants to change roof, facade, sign, material, and color independently.
- Scaling must be limited to asset-defined safe ranges to prevent distorted architecture or broken collisions.
- Some hero buildings and culturally sensitive landmarks may have locked proportions and materials.
- The unique national landmark rule must be enforced by persistent world data, not only by checking visible scene objects.
# 34.2 Building Upgrades and Variants

- Building variants must be authored as meaningful structural or facade variations, not only recolors.
- Buildings may support small, medium, and large footprints, plus low-, mid-, and high-rise classes where appropriate.
- Modular building components may include roof, facade, window, door, awning, balcony, sign, and corner modules.
- Provide country-specific material and architectural palettes.
- Do not allow arbitrary edits that make culturally significant buildings inaccurate or disrespectful.
- All building gameplay remains exterior-only; no enterable interiors or interior furniture systems.
# 34.3 Roads and Infrastructure Editing

- Road tool supports straight segments, curves, intersections, roundabouts, bridges, and suitable elevated or underground infrastructure entrances.
- Roads should connect cleanly and generate or support sidewalks, lane markings, curbs, streetlights, and crossings.
- Support road width and road-type selection from authored presets rather than unrestricted scaling.
- Railway placement supports track segments, curves, switches where feasible, stations, crossings, and depot connections.
- Provide validation for disconnected track ends, impossible turns, and invalid station access.
- Allow players to place bus stops, taxi stands, parking areas, traffic lights, signs, and pedestrian crossings.
- Road and rail editing must preserve safe NPC and vehicle navigation.
# 34.4 District Copy and Paste

- Provide a District Selection tool that selects a rectangular or freeform area of player-built objects.
- Support copy, paste, rotate, duplicate, and delete for selected districts.
- Include a placement preview and collision/terrain validation before committing a pasted district.
- Preserve object relationships where possible, including roads, sidewalks, lights, trees, and building placement.
- Do not duplicate unique national landmarks. Landmark references must remain unique across the saved world.
- Provide an option to include or exclude NPCs and vehicles from a copied selection; default to excluding transient simulation entities.
- Support undo for district operations within practical memory limits.
# 34.5 Optional Zoning and District Labels

- Players can optionally assign labels and visual zones such as residential, commercial, mixed-use, civic, education, healthcare, recreation, industrial, agriculture, tourism, and transport.
- Zoning is an organization and creative-planning tool only.
- No tax, rent, demand, pollution penalty, upkeep, or failure condition is required.
- Players can rename districts and choose a map color/icon for each zone.
- Buildings remain placeable without zoning.
# 34.6 City Editing Quality of Life

- Search and filter the building catalog by category, country, size, style, and favorites.
- Provide recently used and favorite assets.
- Provide multi-select, group move, group rotate, and group delete.
- Provide an optional alignment and measurement guide.
- Support day/night preview while editing.
- Provide a clear distinction between player-built structures and authored world structures.
- Protect authored landmarks and critical world infrastructure from accidental deletion.
# 34.7 Definition of Done

- Players can build a coherent district using roads, lots, buildings, and props.
- District copy/paste preserves placement and connections where supported.
- Undo/redo and save/load are reliable.
- Placement validation prevents common broken layouts.
- Country-specific architectural rules and landmark uniqueness remain intact.
35. Vehicles, Driving, Traffic, and Public Transport

# 35.1 Vehicle Categories

- Road vehicles: cars, taxis, buses, minibuses, motorcycles, bicycles, service vehicles, delivery vehicles, and emergency vehicles.
- Rail vehicles: passenger trains, commuter trains, metro/LRT/MRT-style trains, and maintenance vehicles where appropriate.
- Water vehicles: boats, ferries, and service craft.
- Air vehicles: passenger aircraft and airport service vehicles.
- Each country receives a suitable subset with authentic visual styling.
- Vehicles are cosmetic and simulation assets; no combat or weaponized vehicle mechanics.
# 35.2 Player Driving

- Provide a clear enter/exit interaction for supported player-drivable vehicles.
- Support keyboard and controller steering, acceleration, braking, reverse, and camera controls.
- Include simple arcade-style handling suitable for children, with forgiving collision response.
- Provide optional driving assistance such as steering smoothing and reduced-speed mode.
- Vehicles must not cause player death, damage penalties, or punitive failure.
- On collision, use gentle bounce/stop feedback and restore safe control.
- Define vehicle spawn, despawn, parking, and recovery behavior.
- Do not require fuel, vehicle maintenance, or money to drive.
# 35.3 Traffic Simulation

- NPC vehicles follow authored road lanes and waypoint/spline routes.
- Support lane direction, junction turning, traffic lights, stop lines, pedestrian crossings, and basic right-of-way behavior.
- Vehicles slow down or stop for obstacles and pedestrians.
- Avoid deadlocks with timeout and route-recovery behavior.
- Buses and taxis stop at designated locations.
- Delivery and service vehicles use limited scheduled routes.
- Emergency vehicles may use visual lights/sirens only where appropriate; no emergency or threat gameplay is required.
- Use traffic density settings and distance-based activation.
# 35.4 Public Transport

- Buses follow routes and stop at bus stops.
- Trains follow connected rail routes, stop at platforms, and show arrival/departure information.
- Boats and ferries follow water routes and dock at ports.
- Aircraft follow airport taxi and takeoff/landing presentation routes; aircraft simulation may be simplified at distance.
- NPC passenger boarding and alighting are represented through exterior animations and platform movement. No vehicle interiors are required.
- Provide route maps or simple destination signs where useful.
- Public transport must remain optional and must not lock access to areas.
# 35.5 Vehicle Customization

- Allow supported paint colors, decals, accessories, and wheel variants.
- Preserve country-specific vehicle identity and markings where appropriate.
- Do not apply arbitrary changes to official or culturally sensitive markings.
- Save vehicle customization by stable asset and variant IDs.
- Limit customization options on distant traffic vehicles for performance.
# 35.6 Definition of Done

- Player-drivable vehicles have stable controls on supported input devices.
- Traffic follows valid routes and handles intersections and pedestrians.
- Public transport stops and passenger visualizations work.
- Vehicles recover safely from route errors and collisions.
- Simulation scales with distance and platform performance.
36. Countryball Activities and Social Interaction Detail

# 36.1 Activity Framework

- Activities are optional, short, repeatable, and easy to understand.
- Use interaction prompts and icon-first activity selection.
- No activity requires a timer, score, currency, or competitive ranking unless the player explicitly chooses a friendly game mode.
- Activities can be started and stopped freely.
# 36.2 Activity Catalog

- Park: sit, stroll, picnic, play ball, take photos, watch birds, use playground equipment.
- Sports: football, badminton, basketball, simple cycling, and other country-appropriate casual sports.
- Market: browse stalls, interact with vendors, view items, and join market ambience.
- Transport: watch trains, buses, boats, and planes; wave to passengers; visit stations and terminals.
- Nature: feed or observe suitable animals where appropriate, fish in designated areas, walk trails, and visit viewpoints.
- Social: greet, wave, laugh, group photo, dance, celebrate, and join a small gathering.
- Tourism: visit landmarks, use photo spots, view information boards, and collect optional album entries.
- Home-neighborhood exterior: greet neighbors, decorate yards, and gather outdoors. No indoor gameplay.
# 36.3 NPC Social Behavior

- NPCs can greet, wave, gather, chat, play, watch transport, take photos, and visit public destinations.
- Social groups should form and disperse naturally.
- NPCs should avoid blocking narrow paths and entrances.
- NPCs may react to nearby player emotes and simple interactions.
- NPCs must not require scripted dialogue trees for every encounter; use lightweight animation and optional short text bubbles.
- All NPC social activity remains non-hostile and non-punitive.
# 36.4 Activity Accessibility

- Every activity must have a simple start/stop interaction.
- Provide clear visual prompts and controller focus.
- Avoid precision-heavy or fast-reaction requirements.
- Support reduced camera motion and simplified interaction options.
- Activities must remain optional and suitable for relaxed family play.
37. Multiplayer Architecture and Local Co-op

# 37.1 Release Scope

- Local two-player co-op is a planned feature for the full game, but it is not required for the first technical prototype.
- Online multiplayer is not a launch requirement and must not be implied as committed unless separately approved.
- The architecture should avoid hard-coding single-player assumptions that would make later local co-op prohibitively difficult.
# 37.2 Local Co-op Requirements

- Two players share the same world and can choose different avatars.
- Support shared-screen camera as the default.
- Evaluate split-screen only if shared camera cannot provide a usable experience; do not require split-screen by default.
- Both players can explore, build, use activities, and interact with vehicles.
- Building actions must show ownership/selection clearly to avoid accidental edits by the other player.
- Provide a simple pause and player-specific control settings.
- Handle one player opening a menu without unnecessarily freezing the other player, except where a shared modal or safety confirmation requires pause.
# 37.3 Input and Device Handling

- Player 1 and Player 2 must have clearly assigned controllers.
- Support Joy-Con configurations and Pro Controller on the authorized Switch target as supported by the official platform SDK.
- Support keyboard/mouse for the browser build and define a practical second-player input plan for PC local co-op.
- Display controller prompts according to the active device.
- Reconnection and controller disconnect behavior must be safe and understandable.
# 37.4 Save and Co-op Rules

- The world save belongs to the host/local profile.
- Save each player's selected avatar and supported preferences separately.
- Define conflict handling for simultaneous object editing.
- Prevent duplicate unique landmarks and corrupted save state.
- Autosave must occur at safe checkpoints and avoid interrupting active building operations.
38. World Save, Backup, and Management

# 38.1 World Slots

- Support multiple worlds per country, subject to platform storage limits.
- Each world stores a stable ID, display name, country ID, creation time, last-played time, thumbnail, world settings, and content version.
- Provide rename, load, duplicate, export, import, and delete actions where supported.
- Show estimated save size where platform APIs permit.
# 38.2 Save Architecture

- Use versioned, structured save data with stable IDs for placed objects, buildings, vehicles, avatar presets, world settings, and landmark state.
- Separate static authored world data from player modifications.
- Save object transforms and supported customization values rather than serializing duplicate mesh assets.
- Use atomic or staged writes where supported to reduce corruption risk.
- Include a save schema version and migration path.
- Validate imported data before loading it.
- Reject invalid or incompatible data with a clear explanation rather than crashing.
# 38.3 Autosave and Manual Save

- Autosave after meaningful build operations and at safe intervals.
- Provide manual save where supported.
- Show a discreet save indicator.
- Avoid saving every frame or on every tiny simulation change.
- Do not interrupt gameplay with repeated modal dialogs.
- On shutdown or suspend, attempt a safe final save using supported platform lifecycle hooks.
# 38.4 Backup and Transfer

- Browser: use persistent browser storage where available and provide export/import backup files.
- Switch: use only official supported save-data mechanisms and platform-approved transfer behavior.
- Do not claim browser saves automatically sync to Switch.
- Do not promise cross-platform save compatibility unless implemented and tested.
- Provide clear warnings before overwriting or deleting a world.
- Maintain a recoverable previous save where platform storage permits.
# 38.5 Definition of Done

- World saves survive normal app restarts.
- Save migration is tested across supported version upgrades.
- Corrupt or invalid imports fail safely.
- Backup export/import works on browser.
- Switch save integration follows official SDK requirements.
39. Camera, Controls, Accessibility, and Photo Mode

# 39.1 Camera Modes

- Third-person follow camera for exploration.
- Free orbit camera with 360-degree horizontal rotation where geometry allows.
- Adjustable zoom with safe minimum and maximum distances.
- Build camera with elevated or top-down perspective.
- Photo camera with free positioning and framing.
- Smooth transitions between modes without disorienting snaps.
# 39.2 Camera Safety and Comfort

- Avoid excessive camera shake, forced motion, and rapid zoom.
- Provide camera sensitivity settings.
- Provide optional camera inversion settings where applicable.
- Avoid clipping through important buildings and terrain.
- Provide reduced camera motion and a stable follow option.
- Keep player and active interaction targets visible.
# 39.3 Input Mapping

- Browser: keyboard and mouse.
- Switch: Joy-Con and Pro Controller using official platform input APIs.
- Provide remappable or configurable controls where platform rules allow.
- Use contextual prompts for interact, jump/bounce, emote, build, confirm, cancel, and camera.
- Ensure every essential action is reachable without hover.
- Support controller focus navigation in all menus.
# 39.4 Photo Mode and Album

- Pause or reduce nearby simulation while framing a photo where practical.
- Allow camera orbit, zoom, tilt, and framing.
- Provide optional pose/emote selection for the player and nearby NPCs.
- Hide HUD and show/hide selected photo overlays.
- Save photo captures using platform-supported screenshot or image APIs.
- Provide an in-game album index with thumbnail, country, world, and capture date where available.
- Do not promise file export on platforms where the official API does not permit it.
# 39.5 Accessibility

- Adjustable text size and UI scale where practical.
- High-contrast UI option.
- Subtitles/captions for important audio cues such as station announcements.
- Separate volume controls for music, ambience, effects, and voices.
- Reduced camera motion.
- Simple interaction mode.
- Clear icon plus short label for important controls.
- Avoid relying on color alone to communicate selected, invalid, or disabled states.
40. Visual Direction, Lighting, Weather, and Audio

# 40.1 Art Direction

- Cozy, colorful, warm low-poly 3D with friendly rounded forms.
- Use readable silhouettes and a consistent material language.
- Avoid harsh realism, dark horror styling, gritty violence, or visually aggressive effects.
- Each country must have a distinct visual identity while sharing a consistent overall art direction.
- Use authentic architectural and environmental references without turning cultural elements into caricatures.
# 40.2 Lighting and Time of Day

- Support morning, midday, afternoon, sunset, evening, and night.
- Use gradual lighting transitions.
- Building and street lights activate according to time and district settings.
- Provide an optional fixed-time setting for players who prefer a consistent building environment.
- Keep night scenes readable and cozy rather than excessively dark.
# 40.3 Weather

- Support clear, cloudy, rain, and fog where appropriate.
- Add country- and biome-appropriate weather variants.
- Snow is optional and only for plausible locations.
- Weather must not damage buildings, vehicles, or player progress.
- Rain may trigger cosmetic NPC reactions such as umbrellas or seeking covered outdoor areas.
- Provide weather intensity controls or a weather-off option.
# 40.4 Environmental Animation

- Animate trees, flags, water, fountains, clouds, birds, and selected signs or lights.
- Use lightweight loops and distance-based animation updates.
- Avoid excessive particle effects on low-end hardware.
- Keep water and weather effects scalable by quality setting.
# 40.5 Audio Design

- Use original or properly licensed music and sound effects.
- Provide country- and district-appropriate ambient sound layers.
- Examples: birds and insects in tropical areas, market ambience, traffic, station sounds, wind in desert areas, waves at beaches, and park ambience.
- Use spatial audio where practical.
- Include separate sliders for music, ambient sound, effects, and announcements.
- Include mute and subtitle/caption options for important announcements.
- Avoid sudden loud sounds and excessive repetition.
41. Collection, Discovery, and Optional Progression

# 41.1 Collection Systems

- Provide optional collections for avatars, cosmetics, vehicles, buildings, decorations, landmarks, and photo memories.
- Collections may be discovered through exploration, visiting locations, or using activities.
- No essential building or avatar functionality may require grinding.
- Avoid loot boxes, gambling mechanics, and pay-to-win systems.
# 41.2 Country Discovery Guide

- Provide an optional visual guide for each country.
- Entries may include landmark facts, architecture, transport, nature, animals, and cultural activities.
- Use short, age-appropriate descriptions.
- Include respectful and accurate descriptions.
- Discovery entries can be marked as seen without requiring a completion checklist.
# 41.3 Photo Memories

- Players may add photos to an album.
- Associate memories with country, district, landmark, and date when supported.
- Provide optional captions and favorites.
- Do not require photo collection to unlock essential content.
42. Menus, Settings, and Player Experience

# 42.1 Main Menu

- Continue World.
- Select Country.
- World Manager.
- Avatar Creator.
- Collections and Photo Album.
- Settings.
- Credits and legal notices.
- Provide a clear first-time player path without mandatory tutorials that block free play.
# 42.2 First-Time Experience

- Introduce movement, camera, interaction, and building through optional contextual hints.
- Let players dismiss or replay hints.
- Provide a short guided introduction that can be skipped.
- Do not force a linear mission sequence.
# 42.3 Settings

- Graphics quality where supported.
- Resolution/display mode where supported by platform.
- Camera sensitivity and comfort.
- Audio categories and mute.
- UI scale and text size.
- Language selection, beginning with languages confirmed for the release.
- Control configuration and controller prompts.
- Accessibility settings.
- World simulation density and visual effects quality where appropriate.
# 42.4 Localization

- Design UI to support text expansion and multiple scripts.
- Do not bake essential UI text into images.
- Use translation keys rather than hard-coded strings.
- Confirm launch languages before production localization begins.
- Use appropriate fonts and fallback fonts for supported scripts.
43. Performance, Quality Assurance, and Platform Delivery

# 43.1 Performance Budgets

- Establish explicit CPU, GPU, memory, draw-call, and loading-time budgets for the minimum supported browser device and the authorized Switch target.
- Profile on representative hardware early and continuously.
- Use LOD, instancing, batching, texture atlases, shared materials, object pooling, and distance-based simulation.
- Provide configurable NPC, traffic, shadow, and effects density.
- Avoid unbounded object counts and uncontrolled save growth.
- Browser performance is not proof of Switch performance.
# 43.2 Browser Delivery

- Godot 3.5.x HTML5/WebAssembly export using a renderer configuration validated for browser compatibility and the selected authorized Switch port.
- Prefer single-threaded web export for broad browser compatibility.
- Test supported desktop browsers and graphics drivers.
- Provide clear loading, save, and error states.
- Use persistent browser storage where supported and export/import backups.
- Define minimum browser and hardware requirements before public release.
# 43.3 Nintendo Switch Delivery

- Nintendo Switch is a mandatory final target.
- A browser HTML5/WebAssembly build cannot simply be converted into an authorized Switch NSP.
- Native Switch delivery requires authorized Nintendo developer access, official SDK and documentation, supported native integration or an authorized porting partner, approved development hardware/environment, and official packaging, signing, submission, and approval.
- Produce the final NSP only through the authorized Nintendo development and release process.
- Validate handheld and docked modes, Joy-Con and Pro Controller behavior, suspend/resume, save data, memory, performance, and platform compliance.
- Do not use unofficial packaging, signing, or bypass methods.
# 43.4 QA Matrix

Test at minimum:

- New world creation, save, load, rename, duplicate, export/import, and delete.
- Landmark uniqueness after save/load and district copy/paste.
- Avatar presets, cosmetic compatibility, and two-player avatar selection.
- Building placement, collision, terrain validation, undo/redo, and district editing.
- Vehicle driving, traffic routing, public transport stops, and recovery.
- NPC activity, social interactions, and distance simulation.
- Weather, time, lighting, audio, and settings.
- Controller navigation and browser keyboard/mouse controls.
- Performance in dense city, rural, coastal, and desert areas.
- Long play sessions and repeated world loading to detect memory leaks or save growth.
# 43.5 Release Gates

- No known critical save corruption issue.
- No critical blocker in world loading or core building.
- No critical blocker in avatar selection or customization.
- No critical blocker in essential input navigation.
- Performance budgets met on declared target hardware.
- Platform-specific legal and technical requirements satisfied.
- All launch country content reviewed for cultural and architectural appropriateness.
44. Development Phases and Acceptance Milestones

# Phase A — Technical Foundation

- Godot project structure and platform abstraction.
- Player movement and third-person camera.
- Basic world streaming prototype.
- Save schema and world slot prototype.
- Input abstraction for keyboard/mouse and controller.
- Performance test scene.
# Phase B — Core Sandbox

- Country selection and separate world data.
- Avatar gallery and modular customization foundation.
- Building placement, grid/free modes, and basic catalog.
- Roads, terrain, and district editing foundations.
- Save/load and undo/redo foundations.
# Phase C — Full Country Content

- Three country worlds and their districts.
- Country-specific architecture and building catalogs.
- Three unique national landmarks.
- Country-specific nature, transport, animals, and activities.
- Avatar presets and cosmetic collections.
# Phase D — Living World and Transport

- NPC schedules and social interactions.
- Animal behavior.
- Traffic simulation and public transport.
- Day/night, weather, ambient audio, and world events.
- Distance-based simulation and performance optimization.
# Phase E — Complete Player Experience

- Photo mode and album.
- Collections and country discovery guide.
- Settings, accessibility, localization support.
- Local two-player co-op.
- Expanded content QA and balancing.
# Phase F — Platform Readiness

- Browser compatibility and release QA.
- Authorized Nintendo Switch porting and integration.
- Switch performance and controller QA.
- Official packaging, signing, submission, and approval process.
A phase may overlap with another when dependencies allow, but core architecture decisions—save format, world identity, asset IDs, input abstraction, and landmark uniqueness—must be made early.

45. Updated Global Definition of Done

Countryball World is ready for its intended full release only when:

1. Indonesia, Malaysia, and Saudi Arabia each have a substantial, coherent, explorable world.
1. Each country has multiple connected districts and appropriate environments.
1. Each country has exactly one unique national landmark in its world save.
1. The full initial building catalog meets the previously defined country-specific content targets.
1. Players can create, edit, copy, paste, and organize districts.
1. The avatar system has at least 30 distinct playable presets and supports modular customization.
1. Countryball characters remain spherical and preserve recognizable flag identity.
1. Vehicles, traffic, public transport, NPCs, animals, activities, and world events make the world feel alive.
1. World saves, backups, imports, and migrations are reliable.
10. Camera, controls, accessibility, audio, and settings are usable on declared platforms.

11. Local two-player co-op is implemented and tested for the full release.

12. Browser delivery is stable on declared supported desktop browsers.

13. The authorized Nintendo Switch version is completed through official channels, with an approved final NSP package.

14. No interior gameplay, combat, survival pressure, mandatory grinding, or punitive failure systems have been introduced.

15. Performance, content, cultural appropriateness, and save integrity pass the release QA gates.

46. Additional Non-Negotiable Requirements

71. Each launch country must have a large, coherent world with multiple connected districts and country-appropriate environments.

72. World dimensions must be validated through traversal, streaming, memory, and performance tests.

73. Players must be able to create and manage multiple world saves, subject to platform storage limits.

74. Building tools must support reliable placement, editing, undo/redo, and district copy/paste.

75. District copy/paste must never duplicate a unique national landmark.

76. Player-drivable vehicles and autonomous traffic must be separate but integrated systems.

77. Public transport must use routes and stops, with exterior-only passenger boarding and alighting presentation.

78. Optional activities must be accessible, relaxed, and non-punitive.

79. Local two-player co-op must support different avatars in one shared world for the full release.

80. Save data must use stable IDs, versioning, validation, and safe migration.

81. Camera and input systems must support both exploration and city-building workflows.

82. Photo mode and album features must follow each platform's supported capture and storage APIs.

83. Visual and audio content must be cozy, country-appropriate, original or properly licensed, and scalable for performance.

84. The game must include accessible settings and localization-ready UI architecture.

85. Browser and Nintendo Switch must be treated as distinct delivery targets with separate QA and performance budgets.

86. The final Nintendo Switch NSP must be produced only through authorized Nintendo development and release processes.

87. All full-release content targets must be verified against implemented assets and tested behavior; planned content must not be represented as completed content.


Expansion Update — PRD v2.1

Update date: 30 December 2026

Scope decision: Palestine is a planned expansion country in Asia. The initial release remains Indonesia, Malaysia, and Saudi Arabia.

# 4.7 Palestine — Expansion Country

- Palestine (PS) is an expansion country, not part of the initial release. The initial release remains exactly Indonesia, Malaysia, and Saudi Arabia.
- Palestine must be represented as a complete, distinct country world when the expansion is developed and released. It must not be implemented as a small reskin, a decorative map pin, or a partial placeholder.
- World environment references may include the hills and olive groves of the West Bank, the historic urban fabric of Jerusalem, Bethlehem and Nablus, and the Mediterranean coastal character of Gaza. The final playable geography and district boundaries must be defined by the content team using reliable geographic and cultural references.
- Architecture and streetscape references may include traditional stone houses, historic old-city streets and markets, courtyard homes, local stonework, olive presses, terraces, and contemporary Palestinian urban architecture.
- Country-specific living-world content should include appropriate markets, cafés, parks, family gathering spaces, local crafts, agriculture and olive-growing activities, and locally suitable transport and animals.
- Use Palestinian flag identity for the Palestine Countryball and its country selection card. Cultural clothing, patterns, food, music, and objects must be optional, accurately researched, and respectfully represented.
# 4.8 Palestine — Signature Landmark (Expansion)

- Provisional signature landmark: the Dome of the Rock in Jerusalem, represented as a single landmark asset. Confirm the final landmark selection and reference package through cultural and architectural review before production.
- The landmark must be represented accurately and respectfully, with appropriate context. It must not be treated as a toy, ordinary customizable building, or object for comic interactions.
- Apply the existing one-unique-landmark-per-country rule: one persistent instance, no duplication through build, copy/paste, chunk streaming, or save/load.
# 5.1 Global Map — Palestine Availability

- List Palestine under Asia in the global map's planned expansion countries.
- Show its flag, country name, continent, preview artwork, and Planned/Coming in Expansion availability state. Do not allow entry until the expansion content is released and enabled.
- After release, activate the country card and travel transition using the same country-selection and travel systems as other countries.
# 15. Development Roadmap — Expansion

- Add a post-launch expansion milestone: Palestine World — research and cultural review, environment and district design, architecture and asset production, Countryball/NPC/animal/transport content, signature landmark, living-world activities, save integration, performance QA, and release validation.
- Expansion work must not change the initial release commitment of exactly three countries.
# 16. Non-Negotiable Scope Clarification

- Palestine is a planned Asia expansion country, not an initial-release country.
- Do not count Palestine in initial-release asset, avatar, landmark, or QA minimums.
- When implemented, Palestine must meet the same full-country content, quality, accessibility, performance, save-data, and respectful-representation standards as other countries.

Content Architecture Update — PRD v2.3

Update date: 30 December 2026

Design decision: each playable country receives one unique signature landmark; suitable non-landmark assets and technical systems may be reused through a shared catalog.

# National Landmark Coverage

- Every playable country must have exactly one designated signature national landmark in its country world. The landmark is a country identity feature, not a general building-catalog asset.
- The landmark must be visually distinctive and strongly associated with that country. A natural landmark is allowed where it is the clearest and most appropriate national signature.
- A landmark may be composed of multiple connected structures where historically and visually appropriate, but the complete complex counts as one landmark record.
- Landmarks are country-specific and must never be copied, reskinned, or reused as another country's signature landmark.
- The landmark's uniqueness is persistent: prevent duplicate placement through build menus, copy/paste, district cloning, chunk streaming, save/load, and migration.
- The landmark may use shared technical components (materials, shaders, lighting systems, collision utilities, LOD tooling), but its defining geometry, silhouette, textures, contextual dressing, and identity must be bespoke.
- Final landmark choices for planned expansion countries are proposals, not confirmed content. Confirm through reference research and cultural/architectural review before production.
- Respect sacred, memorial, and culturally sensitive sites. Do not apply playful interactions, arbitrary recoloring, or ordinary free customization where inappropriate.
- Initial release: Indonesia — Monas, Jakarta.; Malaysia — Petronas Twin Towers complex, Kuala Lumpur.; Saudi Arabia — Kaaba at Masjid al-Haram, Mecca.
- Planned expansion examples: Palestine — Dome of the Rock, Jerusalem (provisional; requires cultural and architectural review).; Japan — Mount Fuji.; South Korea — N Seoul Tower.; Singapore — Merlion.; Thailand — Wat Arun.; China — Great Wall of China (one defined landmark complex/segment).; Turkey — Hagia Sophia.; United Arab Emirates — Burj Khalifa.; Egypt — Pyramids of Giza (one landmark complex).; Morocco — Hassan II Mosque.; South Africa — Table Mountain.; United Kingdom — Elizabeth Tower (Big Ben).; France — Eiffel Tower.; Italy — Colosseum.; Switzerland — Matterhorn (natural landmark).; United States — Statue of Liberty.; Canada — CN Tower.; Mexico — Chichén Itzá.; Brazil — Christ the Redeemer.; Argentina — Obelisk of Buenos Aires.; Australia — Sydney Opera House.; New Zealand — Sky Tower, Auckland.
# Shared and Reusable Asset Policy

- Build a shared reusable asset library for common, non-identity-defining content: road segments, sidewalks, curbs, traffic lights, generic street furniture, benches, lamps, bins, utility poles, generic signs, modular windows/doors where architecturally suitable, vegetation families, rocks, terrain materials, water systems, vehicle base systems, audio tools, shaders, and UI components.
- Reusable assets may be shared directly when they are genuinely common and geographically plausible. Otherwise create country-specific variants using distinct geometry, proportions, materials, signs, textures, and details.
- Use modular architecture kits for reusable technical parts, not to erase local identity. Country-specific façades, rooflines, entrances, ornament, colors, street layouts, and proportions must remain authentic.
- Vehicles can share rigging, control code, wheel systems, animation, and LOD methods; visible vehicle models, liveries, signage, and route behavior should reflect the country when relevant.
- Vegetation and animals may be shared only when the species naturally occur in the relevant country or region. Do not distribute every country's species indiscriminately.
- NPC behavior, schedule systems, traffic logic, building interaction points, save systems, and world managers should be reusable systems. Country-specific data, dialogue, outfits, activities, and audio remain configurable.
- Shared assets should be referenced by stable asset IDs from a central catalog. Country data lists compatible assets; avoid unnecessary duplicate copies in country folders.
- Use variants instead of duplicated meshes where a controlled material or accessory change is enough. Do not count simple recolors as distinct country-specific hero buildings or signature landmarks.


---

# PRD Update v2.4 — Food & Beverage, Easy Controls, Inventory & Item Block System

**Update date:** 31 December 2026  
**Document status:** Cumulative PRD update. All previously approved requirements remain in force unless explicitly extended below.

## 17. Food & Beverage System

### 17.1 Objective and design principles

Add a complete but simple, child-friendly Food & Beverage System that enriches country identity, exploration, NPC daily life, city building, and social play. The system is optional and relaxing.

- All food, beverages, ingredients, and recipes are free to obtain.
- No virtual currency, purchases, transactions, economic progression, or grinding.
- No hunger, thirst, stamina, or biological-need meters; players are never forced to eat or drink.
- No penalties for not eating, cooking, or visiting food venues.
- Keep interactions easy to understand and suitable for children aged six and above.
- Countryball characters remain spherical flag characters. Do not introduce human-shaped characters or human limbs.
- Food venues and buildings remain exterior-only; no enterable building interiors.

### 17.2 Country-specific food and beverage catalog

Every launch and planned expansion country must have its own researched and culturally appropriate catalog. The following is the baseline selection, not a maximum limit. Add further items where research and production capacity support them. Do not add Kenya or Peru.

**Launch countries**

- **Indonesia:** nasi goreng, sate ayam, rendang, soto, bakso, gudeg, mie goreng; es teh, es jeruk, coffee, fruit juices, mineral water.
- **Malaysia:** nasi lemak, roti canai, laksa, satay, char kway teow; teh tarik, kopi tarik, fruit juices.
- **Saudi Arabia:** kabsa, mandi, jareesh, shawarma, dates; Arabic coffee, mint tea, fruit juices.

**Asia expansion**

- **Palestine:** musakhan, maqluba, knafeh, falafel, hummus, qidreh, manakish, taboon bread, fatteh, warak dawali; Arabic coffee, mint tea, lemon mint, tamarind juice, pomegranate juice.
- **Japan:** sushi, ramen, tempura, onigiri, takoyaki, okonomiyaki, udon, soba, yakitori, mochi, taiyaki; matcha, green tea, mugicha, ramune, yuzu drink.
- **South Korea:** bibimbap, bulgogi, japchae, tteokbokki, kimbap, kimchi, mandu, Korean fried chicken, hotteok, rice cakes; sikhye, sujeonggwa, yuzu tea, barley tea, fruit drinks.
- **Singapore:** Hainanese chicken rice, laksa, chilli crab, kaya toast, char kway teow, Hokkien mee, satay, roti prata, ice kachang; kopi, teh tarik, bandung, sugarcane juice, Milo dinosaur.
- **Thailand:** pad Thai, tom yum, green curry, massaman curry, som tam, mango sticky rice, Thai fried rice, satay, boat noodles; Thai iced tea, Thai iced coffee, coconut water, butterfly pea drink, mango juice.
- **China:** dumplings, baozi, Peking duck, chow mein, fried rice, mapo tofu, spring rolls, hot pot, xiaolongbao, mooncake, tangyuan; Chinese tea, jasmine tea, oolong tea, soy milk, plum juice.
- **Turkey:** döner kebab, pide, lahmacun, köfte, manti, börek, simit, baklava, Turkish delight, menemen; Turkish tea, Turkish coffee, ayran, şalgam, pomegranate juice.
- **United Arab Emirates:** machboos, harees, luqaimat, balaleet, chebab, madrooba, regag bread, shawarma, dates; Arabic coffee, karak tea, jallab, laban, date drinks.

**Africa expansion**

- **Egypt:** koshari, ful medames, taameya, molokhia, hawawshi, mahshi, fattah, basbousa, om Ali, Egyptian bread; karkade, sahlab, sugarcane juice, tamarind juice, mint tea.
- **Morocco:** tagine, couscous, pastilla, harira, rfissa, msemen, baghrir, briouat, chebakia, Moroccan bread; Moroccan mint tea, orange juice, almond milk, avocado smoothie.
- **South Africa:** bobotie, bunny chow, boerewors, vetkoek, biltong, chakalaka, pap, koeksisters, melktert, Cape Malay curry; rooibos tea, mageu, non-alcoholic ginger beer, fruit juice.

**Europe expansion**

- **United Kingdom:** fish and chips, shepherd's pie, cottage pie, English breakfast, Yorkshire pudding, roast dinner, bangers and mash, scones, Victoria sponge, Cornish pasty; English breakfast tea, Earl Grey, hot chocolate, lemonade, apple juice.
- **France:** croissant, baguette, ratatouille, crêpes, quiche, French onion soup, croque monsieur, macarons, éclair, tarte tatin; hot chocolate, café au lait, Orangina, lemonade, apple juice.
- **Italy:** pizza, pasta, lasagna, risotto, gnocchi, ravioli, focaccia, bruschetta, tiramisu, gelato; espresso, cappuccino, hot chocolate, Italian lemonade, fruit juice.
- **Switzerland:** cheese fondue, raclette, rösti, Zürcher Geschnetzeltes, Älplermagronen, Swiss chocolate, Birchermüesli, Swiss bread, Nusstorte; Swiss hot chocolate, Rivella, apple juice, herbal tea, milk.

**North America expansion**

- **United States:** hamburger, hot dog, pancakes, mac and cheese, BBQ ribs, fried chicken, apple pie, donuts, corn dog, New York cheesecake; milkshake, root beer, lemonade, iced tea, hot chocolate.
- **Canada:** poutine, butter tarts, Nanaimo bars, tourtière, Montreal bagels, peameal bacon sandwich, BeaverTails pastry, bannock, maple cookies; maple water, non-alcoholic apple drink, hot chocolate, iced tea, berry juice.
- **Mexico:** tacos, burritos, quesadillas, enchiladas, tamales, chilaquiles, elote, guacamole, churros, tres leches cake; horchata, agua fresca, jamaica, tamarind water, Mexican hot chocolate.

**South America expansion**

- **Brazil:** feijoada, pão de queijo, coxinha, acarajé, moqueca, brigadeiro, pastel, farofa, churrasco, açaí bowl; guaraná, caldo de cana, açaí smoothie, coconut water, fruit juice.
- **Argentina:** empanadas, asado, milanesa, choripán, locro, provoleta, alfajores, dulce de leche desserts, medialunas; mate, submarino, orange juice, lemonade, hot chocolate.

**Oceania expansion**

- **Australia:** meat pie, sausage roll, lamington, Anzac biscuits, pavlova, chicken parmigiana, Vegemite toast, fairy bread, barramundi dishes; flat white, iced coffee, lemon squash, Milo, fruit juice.
- **New Zealand:** hāngī, meat pie, fish and chips, hokey pokey ice cream, pavlova, rewena bread, Māori boil-up, whitebait fritters, Anzac biscuits; flat white, L&P-style lemonade, feijoa juice, hot chocolate, fruit smoothies.

**Antarctica special region**

Antarctica is not a sovereign country and must not be represented as one in the country catalog. If an expedition region is implemented, it may feature practical expedition food such as soup, sandwiches, pasta, biscuits, hot chocolate, tea, and coffee. These are expedition supplies, not national cuisine.

### 17.3 Food, beverage, and recipe interactions

Players can browse, select, pick up, carry, serve, eat, and drink items. Countryballs may sit at outdoor tables, hold food or drink props, perform simple eating/drinking animations, and show appropriate cheerful expressions. Players can stop an interaction at any time.

Simple cooking flow:
1. Select a recipe.
2. View required ingredients.
3. Obtain ingredients freely from the catalog or food market.
4. Combine ingredients through a simple interaction.
5. Play a short cooking animation.
6. Receive the prepared food item.
7. Serve or consume it.

Cooking is optional. Avoid stressful timers, punitive failure, complex resource chains, or grinding. Recipes should reflect researched local cuisine; do not imply that every dish is prepared identically across regions.

### 17.4 Food venues and buildings

Add exterior-only food-related building and prop options to the Building Catalog: food stalls, warungs, restaurants, cafés, coffee shops, food courts, food trucks, bakeries, ice-cream shops, juice bars, traditional food markets, outdoor dining areas, counters, tables, chairs, serving trays, and menu/signage props.

No enterable interiors are introduced. Interactions take place at exterior counters, outdoor seating, kiosks, and designated interaction points.

### 17.5 NPC food behavior and social play

NPC Countryballs may visit food venues and markets, choose food, carry food or beverages, sit at outdoor tables, eat, drink, chat, and gather socially. Behavior must be country-configurable and consistent with daily schedules. Use distance-based simulation and pooling to control performance.

Support optional shared meals, coffee gatherings, picnics, and serving food to another player in local two-player co-op. Do not add online multiplayer commitments through this feature.

### 17.6 Food catalog content and quality requirements

Each food or beverage item should have a distinct recognizable presentation, not merely a recolored generic mesh. Where applicable, provide whole and served versions, suitable plates/cups/bottles, thumbnail and inventory icon, culturally appropriate serving props, and simple interaction animation. Use accurate references and cultural review for sensitive or unfamiliar foods. Food and beverage items must be usable through the inventory and hotbar.

## 18. Easy Controls, Hotbar, Inventory & Item Block System

### 18.1 Objective

Provide an intuitive sandbox control and item-use experience inspired by the accessibility of familiar block-building games, while retaining Countryball World's own visual identity, building systems, and gameplay rules. The system must be learnable by children aged six and above.

### 18.2 Supported input devices

Support keyboard and mouse, gamepads, Nintendo Switch Joy-Con and Pro Controller, and touchscreen on supported devices. Provide platform-appropriate layouts rather than simply mapping the keyboard interface onto every device.

### 18.3 Player control requirements

Players can move, run, jump, control the camera, interact with objects, pick up and use items, open inventory, select hotbar items, build and remove objects, drive vehicles, and use public transport. Camera sensitivity and input mappings must be configurable. Keep default controls simple and avoid complex button combinations.

### 18.4 Hotbar

Provide a persistent nine-slot hotbar as the default layout. Each slot shows a clear icon; the active slot is visibly highlighted. Players can switch slots quickly, move items between inventory and hotbar, see the selected item name, and see stack quantity where applicable. Support keyboard, mouse, controller, and touchscreen selection. The UI must scale for handheld and desktop layouts.

### 18.5 Inventory

Provide a clear grid-based inventory with the following categories:

- Building Blocks.
- Buildings.
- Roads & Infrastructure.
- Furniture & Decorations.
- Nature.
- Vehicles.
- Food & Beverages.
- Tools.
- Special Items.

Required features: clear icons and thumbnails, search, category filters, favorites, drag-and-drop on pointer devices, controller navigation, moving items to the hotbar, and concise item descriptions. Do not impose a restrictive inventory cap that forces players to discard important catalog items. Inventory access should be quick and child-friendly.

### 18.6 Item and block placement

Players select an item in inventory, assign it to a hotbar slot, select it, aim at a valid location, inspect a placement preview, and place the object. Provide two placement modes:

- **Grid placement:** construction blocks, buildings, roads, infrastructure, and large structures.
- **Free placement:** decorations, outdoor furniture, plants, rocks, and small props.

Provide snapping, rotation, move, multi-select, group transform, copy, paste, undo, redo, and placement validation. Respect the existing canonical scale of one Godot world unit per meter and all asset footprint and collision metadata.

### 18.7 Item catalog categories

Construction blocks include grass, dirt, stone, sand, wood, concrete, bricks, glass, tiles, and roof blocks. Road items include straight roads, corners, intersections, sidewalks, curbs, crosswalks, parking areas, and road markings. Building items include residential, commercial, public, education, recreation, tourism, and service buildings. Decoration items include benches, lamps, trees, flowers, fences, signs, and street decorations. Nature items include terrain, water, rocks, vegetation, and agricultural elements. Special items include country-specific cultural objects, transport objects, and protected national landmarks.

This block/item system supplements, rather than replaces, the existing modular building catalog and hybrid placement system. Not every building must be decomposed into voxel-like blocks.

### 18.8 Build Mode

Provide a dedicated Build Mode with toggle, build camera, placement preview, grid snapping, rotation, move, delete, copy, paste, multi-select, group movement, undo/redo, alignment, and placement validation. Display clear visual feedback for valid placement, invalid placement, collision, and protected objects.

### 18.9 Platform control layouts

- **Keyboard and mouse:** WASD movement, mouse camera, number keys for hotbar, scroll to change selected slot, and configurable primary/secondary actions.
- **Nintendo Switch:** left stick movement, right stick camera, D-pad or shoulder-button hotbar navigation, action button for use/interact, and dedicated accessible inventory and Build Mode actions. Final mapping must be validated against the official platform input requirements.
- **Touchscreen:** virtual joystick, swipe camera, large interaction buttons, touch-friendly hotbar, and accessible inventory/build controls.

All mappings must be remappable where platform policy and device capabilities permit.

### 18.10 Child-friendly accessibility

Use large, readable controls and recognizable icons; avoid rapid-input requirements and complex combinations. Provide a short interactive tutorial, simple tooltips, UI scaling, camera sensitivity settings, remapping, and reduced-motion options. Provide optional guidance for new players without forcing lengthy tutorials.

### 18.11 Local co-op

Each local co-op player has an independent inventory, hotbar, control mapping, item selection, and interaction state. Both players can build together. Prevent accidental cross-player inventory changes and ensure placement feedback clearly identifies the acting player. Preserve the existing shared-camera preference; split-screen remains a fallback only if required.

## 19. Save, Data, and Platform Requirements for New Systems

Persist inventory contents, hotbar assignments, item variants, placed item IDs and transforms, build state where appropriate, and player control preferences. Save/load must preserve item identity and prevent duplication, loss, or corruption. Shared source assets must be referenced by stable IDs rather than copied unnecessarily.

Food and item catalog records should include stable item ID, localized and international display names where useful, category, country of origin/compatibility, icon, thumbnail, prefab/model reference, footprint and scale metadata, placement mode, rotation rules, stackability and maximum stack size where applicable, interaction type, recipe/ingredient references where applicable, animation/audio references, and LOD/performance metadata.

Keep platform-specific input and persistence behind adapters. The browser prototype and Switch target must each be profiled and validated independently. Do not assume browser performance guarantees Switch performance.

## 20. Acceptance Criteria — Food, Inventory, and Controls

The feature is accepted when:

1. Launch countries and planned expansion countries have their own country-appropriate food and beverage catalogs.
2. The catalog includes the approved baseline items and can be extended through data-driven content.
3. All food, beverages, ingredients, and recipes are free; there is no currency or purchase loop.
4. No hunger or thirst mechanic exists.
5. Players can select, carry, serve, eat, and drink items using simple interactions.
6. Players can prepare food using optional, simple recipes.
7. NPCs can perform food-related daily-life behaviors without excessive simulation cost.
8. Food-related social interactions work in local co-op.
9. Inventory categories include all required item types, including Food & Beverages.
10. The nine-slot hotbar can be used with supported input devices.
11. Players can place objects using grid and free placement modes with valid previews and rules.
12. Build Mode supports the specified editing operations and undo/redo.
13. Each local co-op player has an independent inventory and hotbar.
14. Inventory, hotbar, placed objects, and control preferences persist correctly through save/load.
15. Protected landmarks cannot be duplicated or moved through item/build tools.
16. Controls and UI are usable by children and have platform-appropriate layouts.
17. New systems meet performance targets established by profiling on browser and authorized Switch development hardware.

## 21. Version History

**PRD v2.4 — 31 December 2026**

Added:
- Food & Beverage System and country-specific catalogs for launch and planned expansion countries.
- Free food, beverage, ingredient, and recipe access; no economy, hunger, or thirst mechanics.
- Simple cooking and recipe interactions.
- Food venues, exterior dining, NPC food behavior, and social/co-op activities.
- Easy Controls for keyboard/mouse, controller, Switch, and touchscreen.
- Nine-slot Hotbar and categorized Inventory.
- Item and Block Catalog with grid and free placement.
- Build Mode interactions and child-friendly accessibility.
- Save/data requirements and acceptance criteria for the new systems.

All earlier PRD v2.3 requirements remain in force. This update does not change the initial launch countries (Indonesia, Malaysia, Saudi Arabia), Palestine's expansion-only status, the exclusion of Kenya and Peru, the no-interior rule, the no-human-character rule, or the Godot 3.5.x/browser-prototype/Switch-target strategy.


## 23. Engine Standard — Godot 3.5.x

The project engine is changed from Godot 4 to **Godot 3.5.x**. Use the Godot 3.5 API and GDScript syntax throughout the project. Do not use Godot 4-only nodes, classes, rendering features, APIs, project settings, or syntax. All scripts and scenes must open and run in the pinned Godot 3.5.x toolchain without automatic conversion from Godot 4.

- Engine: Godot 3.5.x (pin one exact patch release for the project and CI/build environment).
- Primary language: GDScript compatible with Godot 3.5.
- Avoid C#/.NET and GDNative/native extensions in the core game. The Switch port route identified for Godot 3.5 may not support them; use GDScript-only gameplay and portable engine features unless the selected authorized port provider confirms otherwise in writing.
- Browser target: Godot 3.5 HTML5/WebAssembly export. Validate on the supported desktop browsers and document browser/WebGL requirements. Do not assume every browser/device combination is supported.
- Rendering: use a conservative, portable rendering feature set. Select GLES2/GLES3 settings only after a small browser-and-Switch technical prototype proves the chosen configuration works on both targets. Avoid shaders and rendering features that are unavailable in the selected Switch port.
- Keep gameplay, save data, input, audio, screenshot, lifecycle, and platform services behind platform adapter interfaces so browser and Switch implementations can differ without changing game rules.
- Do not use Godot 4 migration tooling or Godot 4-specific instructions in the project documentation, code-generation prompts, or build scripts.

## 24. Nintendo Switch Port Feasibility Gate — Mandatory from Prototype

Nintendo Switch remains a mandatory final target. However, Godot 3.5 does not provide a standard public Switch export template in the ordinary desktop editor. A Switch build requires a dedicated Godot 3.5-compatible console port/toolchain or an authorized porting partner, Nintendo developer authorization, access to the official Nintendo SDK and documentation, and approved development hardware. The team must verify the currently available Godot 3.5.x port and its feature limitations directly with the authorized provider before committing production scope.

**Mandatory early proof of feasibility:** before building the full game, create a vertical-slice project in the exact Godot 3.5.x version and test it on authorized Switch development hardware through the selected authorized port route. The slice must include: a 3D country scene; Countryball movement and camera; controller input; one representative building and landmark-scale asset; basic NPC/traffic test; inventory and nine-slot hotbar; save/load; audio; suspend/resume; and a small representative UI. Record the engine fork/patch, SDK version, renderer, supported APIs, known limitations, memory use, frame pacing, load times, save behavior, and build/signing workflow.

**Go/no-go rule:** full production may proceed only after the technical slice runs on the authorized Switch development environment and the port provider confirms a viable path for the required game systems. If the Godot 3.5 Switch port cannot support a required feature or cannot be licensed/accessed, stop and resolve the porting route before expanding content. Do not assume a later port will be straightforward.

**Switch release requirements:**
- Use only an authorized Nintendo development route and approved Switch SDK/toolchain.
- Build a native Switch version; never convert the HTML5/WebAssembly export into an NSP.
- Test on authorized development hardware, not only in a browser or emulator.
- Validate handheld and docked modes, Joy-Con and Pro Controller input, UI safe areas, readable text, performance, memory, storage, save/load, suspend/resume, error handling, and platform compliance.
- Set performance budgets from measurements on the actual target hardware. Reduce NPCs, traffic, draw calls, shadows, effects, world streaming load, and active objects as required.
- Obtain the final `.nsp` only through Nintendo's authorized packaging, signing, submission, and approval process. Never use unofficial homebrew packaging or security bypasses for the commercial release.

The existence of a community or middleware port is not proof that this specific project is compatible or approved. Switch compatibility is accepted only after the project's own test build passes on authorized hardware and the complete release process is confirmed.

## 25. Version History

**PRD v2.5 — 31 December 2026**

- Changed the required engine from Godot 4 to Godot 3.5.x.
- Standardized the project on Godot 3.5-compatible GDScript and APIs.
- Added restrictions against Godot 4-only features and unverified native extensions.
- Added an early mandatory Nintendo Switch technical feasibility gate using the exact Godot 3.5.x port/toolchain and authorized development hardware.
- Strengthened the Switch acceptance criteria, including controller, save/load, lifecycle, performance, memory, and authorized NSP release validation.
- Preserved the existing gameplay, country, food, inventory, building, and content requirements from PRD v2.4.

## 26. PRD v2.6 — Godot 3.5 Edition: Improved Graphics, Expansion Countries, Transport

This section records decisions made while building. Gameplay rules from v2.5 are unchanged. Where a sentence elsewhere in this document says "planned expansion", this section is newer.

### 26.1 Content scope

- 25 country worlds are in the game: Indonesia, Malaysia, Saudi Arabia, and all 22 expansion countries (Palestine, Japan, South Korea, Singapore, Thailand, China, Turkey, United Arab Emirates, Egypt, Morocco, South Africa, United Kingdom, France, Italy, Switzerland, United States, Canada, Mexico, Brazil, Argentina, Australia, New Zealand). No other country is added.
- Each has its own terrain, starter town, buildings, outfits, animals, vehicles, events, seasons, food and exactly one signature landmark (section "National Landmark Coverage").
- Sacred and memorial sites are fixed, cannot be recoloured or moved, and have a quiet zone in which emotes, horns and games are switched off.
- Cultural descriptions were written from general knowledge. They have not been reviewed by people from those countries; that review is still open.

### 26.2 Improved graphics

- Direction: Stylized High-Quality Low-Poly 3D. Clear silhouettes, soft shading, a fine hand-painted grain, warm light.
- One shared world shader for buildings, props, vehicles and characters; separate shaders for ground, grass, sea, rivers and sky.
- Water: summed waves, colour by depth, foam at the shore. No screen or depth texture, so it runs on GLES2.
- Vegetation: instanced grass and flowers that sway and bend away from the player.
- Light follows the clock; lamps and windows glow at night through additive light pools instead of real lights.
- Three levels, "Ringan / Sedang / Bagus" (light, normal, fine), selectable at any time. Every effect has a fallback in the light level.
- Far objects are drawn as merged chunks; the player's surroundings keep their detail.

### 26.3 Public transport

- Trains start and end at stations; the player can ride, choose where to get off and watch other areas pass. Rails may cross roads; barriers close by themselves before a train comes.
- Small boats sail near the beach from a landing stage. Cruise ships leave from the harbour and aeroplanes from the airport; both take the player to another country.
- Nothing costs anything and nobody can be hurt.

### 26.4 Menus

- In the main menu, left and right on the D-pad choose a country while the globe turns to it. Saved worlds can be opened, copied, backed up and deleted with one button each; deleting always asks first.
- All menu entries carry a picture, so that children who cannot read yet can find them.

### 26.5 Food, inventory and controls (sections 17 and 18)

- 313 dishes and drinks with 89 ingredients, each with its own model and picture.
- Nine quick slots, a bag with nine groups, search, filters, favourites, drag and drop, and building blocks that stack up to 15 high.
- Every player in local co-op has their own slots, bag and buttons.
- Button and key remapping, camera sensitivity, text size, reduced motion, a touch layout and a nine-step lesson.

### 26.6 What must be verified outside this repository

- Frame rate, memory and loading times on a real console. PC measurements do not prove them.
- Browser play in each supported browser.
- Cultural review of the 22 expansion countries.

### 26.7 Distribution note

This edition is a private, non-commercial build that a parent makes for their own child's own console. It is not a commercial release and is not sold or published. The rules for a commercial release in this document (authorized SDK, signing, submission) are unchanged and still have to be met before anything is distributed.

## 27. Version History

**PRD v2.6 — 31 December 2026**

- Renderer fixed to Godot 3.5.1 GLES2; new graphics requirements that respect it.
- The 22 expansion countries moved from "planned" to "built, awaiting review".
- Transport, globe navigation, menu pictures, touch layout and lesson added to the requirements.
