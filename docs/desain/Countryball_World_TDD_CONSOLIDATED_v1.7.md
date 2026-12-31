## COUNTRYBALL WORLD — TECHNICAL DESIGN DOCUMENT

TDD Version: v1.7

Based on: Countryball World PRD v2.6 and GDD v1.6

Date: 31 December 2026

Engine: Godot 3.5.1 (GLES2)

Primary language: GDScript

Initial target: Desktop web browser

Final target: Authorized native Nintendo Switch port

# 1. Purpose and Engineering Principles

This TDD defines a practical technical architecture for implementing Countryball World. It is a design baseline, not proof that features or assets already exist.

Principles:

- Data-driven content and stable IDs.
- Separate gameplay systems from platform-specific services.
- Prototype high-risk systems early.
- Profile on target hardware; do not infer Switch performance from browser results.
- Save authored world data separately from player modifications.
- Use scalable simulation and asset complexity.
- Keep cultural and landmark rules enforceable in data and code.
# 2. Technology Baseline

- Godot 3.5.1 with GDScript only; no C#, GDNative or Godot 4 features.
- GLES2 renderer, the common ground of WebGL 1, desktop and the console build.
- Web export using supported Godot HTML5/WebAssembly workflow; prefer single-threaded configuration for broad compatibility.
- Native Switch port requires authorized Nintendo access, official SDK/documentation, supported porting approach, development hardware, and official packaging/signing/submission.
- Do not attempt unofficial NSP generation or platform bypasses.
The version is pinned to 3.5.1. Section 27A describes the implementation in this version. Upgrades require regression testing.

# 3. High-Level Architecture

## 3.1 Layers

1. **Presentation:** scenes, UI, camera, animation, audio, effects.
1. **Gameplay:** player, avatar, building, vehicle, NPC, activity, world-event systems.
1. **World/domain data:** country definitions, districts, asset catalogs, placed-object records, save schema.
1. **Platform services:** input, persistence, screenshot, lifecycle, display/audio settings.
1. **Content assets:** meshes, materials, textures, animations, audio, thumbnails, localization.
Gameplay code must call platform service interfaces rather than browser or Switch APIs directly.

## 3.2 Suggested Autoloads / Services

- `GameManager`: high-level state and scene flow.
- `WorldManager`: active country/world/district context.
- `SaveManager`: save slots, serialization, migrations, validation.
- `ContentRegistry`: catalog lookup by stable asset ID.
- `InputManager`: device-aware action mapping and prompts.
- `AudioManager`: audio buses and contextual ambience.
- `TimeWeatherManager`: time, weather, and lighting state.
- `NPCManager`: NPC lifecycle and simulation activation.
- `TrafficManager`: vehicle routes and traffic density.
- `BuildManager`: placement, validation, selection, undo/redo.
- `AvatarManager`: presets, cosmetics, compatibility.
- `PhotoManager`: photo-mode state and platform capture adapter.
- `SettingsManager`: player and world settings.
Avoid turning every manager into a global singleton. Use scene-owned controllers for district-specific or temporary behavior.

# 4. Project and Folder Structure

res://
  autoload/
  core/
    state/
    events/
    utilities/
  platform/
    browser/
    switch_adapter/
    interfaces/
  data/
    countries/
    districts/
    buildings/
    vehicles/
    avatars/
    activities/
    localization/
  scenes/
    boot/
    menus/
    worlds/
      indonesia/
      malaysia/
      saudi_arabia/
    player/
    avatars/
    buildings/
    vehicles/
    npcs/
    animals/
    activities/
    ui/
  scripts/
    world/
    building/
    traffic/
    npc/
    avatar/
    save/
    camera/
    audio/
  assets/
    models/
    materials/
    textures/
    animations/
    audio/
    ui/
    thumbnails/
  tests/
    unit/
    integration/
    performance/
  docs/

Keep source assets and import settings version-controlled. Avoid opaque filenames; stable IDs belong in data definitions.

# 5. Data-Driven Content Schemas

## 5.1 Country definition

Suggested fields:

- `country_id`
- `display_name_key`
- `flag_texture`
- `world_scene_id`
- `district_ids`
- `building_catalog_ids`
- `vehicle_catalog_ids`
- `npc_preset_pool`
- `animal_pool`
- `ambient_audio_profile`
- `landmark_asset_id`
## 5.2 Asset catalog

Suggested fields:

- `asset_id` (immutable stable ID)
- `display_name_key`
- `country_compatibility`
- `category` / `subcategory`
- `prefab_scene`
- `thumbnail`
- `footprint`
- `height_class`
- `placement_mode`
- `rotation_supported`
- `scale_limits`
- `variant_ids`
- `lod_profile`
- `zone_tags`
- `unique_landmark`
- `performance_cost_class`
## 5.3 Avatar definition

- `avatar_preset_id`
- `country_identity_id`
- `base_scene`
- `eye_style_id`
- `expression_set_id`
- `default_cosmetic_ids`
- `allowed_cosmetic_slots`
- `thumbnail`
- `npc_eligible`
- `performance_variant_id`
## 5.4 Stable identity

Never use array index, display name, or resource load order as a persistent identity. Asset IDs must remain stable across releases. Removed assets need migration/compatibility handling.

# 6. World and District Streaming

## 6.1 World partition

Divide large worlds into district or spatial chunks. Each chunk has:

- Stable chunk ID.
- Bounds and neighbor links.
- Static authored scene reference.
- Player modification data.
- Spawn points and route links.
- LOD and activation settings.
## 6.2 Activation tiers

- **Near:** interactive objects, full player-adjacent NPC behavior, vehicle control, high-detail assets.
- **Mid:** simplified NPC state updates, reduced animation, route movement.
- **Far:** impostors or simplified scenery, schedule/statistical representation.
- **Inactive:** no active simulation; persisted world state remains available.
## 6.3 Streaming behavior

- Load adjacent chunks based on player position and travel direction.
- Preload likely next chunks where memory permits.
- Unload only non-dirty chunks or after safely committing changes.
- Avoid synchronous heavy asset loads during active movement.
- Use a loading boundary or transition if seamless streaming cannot meet memory/performance budgets.
- Profile memory, stutter, and load times on representative target hardware.
Exact chunk dimensions and streaming radius are tuning parameters, not fixed assumptions.

# 7. Building and District Editing Architecture

## 7.1 Placed object model

A placed object record should contain:

- `instance_id`
- `asset_id`
- `transform`
- `variant_id`
- supported customization values
- owning district/chunk ID
- optional zone ID
- object flags (protected, landmark, authored/player-created)
## 7.2 Placement pipeline

1. Resolve catalog asset by ID.
1. Spawn a preview instance.
1. Apply grid/free placement policy.
1. Calculate snap candidates.
1. Validate terrain, collision, protected objects, water, and route constraints.
1. Show valid/invalid preview.
1. On confirm, create placed-object record and scene instance.
1. Push reversible command into undo history.
1. Mark affected chunk dirty for saving.
## 7.3 Undo/redo

Use command objects or reversible operation records. Commands include create, delete, transform, variant change, and district paste. Use bounded history to prevent unbounded memory growth. Batch multi-object district operations into a single logical command where possible.

## 7.4 District copy/paste

- Serialize selected placed-object records, not live NPC/vehicle runtime state.
- Store relative transforms against a selection origin.
- Recalculate collisions and terrain support at paste destination.
- Remap instance IDs on paste.
- Preserve compatible links where possible.
- Exclude unique landmark assets and protected authored objects.
- Validate route continuity after road/rail paste.
- Commit atomically: either all accepted objects are placed or the operation is cancelled/clearly reports skipped items.
## 7.5 Landmark uniqueness

Maintain a persistent landmark registry per world:

`landmark_key -> instance_id / placed_state`.

Build validation must reject a second instance even if the original scene is unloaded. Save/load and district paste must run the same validation.

# 8. Avatar System

- Modular base Countryball scene with spherical body and flag material.
- Cosmetic attachment points/slots defined in a shared rig or attachment map.
- Cosmetic compatibility metadata handles slot conflicts and hide rules.
- Presets reference stable cosmetic IDs; save files do not duplicate mesh resources.
- NPC appearance selection uses seeded or deterministic preset selection to reduce visible repetition.
- Distant NPCs use simplified cosmetic combinations and lower animation update rates.
- Flag texture must remain legible and must not be unintentionally recolored by cosmetic tinting.
- Validate every shipped preset and representative slot combination for clipping and animation attachment.
# 9. NPC and Animal Simulation

## 9.1 NPC state machine

Suggested states: `IDLE`, `WANDER`, `FOLLOW_ROUTE`, `SOCIALIZE`, `ACTIVITY`, `WATCH_TRANSPORT`, `REACT`, `REST`.

Transitions depend on schedule, destination availability, distance tier, and nearby events.

## 9.2 Navigation

Use authored navigation regions and waypoint graphs. Avoid requiring every NPC to solve expensive global pathfinding continuously. Cache route segments and stagger path requests. Reserve narrow paths or use local avoidance where feasible.

## 9.3 Scheduling

Schedule profiles are data-driven by country, district, day phase, and NPC role. Use deterministic seeds for reproducible behavior during testing. Schedules are soft preferences, not strict missions.

## 9.4 Animals

Use lightweight state machines and district-specific spawn pools. Limit active agents and use pooled scenes. Animal-player reactions must be gentle and non-hostile.

# 10. Traffic and Vehicle Systems

## 10.1 Road graph

Represent roads as connected lane/route graph data:

- Nodes: junctions, stops, route endpoints.
- Edges: lane segments with direction, speed class, and connection metadata.
- Route links: legal turn connections.
- Traffic control: signals, stop/yield rules, crossings.
## 10.2 Traffic agent

Each vehicle follows a route with:

- Current edge and progress.
- Target speed and acceleration limits.
- Following distance.
- Junction intent.
- Stop state and recovery timer.
- Distance simulation tier.
Use a capped active-agent count and spawn/despawn around active districts. Avoid full physics simulation for distant traffic.

## 10.3 Player driving

Use an arcade controller with tunable steering, acceleration, braking, reverse, and speed cap. Separate input and vehicle motion logic. Collision response should be gentle and non-punitive. Provide recovery to a safe road or spawn point if stuck.

## 10.4 Public transport

Route schedules are lightweight and can be approximate. Buses stop at stops; trains at platforms; boats at docks. Boarding is an exterior NPC animation. Do not require vehicle interiors.

# 11. Save System and Data Integrity

## 11.1 Save model

Suggested hierarchy:

- Profile settings and avatar preferences.
- Country world slots.
- World metadata and schema version.
- Player-built object records per chunk.
- Landmark registry.
- Optional vehicle customizations.
- Optional collection/photo metadata.
Keep authored world data in game resources; save only player modifications and necessary state.

## 11.2 Save transaction

1. Build a consistent snapshot of dirty world data.
1. Serialize to a temporary/staged record.
1. Validate serialized structure.
1. Write using platform persistence adapter.
1. Commit/replace active save according to platform-safe mechanism.
1. Update save metadata only after successful write.
Where atomic replace is unavailable, implement a recovery journal or previous-version backup supported by the platform.

## 11.3 Migration and validation

- Include schema version.
- Validate required fields, types, IDs, bounds, and asset references.
- Migrate known older schema versions stepwise.
- Unknown asset IDs should use safe fallback or skip with a recoverable warning.
- Invalid landmark duplication must be repaired or rejected safely.
- Never silently overwrite a valid save with an invalid import.
## 11.4 Platform adapters

Browser: persistent browser storage through supported Godot/browser APIs, plus user-initiated export/import files. Handle storage denial/quota and private browsing gracefully.

Switch: official save-data APIs and platform lifecycle behavior through authorized integration. Do not assume browser storage or file access APIs exist on Switch.

# 12. Input, Camera, and UI

Use action names independent of physical keys/buttons: `move_left`, `move_right`, `move_forward`, `move_back`, `interact`, `build`, `confirm`, `cancel`, `camera_orbit`, `camera_zoom`, `emote`, `photo_mode`.

Input manager maps devices to actions and provides prompt glyphs. UI navigation must be focusable and usable without mouse hover.

Camera controller exposes modes: follow, orbit, build, photo. Each mode has bounded sensitivity and collision handling. Settings are persisted in profile data.

# 13. Audio, Time, and Weather

- Audio buses: Master, Music, Ambience, SFX, Announcements.
- Country/district ambience is data-driven and crossfaded at district transitions.
- Time manager provides normalized day phase and events.
- Weather manager chooses permitted weather profiles by country/biome and updates environment, audio, and optional NPC reactions.
- Avoid expensive per-frame updates for distant chunks.
- Important announcement captions should use localization keys and timed subtitle events.
# 14. Photo Capture

Create a platform-neutral photo-mode state. Camera framing and album metadata are core game features. Actual image capture/export uses a platform adapter:

- Browser: use only supported browser/Godot capture pathways and communicate limitations.
- Switch: use official screenshot/capture APIs and platform policy.
Do not promise unrestricted filesystem export.

# 15. Multiplayer Readiness

Architect player input, avatar ownership, interaction context, and build commands to accept a player ID. For local co-op:

- Two player controllers and separate input maps.
- Shared world state and build command queue.
- Ownership/selection indicators.
- Conflict policy for simultaneous edits.
- Shared camera tracking both players with bounded framing.
- Host/local profile owns the save.
Online networking is out of launch scope unless separately approved.

# 16. Performance and Memory

Set budgets only after profiling on named target devices. Track:

- Frame time and frame pacing.
- CPU/GPU time.
- Draw calls and visible instances.
- Texture and mesh memory.
- Active NPC, animal, and vehicle counts.
- Chunk load/unload time.
- Save size and serialization time.
- Browser storage quota and memory.
Use LOD, instancing, batching, shared materials, texture atlases, object pooling, culling, and reduced distant simulation. Provide density/quality settings where practical.

# 17. Browser Build and Nintendo Switch Port Strategy

## Browser

- Validate desktop browser support and graphics drivers.
- Use Compatibility renderer and selected Web export settings.
- Test single-threaded export.
- Provide loading/error UI and persistence warnings.
- Keep platform calls behind adapters.
## Switch

- Native port is a separate engineering and certification workstream.
- Requires authorized Nintendo developer access, official SDK/docs, supported native porting approach, dev hardware, platform-specific input/save/lifecycle integration, and official packaging/signing/submission/approval.
- Final `.nsp` is produced only through authorized channels.
- Test handheld/docked modes, controller configurations, suspend/resume, save, memory, and performance.
- Do not claim a Switch build exists until built and tested in the authorized environment.
# 18. Testing Strategy

## Unit tests

- Asset ID lookup and catalog validation.
- Placement validators.
- Landmark uniqueness registry.
- Save serialization/deserialization.
- Save migration.
- Cosmetic slot compatibility.
- Route graph connectivity and legal turns.
## Integration tests

- Build/place/edit/save/reload.
- District copy/paste with roads and protected landmarks.
- Avatar customization/save/reload.
- Vehicle route and stop behavior.
- NPC schedule and activation tier transitions.
- Browser storage failure and recovery.
- Controller focus navigation.
## Performance tests

- Dense city with target NPC/traffic caps.
- Rural and natural districts.
- Long traversal with chunk streaming.
- Repeated world load/unload.
- Large player-built district and save serialization.
- Long session memory growth.
## Release QA

No critical save corruption, landmark duplication, core control blocker, or reproducible crash. Verify content counts and country appropriateness. Performance targets must be measured on declared hardware.

# 19. Development Order and Technical Risk Reduction

1. Validate Godot web export, renderer, input, and save persistence.
1. Prototype one streamed district and profile memory/stutter.
1. Implement stable IDs, content registry, and save schema before large content production.
1. Implement placement, validation, undo/redo, and landmark registry.
1. Implement avatar modularity and preset validation.
1. Add road graph, traffic, and public transport.
1. Add NPC/animal state machines and distance tiers.
1. Expand country worlds and content.
1. Implement local co-op.
10. Complete browser QA and authorized Switch port work.

High-risk prototypes: world streaming, save durability, district copy/paste, traffic routing, two-player camera/input, and Switch performance/port feasibility.

# 20. Engineering Definition of Done

- Systems use stable IDs and data-driven definitions.
- Platform-specific services are abstracted.
- Save/load and migrations are tested.
- Landmark uniqueness survives unloaded chunks, save/load, and copy/paste.
- World streaming meets measured memory and frame-time budgets.
- Building operations are reversible where specified.
- Avatar presets and cosmetics pass compatibility tests.
- NPC and traffic simulation scale by distance and density.
- Browser build passes declared compatibility tests.
- Switch deliverable is produced only through authorized Nintendo processes and passes platform QA.
21. Visual Quality and Rendering Optimization System

# 21.1 Objective and Visual Direction

Countryball World uses a Stylized High-Quality Low-Poly art direction: visually rich, cozy, warm, colorful, and polished, while keeping geometry, texture memory, draw calls, lighting cost, and simulation overhead under control.

The goal is not to maximize polygon count. Visual quality should come primarily from strong silhouettes, carefully authored modular details, efficient materials, selective surface maps, baked lighting, composition, and adaptive level of detail.

All visual systems must be designed for both the desktop browser build and the authorized Nintendo Switch target. Browser performance does not guarantee Switch performance; each target requires separate profiling and tuning.

# 21.2 Visual Quality Principles

- Prioritize silhouette, proportion, color harmony, material readability, and lighting over raw polygon count.
- Add geometry only where it changes silhouette, creates a meaningful close-up feature, or affects interaction.
- Use normal maps, roughness maps, trim sheets, decals, and texture atlases for surface detail where suitable.
- Reuse meshes, materials, shaders, and texture sets across compatible assets.
- Keep the cozy low-poly style consistent across countries while preserving country-specific architecture and environments.
- Avoid excessive realism, noisy textures, harsh contrast, and visually cluttered scenes.
- Keep important player, NPC, vehicle, landmark, and interaction silhouettes readable at gameplay distance.
# 21.3 Material and Texture Strategy

- Use a restrained PBR material workflow with simple, readable material response.
- Use normal maps selectively for stone, brick, wood grain, roof tiles, paving, and other surface details that do not need actual geometry.
- Use roughness variation to distinguish wood, glass, metal, stone, painted plaster, and water-facing surfaces.
- Use texture atlases to combine compatible surface textures and reduce material changes.
- Use trim sheets for reusable architectural details such as window frames, roof edges, facade bands, columns, and awnings.
- Use decals for road markings, shop signs, house numbers, selected stains, arrows, and small surface graphics.
- Avoid unique high-resolution textures for small or rarely visible props.
- Use mipmaps and appropriate texture filtering to reduce shimmering and improve distant texture stability.
- Keep texture resolution proportional to on-screen size and asset importance.
## Initial texture guidance

These are starting points for profiling, not fixed requirements:

- Small props and secondary assets: commonly 256–512 px texture sets where appropriate.
- Most ordinary buildings and medium props: commonly 512–1024 px.
- Hero buildings, landmarks, and close-up assets: selectively 1024–2048 px when justified.
- Avoid 4K textures unless a measured, specific need exists and the target memory budget supports them.
Texture dimensions, compression, color space, and import settings must be validated on each target platform.

# 21.4 Geometry and Modular Detail

- Use geometry for silhouette-defining features: roof profiles, balconies, overhangs, columns, window recesses, wheels, and distinctive architectural forms.
- Use material detail for fine surface texture that does not affect silhouette.
- Build modular kits for facades, roofs, windows, doors, balconies, signs, awnings, and corner pieces.
- Reuse modular components while combining them into meaningfully different building layouts.
- Avoid creating thousands of unique meshes for small decorative details.
- Use simplified collision geometry separate from visual geometry.
- Remove hidden, internal, or never-visible mesh faces where safe.
- Use mesh optimization and sensible vertex density; do not add polygons solely to make a model appear more detailed.
# 21.5 Lighting and Shadow Strategy

- Prefer baked lighting for static architectural and environmental lighting where the scene and platform workflow support it.
- Use ambient lighting and carefully authored environment settings to maintain a warm, readable look.
- Use selective real-time shadows for the player, nearby important characters, vehicles, and hero objects.
- Limit shadow distance, resolution, update frequency, and the number of shadow-casting dynamic lights.
- Use ambient occlusion selectively and profile its cost on the Compatibility renderer and target hardware.
- Use sky gradients, fog, and color grading carefully to create depth without relying on expensive effects.
- Use emissive materials for windows, signs, and decorative lights where a real dynamic light is unnecessary.
- Night scenes must remain readable and cozy without requiring large numbers of dynamic lights.
- Provide scalable shadow and effect quality settings where practical.
# 21.6 Water, Weather, and Environmental Effects

- Use lightweight water shaders with restrained wave motion, surface variation, and optional low-cost reflection treatment.
- Avoid expensive full-scene real-time reflections as a default.
- Use particle effects sparingly for rain, dust, leaves, and selected ambience.
- Scale particle density and effect distance by quality setting and platform capability.
- Use shader or material animation for small environmental motion where it is cheaper than many independently animated objects.
- Use impostors or simplified representations for distant foliage and environmental decoration.
- Ensure effects do not obscure interaction targets or reduce UI readability.
# 21.7 Vegetation and Repeated Props

- Use shared meshes and materials for repeated trees, shrubs, rocks, lamps, benches, and street furniture.
- Use GPU instancing or the most suitable Godot-supported batching/instancing approach for repeated static assets.
- Provide LOD variants for vegetation and repeated props.
- Use a limited number of leaf clusters with carefully designed silhouettes rather than excessive individual leaf geometry.
- Use distance-based animation: nearby foliage may animate fully; distant foliage may use simplified motion or remain static.
- Avoid excessive alpha overdraw from dense transparent foliage.
- Keep collision meshes simple and enable collision only where gameplay requires it.
# 21.8 Level of Detail (LOD) and Visibility

Every suitable asset must define a distance-based visual strategy:

- **LOD 0 — Near:** full approved visual model, close-up materials, and appropriate nearby animation.
- **LOD 1 — Mid:** reduced geometry, simplified materials, and fewer small details.
- **LOD 2 — Far:** simplified silhouette, low-cost materials, and minimal animation.
- **Culled / impostor:** use an impostor or omit rendering when an object is fully occluded or too small to contribute visibly.
LOD distances must be tuned per asset class, camera mode, screen size, and platform. Do not use one universal distance for every object. Use hysteresis or equivalent transition handling to prevent visible LOD flicker.

Use frustum and occlusion culling where supported and beneficial. Do not assume occlusion culling is always cheaper; profile it in representative scenes.

# 21.9 Instancing, Batching, and Draw-Call Control

- Repeated static props should use instancing or batching where supported by the selected renderer and asset setup.
- Share materials and texture atlases across compatible objects.
- Avoid unnecessary unique material instances.
- Combine static geometry selectively when it improves performance without harming streaming, visibility, or editing.
- Keep player-editable objects separable so building tools can select, move, and delete them.
- Profile draw calls and material changes in dense districts.
- Avoid combining the entire world into one mesh because this can undermine culling, streaming, and player editing.
# 21.10 Adaptive Visual Quality Profiles

Provide platform-appropriate quality profiles where practical:

- **High:** higher shadow quality/distance, richer nearby effects, and more detailed vegetation.
- **Balanced:** moderate shadows, effects, and vegetation density.
- **Performance:** reduced shadow distance/resolution, lower effect density, simplified distant assets, and reduced decorative animation.
Profiles must not change core gameplay behavior, landmark uniqueness, save data, or asset identity. Browser and Switch profiles may use different internal settings while preserving a consistent visual style.

# 21.11 Asset Authoring and Validation Rules

Every production asset should include:

- Stable asset ID and category.
- Approved visual style reference.
- Triangle/vertex budget appropriate to asset class, established through profiling.
- Material and texture budget.
- Collision complexity target.
- LOD or visibility strategy.
- Instancing eligibility.
- Animation and shadow requirements.
- Thumbnail and in-game scale reference.
Artists and developers must validate assets in a representative scene, not only in an isolated model viewer. Test close-up, normal gameplay distance, and far-distance appearance.

# 21.12 Performance Profiling Requirements

Profile representative scenes including:

- Dense city blocks with many buildings and street props.
- Vegetation-heavy tropical areas.
- Desert and rocky environments.
- Busy transport hubs with NPCs and vehicles.
- Night scenes with building and street lighting.
- Rain and other weather effects.
- Large player-built districts with many repeated objects.
Track at minimum:

- Frame time and frame pacing.
- CPU and GPU time where available.
- Draw calls and material changes.
- Visible mesh/instance counts.
- Texture and mesh memory.
- Shadow and effect cost.
- Chunk loading/unloading stutter.
- NPC and vehicle simulation cost.
Do not set final numeric asset budgets until representative target hardware has been profiled. Establish per-category budgets from measured results and keep them in an asset budget sheet.

# 21.13 Definition of Done

The visual optimization system is complete when:

- The game achieves the intended cozy, detailed low-poly look without relying on excessive geometry.
- Main assets use appropriate modular geometry and efficient material detail.
- Repeated objects use shared assets and instancing/batching where beneficial.
- Suitable assets have tested LOD or visibility strategies.
- Lighting, shadows, water, weather, and vegetation have scalable settings.
- Dense representative scenes meet measured performance and memory budgets on declared target hardware.
- Browser and authorized Switch targets have separate validated visual profiles.
- Visual quality remains consistent and recognizable across all three countries.
22. Updated Technical Acceptance Requirements

88. The art direction must target Stylized High-Quality Low-Poly, not unrestricted high-polygon realism.

89. Detail should preferentially come from silhouette design, modular geometry, efficient materials, normal/roughness maps, trim sheets, decals, and lighting.

90. Suitable assets must use LOD, impostors, or distance-based simplification.

91. Repeated static props and vegetation must use instancing or an equivalent efficient rendering approach where beneficial.

92. Texture resolution must be selected by asset importance and measured memory budgets; avoid unnecessary 4K textures.

93. Static lighting should be baked where appropriate; dynamic shadow-casting lights must be limited and profiled.

94. Water, weather, foliage, and particles must have scalable quality settings.

95. Final polygon, texture, draw-call, shadow, and memory budgets must be established through profiling on declared target hardware.

96. Browser and Nintendo Switch visual quality profiles must be validated independently.

97. All visual assets must be tested at close, gameplay, and distant viewing ranges.

23. World Scale, Proportion, and Measurement Standard

# 23.1 Objective

All assets must share a consistent world scale so buildings, Countryballs, animals, vehicles, roads, furniture, vegetation, and landmarks look believable relative to one another. A small building must not appear smaller than a traditional house merely because its model was authored at an inconsistent scale. A cat must never appear larger than a cow unless a clearly intentional fantasy effect is explicitly approved.

# 23.2 Canonical Unit

- Use **1 Godot world unit = 1 meter** as the project-wide authoring convention.
- Model assets at real-world or approved stylized reference dimensions before applying any artistic exaggeration.
- Keep node scale at `(1, 1, 1)` for production assets wherever possible; correct dimensions in the source mesh or import pipeline.
- Avoid per-instance arbitrary scaling as a substitute for correct asset authoring.
- Record intended dimensions and scale class in every asset catalog entry.
- Use consistent origin, pivot, ground contact, and forward-axis conventions.
# 23.3 Reference Scale Anchors

Create and maintain a shared scale-reference scene containing:

- A 1 m measurement marker.
- A 1.7 m and 1.8 m human-height reference mannequin used only as a measurement guide, not as a game character.
- A standard exterior door, approximately 2.0–2.1 m high.
- A standard road lane, approximately 3.0–3.5 m wide, adjusted for country/context.
- A standard sidewalk and curb reference.
- A typical passenger car, bus, train, and common furniture references.
- A player Countryball reference model.
- Cat, dog, cow, camel, horse, and other animal reference models.
- Low-rise, mid-rise, and high-rise building height markers.
The reference scene is an artist/developer validation tool and does not require human-shaped NPCs in the game.

# 23.4 Character and Animal Proportions

- Establish one canonical Countryball gameplay diameter and use it consistently for player and NPCs.
- Countryball accessories may extend the silhouette but must not silently change the base collision size.
- Animal scale must follow a documented species reference sheet.
- Cats and small animals must remain clearly smaller than cows, horses, and camels.
- Use species-specific shoulder height, body length, and overall bounding dimensions as the reference, then apply only a consistent approved stylization factor.
- Avoid scaling individual animals arbitrarily to fit a scene.
- Provide separate visual and collision dimensions where needed, but keep them proportionally aligned.
- Verify animals beside doors, benches, fences, Countryballs, and vehicles.
# 23.5 Building and Landmark Proportions

- Buildings must use consistent floor-to-floor heights, door/window proportions, roof heights, and footprint conventions within their architectural category.
- Traditional houses such as Joglo, Limasan, Rumah Gadang, Tongkonan, Malay houses, and Najdi houses must be based on appropriate architectural references.
- Do not shrink or enlarge a building simply to fit a scene without documenting the reason.
- A Joglo may be larger than a small shop or modest house when its reference footprint and architecture justify it; it must not become larger than a hotel or civic building by accidental import scale.
- Hotels, apartments, offices, schools, hospitals, malls, stations, and other large facilities must follow their building class and intended number of floors.
- National landmarks use dedicated reference dimensions and must be visually prominent without distorting surrounding scale.
- Scale differences between countries should reflect architecture and context, not inconsistent modeling conventions.
# 23.6 Vehicle and Infrastructure Scale

- Vehicle width, height, wheel diameter, road lane width, platform height, rail gauge, bus stop, parking bay, and tunnel clearance must be mutually compatible.
- Cars must fit lanes and parking spaces.
- Buses and emergency vehicles must fit their roads and turning radii.
- Trains must align with tracks and platforms.
- Bridges and tunnels must provide sufficient clearance for their intended vehicles.
- Use country-appropriate vehicle dimensions where meaningful, while maintaining a consistent shared scale.
# 23.7 Asset Metadata

Every production asset should include:

- `asset_id`
- `scale_class`
- `reference_dimensions_m` (width, height, depth or length)
- `bounding_box_m`
- `ground_contact` / pivot convention
- `approved_stylization_factor`
- `collision_dimensions`
- `compatible_environment_scale`
- `reference_source_or_design_note`
For animals, include species and key body measurements. For buildings, include footprint, eave/roof height, and floor count or height class. For vehicles, include overall dimensions and turning envelope where relevant.

# 23.8 Scale Validation

- Maintain a shared scale-reference test scene and an automated asset validation report.
- Place new assets next to reference objects before approval.
- Review assets in orthographic and gameplay camera views to detect misleading perspective.
- Test common pairings: cat beside cow; Countryball beside door and car; Joglo beside shop, hotel, and school; bus on road; train at platform; camel beside Countryball; landmark beside nearby buildings.
- Flag assets outside approved scale tolerances for review.
- Do not automatically resize an asset based only on its bounding box if the reference dimensions indicate that the difference is intentional.
- Keep visual scale and collision scale consistent enough to avoid objects appearing to pass through one another or blocking paths unexpectedly.
# 23.9 Camera and Perceived Scale

- Camera focal length, perspective, height, and zoom can make objects appear larger or smaller than their actual dimensions.
- Use consistent camera settings and validate key asset pairings from normal gameplay distance.
- Avoid extreme wide-angle distortion near buildings, animals, and vehicles.
- Provide a build camera that helps players judge footprint and height.
- Use subtle placement guides or measurement overlays where useful; do not clutter normal play.
# 23.10 Definition of Done

- A shared scale reference scene exists and is used by all asset creators.
- All production assets have scale metadata and approved reference dimensions.
- Countryballs, animals, buildings, vehicles, roads, and landmarks have consistent relative proportions.
- Automated checks flag out-of-range scale and transform values.
- Visual review confirms important pairings look correct in gameplay and build cameras.
- No accidental scale mismatch remains in release-critical assets.
24. Updated Technical Acceptance Requirements — Scale

98. The project uses 1 Godot world unit = 1 meter as its canonical scale convention.

99. All production assets must be authored and reviewed against shared scale references.

100. Player and NPC Countryballs must use a consistent base diameter and collision scale.

101. Animal sizes must follow species reference dimensions; cats and other small animals must remain smaller than cows, horses, and camels.

102. Building dimensions must follow documented architectural and building-class references; accidental import or node scaling is not acceptable.

103. Vehicle, road, rail, station, bridge, tunnel, and parking dimensions must be mutually compatible.

104. Every production asset must include scale metadata and reference dimensions.

105. Scale validation must cover common side-by-side comparisons and both normal gameplay and build-camera views.


Expansion Update — TDD v1.4

Update date: 30 December 2026

Scope decision: Palestine is a planned expansion country in Asia. The initial release remains Indonesia, Malaysia, and Saudi Arabia.

# 24. Palestine Expansion — Technical Integration

- Register Palestine with stable country_id `PS`, continent_id `AS`, release_channel `expansion`, and availability state `planned` until the expansion is shipped.
- Use a dedicated world scene and data bundle, for example `scenes/worlds/palestine/` and `data/countries/ps.json`. Keep Palestine assets under `assets/palestine/` with stable immutable asset IDs.
- The country definition should reference its own district IDs, building catalog, vehicle catalog, NPC preset pool, animal pool, ambient audio profile, localization keys, and unique landmark asset.
- Do not include Palestine in initial-release selectable-country counts or launch acceptance tests. Add separate expansion feature flags and content validation.
# 25. Palestine Landmark and Save Validation

- Use a stable landmark asset ID such as `ps_dome_of_the_rock` only after the provisional landmark selection is approved.
- Register the landmark in the persistent per-world landmark registry. Enforce one instance across loaded and unloaded chunks, district copy/paste, save/load, and migration.
- Mark the landmark as protected and non-duplicable. Apply the dedicated respectful interaction/placement policy rather than ordinary free placement.
- Keep the landmark asset and its reference metadata versioned. Do not silently replace the approved landmark identity in a later content update.
# 26. Expansion Availability and Travel

- The global country registry must support country availability states such as `launch`, `planned`, `available`, and `disabled`.
- For `planned`, render the country card and preview but reject world entry and travel requests with a clear unavailable state.
- For `available`, route through the normal travel state machine: validate destination, commit origin save, preload destination data, show transition, load destination world, restore co-op party state, and recover safely if loading fails.
- Keep the Palestine content bundle independently loadable so the three launch worlds do not need to load its assets or scenes.
# 27. Expansion QA

- Validate country identity, flag, district data, architecture, scale, landmark uniqueness, NPC/animal/transport pools, audio, localization, save migration, travel transitions, and performance.
- Require cultural and architectural review of the landmark and representative environment assets before release.
- Profile the expansion independently on browser and the authorized Switch target; do not infer performance from another country's world.

Content Architecture Update — TDD v1.6

Update date: 30 December 2026

Design decision: each playable country receives one unique signature landmark; suitable non-landmark assets and technical systems may be reused through a shared catalog.

# Landmark Registry and Validation

- Create a data-driven LandmarkRegistry keyed by immutable country_id and landmark_id. Each playable country definition must resolve to exactly one approved signature landmark record.
- Suggested record fields: country_id, landmark_id, asset_id, scene_id, approval_status, cultural_review_status, uniqueness_scope, protected, placement_policy, reference_dimensions, and version.
- Enforce one landmark instance per country world at the data/save layer, not only by checking currently loaded scene nodes.
- Exclude landmark assets from generic duplication, district copy/paste, bulk placement, and cross-country asset compatibility.
- Allow multi-part landmark assemblies under one parent landmark record and one persistent uniqueness key.
- Use shared technical resources where suitable, but keep each landmark's defining mesh/scene, textures, silhouette, and context country-specific.
- For proposed expansion landmarks, use `proposed` status until references and cultural/architectural review are approved. Do not expose proposed landmarks as final production content.
# Shared Asset Catalog and Reuse Architecture

- Build a shared reusable asset library for common, non-identity-defining content: road segments, sidewalks, curbs, traffic lights, generic street furniture, benches, lamps, bins, utility poles, generic signs, modular windows/doors where architecturally suitable, vegetation families, rocks, terrain materials, water systems, vehicle base systems, audio tools, shaders, and UI components.
- Reusable assets may be shared directly when they are genuinely common and geographically plausible. Otherwise create country-specific variants using distinct geometry, proportions, materials, signs, textures, and details.
- Use modular architecture kits for reusable technical parts, not to erase local identity. Country-specific façades, rooflines, entrances, ornament, colors, street layouts, and proportions must remain authentic.
- Vehicles can share rigging, control code, wheel systems, animation, and LOD methods; visible vehicle models, liveries, signage, and route behavior should reflect the country when relevant.
- Vegetation and animals may be shared only when the species naturally occur in the relevant country or region. Do not distribute every country's species indiscriminately.
- NPC behavior, schedule systems, traffic logic, building interaction points, save systems, and world managers should be reusable systems. Country-specific data, dialogue, outfits, activities, and audio remain configurable.
- Shared assets should be referenced by stable asset IDs from a central catalog. Country data lists compatible assets; avoid unnecessary duplicate copies in country folders.
- Use variants instead of duplicated meshes where a controlled material or accessory change is enough. Do not count simple recolors as distinct country-specific hero buildings or signature landmarks.
- Suggested catalog organization: `assets/shared/` for common reusable assets; `assets/countries/<country_id>/` for country-specific assets; `assets/landmarks/<country_id>/` for unique signature landmarks.
- Country definitions should reference compatible shared asset IDs and country-specific asset IDs. Do not physically duplicate shared source assets into every country pack.
- Add compatibility metadata such as region/species applicability, architectural style, country allowlist, material variant set, and performance class.
- Automated validation should detect missing references, incompatible country assignments, accidental duplicate landmark IDs, and unapproved cross-country landmark reuse.


## Revision v1.6 — Country roster update
Two previously planned country entries have been removed from the expansion roster. The country system remains data-driven; no country-specific technical implementation is added for either country.

# TDD v1.7 — Implementation in Godot 3.5.1

Update date: 31 December 2026. This part describes what exists in `CountryballWorld_Switch`. Where it differs from a suggestion above, this part is newer.

# 27A.1 Constraints of the Console Build

- Release template without debugger: a script error can end the program. Every test therefore counts script errors as failures.
- No threads, no `NAN`/`is_nan` (the compiler of the console build mishandles them; compare against `INF`), no lambdas, no static variables. Shared state lives in the autoload `St`, callbacks in the class `Cb`, small helpers in `U`.
- `AS_CONSOLE=1` makes the PC editor behave like the console (button labels, no mouse, no search field).

# 27A.2 Structure

| Folder | Holds |
| --- | --- |
| `scripts/core` | input, camera, JSON, language, files, the step-by-step loader |
| `scripts/country` | `country_world.gd` (opens one world step by step), guide, country list |
| `scripts/building` | catalog, placed objects, chunks, districts, zones, inventory |
| `scripts/character`, `scripts/npc`, `scripts/animal` | balls, outfits, residents, navigation grid, animals |
| `scripts/transportation` | roads, traffic, rails, trains, level crossings, harbour, scenic routes |
| `scripts/environment` | terrain, sea, meadow, sky, daylight, quality levels |
| `scripts/food` | menus, carrying and eating, kitchen |
| `scripts/ui` | all screens, quick slots, bag, touch layout, lesson |
| `data` | everything about countries, buildings, models, food and language as JSON |
| `tools` | Python generators of the data, icons and sounds |
| `tests` | scenes that test the running game |

# 27A.3 Data-Driven Countries

A country is one file in `data/countries` that points to its catalog, starter town, residents, transport, animals and living data. The generators in `tools/world` write them; adding a country adds no script. Models of the new countries are lists of simple solids in `data/models/*.json`, drawn by `drawn_models.gd` and stored as finished meshes in `assets/baked`.

# 27A.4 Rendering

- `world.shader`: vertex colours, painted grain, rim light, wind, glass, lamps; one material for nearly everything, so chunks merge into few draw calls.
- `ground.shader`, `meadow.shader`, `sea.shader`, `water.shader`, `sky.shader`: the landscape. The sea uses summed waves and a baked depth map instead of `DEPTH_TEXTURE`, which GLES2 on some targets lacks.
- `finish.gd` sets the three quality levels: grain, meadow density, waves, shadow size, view distance.
- `object_chunks.gd` merges placed objects per chunk; near objects stay separate for interaction.
- Signs, lamps and windows shine through unshaded vertex colours and light pools; there is one real light.
- Ideas for grass and water came from three MIT-licensed repositories and were written anew; a GPL-3.0 repository was looked at and not used. See `docs/CREDITS.md`.

# 27A.5 Inventory and Food

- `inventory.gd`: nine slots of `{id, color}` per country and player, stored in the settings under `hotbar_<ID>` and `hotbar2_<ID>`. Ids are stable: a catalog id, `food:<dish>` or `tool:<name>`. Unknown ids are dropped on loading.
- `data/food/menus.json`: dishes (name, description, ingredients, drink) and a menu per country.
- Pictures: one sheet per country and one for food (`assets/icons/sheets`), made by `tests/icons.tscn` and `tools/pack_icons.py`.
- Blocks are ordinary placed objects with `stack: true`; `world_objects.gd` keeps their height and allows a neighbour one metre higher. They have a limit of their own.
- `food_hands.gd` belongs to one player; `npc_brain.gd` shows the same dish models for residents near the camera only.

# 27A.6 Input

`game_input.gd` is the only place that knows devices. It maps actions for the first and second player, follows printed labels on Nintendo controllers, applies the player's own keys (`own_keys`, `own_pads`) and writes the hints. `touch_pad.gd` presses the same actions, so gameplay code does not know about touch.

# 27A.7 Transport

Rails are a graph built from placed tracks. A line runs between its outermost stations. `level_crossing.gd` closes a crossing by the time the train needs to reach it, and traffic treats a closed crossing as a red light. Boats and aeroplanes follow routes from the country file; cruise ship and aeroplane end in `Countries.travel()`, which saves first.

# 27A.8 Tests

| Scene | Checks |
| --- | --- |
| `test_runner` (core, living) | building, saving, landmark, residents, traffic, events, scenery |
| `inventory` | blocks, slots, bag, cooking, eating, sharing, two players, remapping, touch, lesson |
| `transport` | trains, crossings, boats, ship, aeroplane |
| `play`, `extras`, `globe`, `travel` | whole sessions with controller input |
| `icons`, `bake`, `previews` | produce pictures and meshes, and fail when something is missing |

Run a scene with `godot --path . res://tests/<name>.tscn -- <country id>`.

# 27A.9 Distribution Note

This edition is a private, non-commercial build that a parent makes for their own child's own console. It is not a commercial release and is not sold or published. The rules for a commercial release in this document (authorized SDK, signing, submission) are unchanged and still have to be met before anything is distributed.

## Revision v1.7

Engine changed from Godot 4.x to 3.5.1 throughout; implementation of 25 countries, transport, improved graphics, food, inventory, controls and tests described.
