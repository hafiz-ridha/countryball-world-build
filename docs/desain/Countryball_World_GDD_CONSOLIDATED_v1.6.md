## COUNTRYBALL WORLD — GAME DESIGN DOCUMENT

GDD Version: v1.6

Based on: Countryball World PRD v2.6

Date: 31 December 2026

Engine: Godot 3.5.1

Genre: Cozy 3D sandbox / city-building / exploration

Primary experience: Single-player first; local two-player co-op in full release

Visual direction: Stylized High-Quality Low-Poly 3D — cozy, colorful, warm

# 1. Purpose and Design Pillars

This GDD translates the product requirements into player-facing rules, systems, content, and interaction behavior. It is the gameplay reference for designers, artists, level designers, and QA.

Four pillars:

1. **Explore:** discover large connected country worlds, districts, nature, architecture, and landmarks.
1. **Build:** freely create villages, towns, city districts, roads, parks, and infrastructure.
1. **Live:** watch and interact with Countryballs, animals, vehicles, and public activities.
1. **Travel:** use roads, rail, boats, and aircraft as part of a relaxed world.
The game has no combat, death, survival pressure, mandatory grinding, punitive failure, or required mission chain. All activities are optional.

# 2. Player Experience and Audience

- Easy to understand for children and families; satisfying for relaxed creative players.
- Players may explore, build, observe the world, customize avatars, take photos, or do nothing.
- No single correct way to play and no pressure to optimize a city.
- Controls and menus must work with mouse/keyboard and controllers.
- The game should communicate through readable icons, short labels, contextual prompts, and friendly animation.
# 3. Core Gameplay Loop

1. Choose a country and a saved world.
1. Select or customize a spherical Countryball avatar.
1. Enter the world and explore a district.
1. Discover buildings, transport, animals, activities, and landmarks.
1. Open build mode to place or edit structures and props.
1. Observe the living world react to the player and the environment.
1. Save the world, take photos, or move to another district/country.
There is no mandatory progression gate between these steps.

# 4. Countries and World Identity

The world contains 25 selectable countries. Section 25 lists the 22 that were added to the first three:

- Indonesia — Monas is the single signature landmark.
- Malaysia — Petronas Twin Towers complex is the single signature landmark.
- Saudi Arabia — Kaaba at Masjid al-Haram is the single signature landmark.
Each country has its own world, district set, architecture, nature, NPC appearance pool, transport set, ambient sound palette, and save data. The landmark is unique per country world save and must not be duplicated by copy/paste. Saudi religious architecture and the Kaaba must be represented respectfully and must not be treated as ordinary recolorable decoration.

## 4.1 District composition

Each country world should include multiple connected districts. Exact dimensions are established through traversal and performance tests, not arbitrary kilometer targets.

- Urban core and commercial streets.
- Residential neighborhoods.
- Traditional village / heritage area.
- Public park and recreation area.
- Transport hub.
- Country-appropriate natural district such as coast, rice fields, rainforest, mountain, desert, or oasis.
- Expansion/build areas.
District transitions should use believable geography, roads, paths, rail, bridges, and terrain.

# 5. Avatar Design and Customization

All player and NPC characters remain spherical Countryballs. Their national flag identity must remain recognizable. No human-shaped bodies, arms, or legs are introduced.

## 5.1 Avatar selection

- At least 30 distinct playable presets in the full initial release.
- At least 10 presets associated with each launch country.
- At least 20 additional cosmetic combinations through modular customization.
- Presets vary in face, eyes, expression, headwear, hair-like decorations, outfits, and accessories—not merely flag recolors.
- Randomize, favorite, recent, save preset, reset, equip, and unequip actions.
- Avatar selection is not gated by grinding or mandatory missions.
## 5.2 Cosmetic slots

Hair/head decoration, headwear, eyewear, face decoration, upper outfit, lower wrap/outfit, neck, back, side accessory, and special. Some items occupy multiple slots. Compatibility rules prevent clipping. Flag texture remains legible.

## 5.3 Cultural collections

Optional respectful collections may include Indonesian batik-inspired details and blangkon-inspired headwear; Malaysian songkok-inspired and baju Melayu-inspired styling; and Saudi ghutra/shemagh-inspired, agal-inspired, and jubah-inspired styling. These are optional cosmetics, not mandatory uniforms or caricatures.

## 5.4 Animation

Cosmetics remain attached during idle, roll, bounce, jump, sleep, dance, greet, and emote animations. NPCs use varied combinations while distant NPCs may use simplified variants.

# 6. Player Movement and Camera

- Third-person movement is the default exploration mode.
- Camera supports orbit, zoom, collision avoidance, and smooth follow.
- Build mode provides an elevated/top-down camera and precise placement controls.
- Photo mode provides free framing, orbit, zoom, tilt, optional poses/emotes, and HUD visibility controls.
- Provide reduced camera motion, sensitivity settings, and stable follow options.
- Avoid camera clipping through important geometry and sudden camera snaps.
# 7. Building and City Creation

## 7.1 Placement modes

- **Free placement:** trees, rocks, benches, lamps, decorations, and selected props.
- **Grid / snap placement:** buildings, roads, sidewalks, tracks, and structured infrastructure.
- Contextual snapping may align buildings to lots, roads, sidewalks, and neighboring structures.
## 7.2 Placement workflow

1. Open build toolbar.
1. Choose category and asset.
1. Move placement ghost.
1. Rotate or choose supported variant.
1. Review valid/invalid feedback.
1. Confirm or cancel.
1. Use move, duplicate, delete, undo, or redo as needed.
Invalid placement examples: unsupported overlap, floating foundations, blocked critical routes, protected-object collision, or ordinary building placement in deep water.

## 7.3 Building catalog

The catalog includes residential, commercial, public/civic, education, healthcare, recreation/tourism, industrial/agricultural/service, transport, utilities, roads, nature, and decoration categories. All buildings are exterior-only. No enterable interiors or interior furniture systems.

The minimum content targets from the PRD remain release acceptance targets: 12 residential, 10 commercial, 8 public/civic/education/healthcare, 6 recreation/tourism/industrial/service models, and 20 outdoor props per country, plus country-specific infrastructure variants and one unique landmark per country. Meaningful silhouette/layout/facade/function differences are required; recolors alone do not count.

## 7.4 Road and rail tools

Road presets support straight, curved, junction, roundabout, bridge, and suitable elevated/underground entrance pieces. Road connections should support sidewalks, curbs, lane markings, crossings, lights, and signs. Rail tools support track segments, curves, stations, crossings, and depot links. Validation identifies disconnected or impossible connections.

## 7.5 District tools

- Multi-select objects and select a rectangular/freeform district.
- Copy, paste, rotate, move, and delete a selection.
- Preview and validate before committing.
- Exclude transient NPCs and vehicles by default.
- Preserve relationships among roads, sidewalks, buildings, and props where possible.
- Unique landmarks are never duplicated.
- Undo district operations when within practical history/memory limits.
## 7.6 Optional zoning

Residential, commercial, mixed-use, civic, education, healthcare, recreation, industrial/logistics, agriculture, tourism, and transport zones are optional organizational labels. They do not impose taxes, upkeep, demand penalties, or failure states.

# 8. Vehicles and Transportation

Two complementary systems:

- **Player driving:** enter/exit, steer, accelerate, brake, reverse, camera control, forgiving arcade handling, optional assistance.
- **Traffic simulation:** autonomous vehicles follow lane/waypoint routes, stop at signals, yield to pedestrians, and recover from route errors.
Vehicle categories include cars, taxis, buses, minibuses, motorcycles, bicycles, delivery/service vehicles, trains, metro/LRT/MRT-style trains, boats/ferries, and aircraft. Country-specific subsets and designs apply.

Public transport stops at designated stops/platforms/docks. Passenger boarding and alighting are represented by exterior NPC movement; vehicle interiors are not required. No fuel, maintenance, money, damage penalties, or punitive collision outcomes.

# 9. Living World and NPCs

The world should remain active when the player stands still.

## 9.1 NPC behavior

NPCs wander, walk routes, greet, wave, chat, gather, shop, visit parks, watch transport, play, take photos, and participate in public activities. Daily schedules vary by time of day and district.

## 9.2 World reaction

NPCs may react to player proximity, emotes, simple interactions, nearby horns, weather, transport arrivals, festivals, and landmark visits. Reactions should be friendly and non-hostile.

## 9.3 Animals

Animals wander, eat, rest, make contextual sounds, and react gently to nearby players. Country-appropriate animals are selected by district.

## 9.4 Simulation distance

- Near: full lightweight behavior and interactions.
- Mid: simplified state and route updates.
- Far: schedule/statistical representation.
- Outside active world: inactive until needed.
Simulation must use caps, pooling, cooldowns, and distance activation.

# 10. Activities and Discovery

Optional activities include football, badminton, basketball, cycling, picnic, fishing in designated locations, market browsing, greeting, dancing, group photos, watching trains/boats/planes, observing animals, visiting landmarks, and exploring viewpoints. Activities are short, accessible, and easy to stop.

An optional country guide can show short age-appropriate facts about landmarks, architecture, transport, nature, animals, and culture. Discovery is not a mandatory checklist.

# 11. Time, Weather, Lighting, and Audio

- Time-of-day phases: morning, midday, afternoon, sunset, evening, night.
- Weather: clear, cloudy, rain, fog, and geographically appropriate optional variants.
- Weather never damages player progress or structures.
- NPCs may use umbrellas or move to covered outdoor areas during rain.
- District-specific ambient sound and original/properly licensed music.
- Separate music, ambience, effects, and announcement volume controls.
- Captions/subtitles for important announcements.
- Cozy readable night lighting; no excessive darkness or sudden loud sounds.
# 12. World and Save Management

- Multiple world slots per country, subject to storage limits.
- World metadata: stable ID, name, country, creation date, last played, thumbnail, settings, schema version.
- Rename, load, duplicate, export, import, and delete where platform APIs permit.
- Autosave after meaningful edits and safe intervals; manual save where supported.
- Strong confirmation for destructive actions.
- Browser uses persistent storage where available and user-controlled export/import backups.
- Switch uses official platform save-data APIs only.
- Do not promise cross-platform save synchronization unless implemented and verified.
# 13. Multiplayer

Full-release target: local two-player co-op in one shared world. Shared camera is default; split-screen is optional only if needed. Both players can explore, build, use activities, and drive supported vehicles. Each player chooses a different avatar. Define clear input ownership and resolve simultaneous object edits. Online multiplayer is not a launch commitment.

# 14. UI and UX

Icon-first UI with short labels, readable thumbnails, tooltips/focus descriptions, and controller navigation. Main menu: Continue, Select Country, World Manager, Avatar Creator, Collections/Album, Settings, Credits. Build toolbar: Home, Build, Nature, Buildings/Landmarks, Transport, NPC/Activities, Avatar, Photo, Weather/Time, Settings. Essential actions must not depend on hover.

A short lesson and first-time hints are optional and can be stopped at any time. Menus must clearly show selected, disabled, invalid, and focus states without relying on color alone.

# 15. Accessibility and Family Experience

- Adjustable UI scale/text size where practical.
- High-contrast UI option.
- Reduced camera motion and stable follow camera.
- Separate audio controls and captions for important audio.
- Simple interaction options and forgiving vehicle handling.
- Avoid fast-reaction or precision requirements for core activities.
- No monetized gambling, loot boxes, or pay-to-win systems.
# 16. Photo Mode and Collections

Photo mode supports framing, camera orbit, zoom, tilt, optional poses, and HUD toggles. An album may index photos by country, world, district, landmark, and capture date where supported. Collections include avatars, cosmetics, vehicles, buildings, decorations, landmarks, and optional discovery entries. No essential content is gated behind collections.

# 17. Content, Art, and Audio Rules

- Cozy, colorful, warm low-poly 3D with friendly rounded silhouettes.
- Country-specific authenticity and respectful cultural representation.
- Original or properly licensed audio and visual assets.
- No human-shaped NPCs.
- No interiors.
- No combat, death, survival pressure, mandatory grind, or punitive failure.
- Do not claim planned assets are complete until created and QA-verified.
# 18. Game Modes and Release Scope

- Explore mode: walk, travel, observe, and interact.
- Build mode: place and edit structures and districts.
- Photo mode: capture scenes and memories.
- Local co-op: full-release feature.
There is no required campaign or competitive mode.

# 19. Key UX Acceptance Criteria

- A new player can enter a world and move, rotate camera, interact, and open build mode without a mandatory tutorial.
- Player can place, rotate, move, duplicate, delete, undo, and redo supported objects.
- Invalid placements are communicated before confirmation.
- Player can drive supported vehicles without punitive collision consequences.
- NPCs and traffic visibly react and move around the world.
- Save/load preserves player-built content and landmark uniqueness.
- Two local players can select different avatars and share a world in the full release.
# 20. Open Design Decisions to Validate

These items should be resolved by prototypes and playtests rather than guessed:

- Exact world dimensions and average traversal time.
- Final camera defaults and maximum zoom.
- Exact avatar preset count beyond minimum targets.
- Exact vehicle roster per country.
- Whether second player on PC uses a second controller or another supported input arrangement.
- Which photo export options each platform allows.
- Final launch languages.
- Whether split-screen is needed.
- Exact content density and NPC/traffic caps per target hardware.
21. World Scale and Visual Proportion Rules

# 21.1 Consistent Scale

The world must use consistent relative proportions. Buildings, Countryballs, animals, vehicles, roads, furniture, and landmarks should look like they belong in the same world. The cozy art style may simplify shapes, but it must not create accidental size mismatches.

# 21.2 Reference Dimensions

- The project uses 1 Godot world unit = 1 meter.
- A standard exterior door should read as approximately 2.0–2.1 m high.
- Roads, sidewalks, parking spaces, vehicles, and transport platforms must be sized to work together.
- Player and NPC Countryballs share a consistent base diameter.
- Buildings use documented footprints, floor heights, roof heights, and height classes.
- Animals use species-based proportions: a cat is clearly smaller than a cow; a camel or horse is larger than a cat and proportionate to nearby Countryballs and vehicles.
# 21.3 Architecture and Country Identity

Traditional architecture must be sized using appropriate references. A Joglo can be larger than a small shop or modest home if its real architectural footprint justifies it, but it must not accidentally dwarf a hotel, school, or civic building due to inconsistent asset scaling. Similar rules apply to Malay and Saudi architecture.

# 21.4 Asset Review

Before an asset is accepted, review it beside shared reference objects:

- Countryball beside a door, bench, and car.
- Cat beside cow and other animals.
- Joglo beside shop, hotel, school, and road.
- Bus on a road and train at a platform.
- Camel beside Countryball and vehicle.
- National landmark beside surrounding city buildings.
Review both normal gameplay camera and build camera. Perspective must not be mistaken for actual model scale.

# 21.5 Design Rule

Stylization may exaggerate a feature for readability or charm, but the exaggeration must be deliberate, documented, and consistent. Never use arbitrary per-object scaling to compensate for a poorly authored model.


Expansion Update — GDD v1.3

Update date: 30 December 2026

Scope decision: Palestine is a planned expansion country in Asia. The initial release remains Indonesia, Malaysia, and Saudi Arabia.

# 22. Palestine Expansion World

- Release status: playable since GDD v1.6; cultural review still open. Country ID: PS. Continent: Asia.
- World mood: warm, welcoming, historic, family-friendly and visually varied, with a respectful portrayal of Palestinian daily life and cultural heritage.
- Potential districts and landscapes: Jerusalem historic district and surrounding hills; Bethlehem streets and stone architecture; Nablus old-city market environment; West Bank hillside villages, olive groves and agricultural terraces; and a Mediterranean coastal district inspired by Gaza. Final map composition requires geographic and cultural review.
- Architecture palette: local limestone and stone façades, traditional courtyard houses, narrow historic streets, markets, terraces, contemporary residential blocks, civic buildings, and modern Palestinian urban streetscapes.
- Living-world activities: strolling through markets, visiting public squares and parks, observing olive harvest and local crafts, café and family gathering scenes, photography, and gentle community activities. Activities remain optional and non-competitive.
- Country-specific transport, vegetation, animals, ambient audio, food stalls and NPC schedules should be researched and authored for Palestine rather than copied from other country worlds.
# 23. Palestine Signature Landmark

- Provisional landmark: Dome of the Rock, Jerusalem. Treat it as one landmark complex/asset and preserve its recognizable architecture and context.
- Because of its religious significance, use accurate references and respectful presentation. No playful interactions, arbitrary recoloring, or free customization.
- The final selection is subject to cultural/architectural review before asset production. The persistent unique-landmark rules apply.
# 24. Global Map and Travel

- Place Palestine in the Asia expansion list and show a clear Planned/Coming in Expansion state before release.
- The country card becomes selectable only when the expansion is installed or enabled. Once available, use the standard travel presentation, route animation, origin/destination flags, audio crossfade, skippable transition, and reduced-motion setting.

Content Architecture Update — GDD v1.5

Update date: 30 December 2026

Design decision: each playable country receives one unique signature landmark; suitable non-landmark assets and technical systems may be reused through a shared catalog.

# Country Signature Landmarks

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
# Reusable World Asset Design

- Build a shared reusable asset library for common, non-identity-defining content: road segments, sidewalks, curbs, traffic lights, generic street furniture, benches, lamps, bins, utility poles, generic signs, modular windows/doors where architecturally suitable, vegetation families, rocks, terrain materials, water systems, vehicle base systems, audio tools, shaders, and UI components.
- Reusable assets may be shared directly when they are genuinely common and geographically plausible. Otherwise create country-specific variants using distinct geometry, proportions, materials, signs, textures, and details.
- Use modular architecture kits for reusable technical parts, not to erase local identity. Country-specific façades, rooflines, entrances, ornament, colors, street layouts, and proportions must remain authentic.
- Vehicles can share rigging, control code, wheel systems, animation, and LOD methods; visible vehicle models, liveries, signage, and route behavior should reflect the country when relevant.
- Vegetation and animals may be shared only when the species naturally occur in the relevant country or region. Do not distribute every country's species indiscriminately.
- NPC behavior, schedule systems, traffic logic, building interaction points, save systems, and world managers should be reusable systems. Country-specific data, dialogue, outfits, activities, and audio remain configurable.
- Shared assets should be referenced by stable asset IDs from a central catalog. Country data lists compatible assets; avoid unnecessary duplicate copies in country folders.
- Use variants instead of duplicated meshes where a controlled material or accessory change is enough. Do not count simple recolors as distinct country-specific hero buildings or signature landmarks.

# GDD v1.6 — Godot 3.5 Edition

Update date: 31 December 2026. The rules above stay as they are; this part describes how the added systems play.

# 25. The 25 Countries

| Region | Countries and signature landmark |
| --- | --- |
| Asia | Indonesia (Monas), Malaysia (Petronas Twin Towers), Singapore (Merlion), Thailand (Wat Arun), Japan (Mount Fuji), South Korea (N Seoul Tower), China (Great Wall) |
| Middle East and Turkey | Saudi Arabia (Kaaba), Palestine (Dome of the Rock), United Arab Emirates (Burj Khalifa), Turkey (Hagia Sophia) |
| Africa | Egypt (Pyramids of Giza), Morocco (Hassan II Mosque), South Africa (Table Mountain) |
| Europe | United Kingdom (Elizabeth Tower), France (Eiffel Tower), Italy (Colosseum), Switzerland (Matterhorn) |
| Americas | United States (Statue of Liberty), Canada (CN Tower), Mexico (Chichén Itzá), Brazil (Christ the Redeemer), Argentina (Obelisk) |
| Oceania | Australia (Sydney Opera House), New Zealand (Sky Tower) |

Each country opens with a finished starter town, its own hills and coast, and residents who wear and do things that belong there. Only one world is in memory at a time. The Saudi Countryball hops and never rolls, so that its flag never touches the ground upside down.

# 26. Getting Around

- **Train.** Walk to a platform; when the train stands still, get on. The train calls at every station and ends at the last one. The player can get off at any stop. Road traffic waits at barriers that lower themselves.
- **Small boat.** From a landing stage on the beach, along the coast and back.
- **Cruise ship and aeroplane.** From the harbour or the airport: choose a country on a list with flags, see a short departure, arrive.
- **Own vehicles.** Cars, motorcycles, bicycles, buses and local vehicles can be driven; there is no fuel and no damage.

# 27. Food and Drink

- Stalls, cafés, restaurants, bakeries, food trucks, coffee stands, juice bars and food courts open the menu of the country. All food is free.
- A dish is carried beside the ball. One press starts eating, four bites finish it, another press stops. There is no hunger or thirst, and one can always have more.
- **Cooking.** Choose a dish, tap every ingredient into the pot, stir three times. No clock, no wrong order, no failure.
- **Sharing.** Near a resident or the other player the button gives the dish away. Residents thank the giver and eat it.
- Residents buy food themselves, take it to a bench or table and eat there.
- Sitting at a picnic or dining table, the player can open the basket and eat without getting up.

# 28. Bag, Quick Slots and Blocks

- Nine quick slots are always on screen. They hold dishes, blocks, buildings, plants or tools. Choosing a building item and pressing the button enters build mode with it in hand.
- The bag has nine groups: Blocks, Buildings, Roads and Facilities, Furniture and Decoration, Nature, Vehicles, Food and Drink, Tools, Special. A tenth tab holds favourites.
- 14 building blocks of one metre stand on the ground, on each other or against each other, up to 15 high. Holding the button paints a row at the same height. 1500 blocks fit in a world, next to 1400 other objects.
- The signature landmark is in the group Special and can be placed once.

# 29. Controls

| Action | Keyboard and mouse | Controller (Switch label) | Touch |
| --- | --- | --- | --- |
| Walk | WASD | Left stick | Round stick |
| Look | Drag | Right stick | Swipe |
| Jump / roll | Space / Shift | A / X | Large buttons |
| Use, greet, eat, share | F | B | Hand button |
| Quick slots | 1–9 | L / R | Tap a slot |
| Bag | I | − | "Tas" |
| Build | B | Y | "Bangun" |
| Emotes | H J K L N | D-pad, left stick press | — |

Actions can be put on other keys and buttons; the action that was there takes the old place. Start, Y, Escape and 1–9 are fixed so that nobody can lock themselves out.

# 30. The First Minutes

A nine-step lesson watches what the player does: walk, look, jump, choose a slot, take food from the bag, eat, build, place, finish. A step waits as long as needed. It runs once in the first world and can be started or stopped from the menu.

# 31. Look

- Low-poly shapes with rounded edges where the eye rests; a fine painted grain keeps large faces from looking empty.
- Colours come from each country's land: red rock, rice green, snow, desert gold.
- Water is readable from afar: light at the beach, deep blue outside, foam where it meets land.
- Night is friendly: windows, lamps and stars, never black.
