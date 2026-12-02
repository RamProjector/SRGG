# 41. Embodied First-Person Camera, Body Representation, and Explorer Presence

**Status:** Research synthesis and source-level architecture review. This is not an implementation or a camera decision approved as final canon.
**Inspected runtime:** `main` on 2026-11-12; Godot 4.3 Compatibility renderer.
**Purpose:** Decide how Seedrift should represent the Warden's viewpoint and body without sacrificing comfort, readability, or the existing movement/camera contracts.

## 1. Executive recommendation

Evaluate an **embodied eye-level first-person system with an optional bodycam presentation profile**. Do not make permanent fisheye/bodycam distortion the default camera, and do not settle for disconnected floating hands.

The recommended experience is:
- camera anchored near the Warden's eye position;
- a consistent body representation visible when looking down;
- first-person arms/hands that remain anatomically connected to the same character rig;
- legs/boots visible where camera geometry permits;
- movement and interaction animations that agree with the actual controller state;
- camera motion restrained and independently configurable;
- bodycam effects used as an optional recording/equipment mode, not as the definition of first-person embodiment;
- third-person inspection retained as an accessibility, traversal and visual-review option.

This is a design hypothesis. Most embodiment studies are VR studies; their findings inform visual-motor consistency but do not prove that a full-body mesh improves every conventional monitor-based game.

## 2. Three approaches are not interchangeable

| Approach | Camera model | Strength | Main weakness |
|---|---|---|---|
| Bodycam aesthetic | Camera behaves like a recording device; lens effects and motion are stylistic | Distinct documentary / expedition identity | Distortion and shake can reduce readability and comfort |
| Conventional FPS | Eye-level view, usually hands/weapon only | Clear aiming and interaction | Can feel like a floating camera; legs/body may be absent |
| Embodied first person | Eye-level view plus coherent full-body representation and synchronized animation | Stronger physical continuity and environmental interaction | More rigging, clipping, IK, animation and visibility complexity |

A bodycam is a presentation style, not a substitute for a body rig. A body-aware first-person camera can be clean and stable; it does not need a fisheye lens.

## 3. Research findings and limits

### 3.1 Embodiment has multiple components

Avatar embodiment research commonly distinguishes:
- **agency:** the sense that the avatar's actions are controlled by the player;
- **body ownership:** the sense that the represented body is one's own;
- **self-location:** the sense of being located where the avatar is represented.

Gonzalez-Franco and Peck (2018) review embodiment measurement and emphasize that these are related but distinct constructs. DOI: https://doi.org/10.3389/frobt.2018.00074

Kim et al. (2020) compared human and point-light avatar representations and synchronous/asynchronous movement in three studies. Their results show that representation and motion synchrony can influence ownership and self-location, while agency can remain high across conditions. This argues against treating a detailed body mesh as the only route to agency. DOI: https://doi.org/10.2196/21879

A 24-participant VR study (2022) found that motion synchrony increased agency and body ownership; appearance similarity also affected some outcomes. These are controlled VR findings, not a direct FPS camera A/B test. https://pmc.ncbi.nlm.nih.gov/articles/PMC9682455/

A 2024 study combining full-body motion capture and an immersive third-person game found relationships between motor control, prospective agency, self/other identification and self-location. It supports consistent action feedback, but it does not establish that a first-person body must always be visible. https://pmc.ncbi.nlm.nih.gov/articles/PMC11208493/

### 3.2 Visuomotor coherence is the strongest transferable principle

The safest design inference is not "show more body parts at all costs." It is:
- visible movement should correspond to player input and actual locomotion state;
- foot placement should agree with slopes and contact;
- hand reach should agree with interaction targets;
- body pose should not contradict collision or movement;
- camera motion should not imply movement the body did not perform.

A body that slides, floats, penetrates terrain, or animates asynchronously can undermine the intended embodiment.

### 3.3 Camera comfort

A game camera should preserve visual control and avoid unnecessary motion. Bodycam distortion, camera shake, head bob and acceleration effects should be independently adjustable. Avoid using strong camera motion to communicate every footstep; convey weight through sound, animation, suit movement, particles and restrained camera response.

For Seedrift's long-form exploration loop, stable observation and scanning are more important than reproducing violent handheld footage.

## 4. Source inspection: current Seedrift player implementation

Inspected on `main`:
- `scripts/player/camera_rig.gd`
- `scripts/player/player_visual.gd`
- `scripts/player/player_controller.gd`
- `docs/SEEDRIFT_MASTER_PLAN.md`

Observed facts:
1. `SeedriftCameraRig` already owns first-person/third-person camera switching and shared yaw/pitch input. Third person uses a `SpringArm3D`; first person is a separate `Camera3D`.
2. `SeedriftPlayer` is a `CharacterBody3D` and owns movement, gravity, jump, sprint, wrapping, recovery and animation-state updates.
3. `SeedriftPlayerVisual` currently assembles low-poly suit geometry using native primitive meshes. It includes torso, chest plate, shoulder pieces, arms, legs, visor and backpack.
4. The inspected visual script animates a small torso breathing offset and visor rotation. It does not demonstrate a production skeletal rig, authored locomotion animation set, hand IK, foot IK or a complete animated body.
5. The current camera script sets camera current flags and pitch/yaw; it does not itself implement body-aware visibility layers, eye-anchor offsets, camera collision, camera comfort settings or a bodycam mode.
6. The master plan describes player visual scripts as presentation-only and requires gameplay bodies/collisions and node contracts to remain stable.

**Conclusion:** Seedrift already has a first-/third-person camera switch and a procedural explorer visual, but the inspected source does not justify describing it as a finished full-body first-person system. This document does not change that status.

## 5. Recommended camera/body architecture

Keep the existing `CharacterBody3D` as the authoritative gameplay actor. Build presentation around it; do not replace movement physics with a camera-driven body.

### 5.1 Proposed hierarchy (conceptual)

```text
Player (CharacterBody3D)              authoritative movement/collision
├── CameraRig (Node3D)                 yaw/pitch and camera profiles
│   ├── EyeAnchor (Node3D)             stable head/eye reference
│   │   └── FirstPersonCamera
│   └── SpringArm3D
│       └── ThirdPersonCamera
├── PlayerVisual (Node3D)              presentation only
│   └── Skeleton3D                     future shared character rig
│       ├── head / neck
│       ├── torso / pelvis
│       ├── arms / hands
│       └── legs / feet
├── AnimationTree / AnimationPlayer   locomotion and interaction pose
└── InteractionTargets                existing scan/interact contracts
```

This is a target architecture, not a claim about current scene node paths. Inspect the actual player scene before editing any node references.

### 5.2 First-person rendering rules

- Use one authoritative skeleton for first- and third-person representations wherever practical.
- Hide or selectively render head/visor geometry that intersects the first-person near plane; do not delete the head from the character model.
- Prefer per-mesh visibility layers or a deliberate first-person visual proxy only if the renderer and shadow behavior are verified.
- Avoid duplicate independently animated arms that visibly diverge from the third-person body.
- Keep hands out of the camera near plane and test extreme pitch/yaw angles.
- Ensure shadows/reflections do not accidentally reveal hidden geometry incorrectly.
- Treat reflective surfaces as a separate rendering validation problem; do not promise perfect full-body reflections under the current Compatibility renderer.

### 5.3 Animation and IK

Recommended order:
1. establish a stable skeleton and bind pose;
2. idle, walk, sprint, stop, turn and jump;
3. first-person hand reach / scan / sample collection;
4. terrain-aware foot placement;
5. crouch, crawl, climb or swim only when gameplay supports those states;
6. optional physical reactions and secondary suit motion.

Foot IK should use the actual surface normal and collision ground contact. Because the playable surface is spherical and cyclic, do not assume a globally fixed world-up vector for future full-planet traversal. Derive the local up direction from the authoritative planetary/world frame. Test seam crossings and steep slopes before adding more elaborate IK.

Do not run expensive IK for distant or invisible characters. Use simplified animation tiers and update rates after profiling.

### 5.4 Camera profiles

| Profile | Behavior | Default |
|---|---|---|
| Exploration | Stable eye-level, subtle movement response | Yes |
| Bodycam recording | Optional lens/vignette/recording UI and restrained handheld response | No |
| Observation / scan | Stabilized view, reduced sway, readable reticle | Contextual |
| Third-person inspection | Existing spring-arm camera | User-toggle |
| Accessibility | Reduced motion, adjustable FOV, head bob/shake toggles | Always available |

Camera profile settings must not alter gameplay ray origin unexpectedly. Scan targeting should use a clearly defined camera/eye ray and preserve the dedicated scan collision mask.

## 6. Kharon-specific opportunities

The Warden is an explorer and field scientist, not a soldier. The camera should emphasize:
- looking down to inspect suit, samples, boots and nearby organisms;
- hands approaching biological specimens without making every scan a combat-style weapon animation;
- visible suit lights adapting to Kharon's bright/dim pulse without replacing the world's bioluminescent lighting;
- body posture and hand behavior during careful sampling;
- visibility limits in fog, water, caves and dense bioluminescent fields;
- the feeling of being physically small beside large organisms and Relay structures.

A bodycam profile can be diegetically justified as a Warden recording instrument. It should not imply that the player's eyes literally have a fisheye lens.

## 7. Performance and validation plan

The full-body system should be introduced only after the relevant stability gate and a source-level scene audit. Measure, do not assume.

### Test matrix

- Looking straight ahead, straight down, maximum up/down pitch and rapid yaw.
- Idle, walk, sprint, stop, jump, land and fall recovery.
- Uneven terrain, slope transitions, clipmap rebuild and cyclic seam.
- Scan target visibility and ray alignment while body parts occlude the view.
- Sample collection, hand reach and return to locomotion.
- First-person/third-person toggling without transform or animation discontinuity.
- Head/visor hidden correctly in first person but present in third person.
- Shadows and reflective surfaces do not expose missing/duplicated body parts.
- Low-end integrated GPU and Compatibility renderer profile.
- Reduced-motion settings and extended exploration session.

### Metrics

Record frame p50/p95/p99, animation update cost, visible skinned-mesh count, IK update time, draw calls, shadow cost, camera transition discontinuity, scan hit rate and clipping defects. Compare the current procedural visual baseline to each incremental rig milestone.

### Acceptance gates

- No changes to player collision, spawn, fall recovery, scan target layers or save identity.
- First-person and third-person modes use the same authoritative movement transform.
- No visible floating feet, disconnected hands, head interior, or persistent camera/body mismatch in the test matrix.
- Camera comfort options work and persist.
- No performance budget regression on the existing audit hardware.
- The manual debug audit remains green; a visual review is required because headless assertions cannot judge clipping or embodiment.

## 8. Decision record

**Recommended direction:** embodied eye-level first person, optional diegetic bodycam profile, and retained third-person inspection.

**Not approved:** mandatory fisheye distortion, heavy camera shake, camera-driven physics, or a separate disconnected body that can diverge from the gameplay actor.

**Unresolved:** final first-person body visibility strategy, actual rig/animation asset choice, reflective-surface quality under Compatibility, and whether the bodycam is an in-world recording tool or merely an accessibility/presentation option.

## 9. References

1. Gonzalez-Franco, M. & Peck, T. C. (2018). *Avatar Embodiment. Towards a Standardized Questionnaire.* Frontiers in Robotics and AI 5:74. https://doi.org/10.3389/frobt.2018.00074
2. Kim, K. et al. (2020). *Controlling the Sense of Embodiment for Virtual Avatar Applications: Methods and Empirical Study.* JMIR Serious Games 8(3):e21879. https://doi.org/10.2196/21879
3. *Impact of Personalized Avatars and Motion Synchrony on Embodiment and Users' Subjective Experience: Empirical Study* (2022). https://pmc.ncbi.nlm.nih.gov/articles/PMC9682455/
4. *Predicting the bodily self in space and time* (2024). https://pmc.ncbi.nlm.nih.gov/articles/PMC11208493/
5. Godot 4.3 release notes — SkeletonModifier3D and skeletal animation import improvements. https://godotengine.org/releases/4.3/
6. Godot 4.3 3D performance guidance — animation/skinning and large-world streaming considerations. https://docs.godotengine.org/en/4.3/tutorials/performance/optimizing_3d_performance.html
7. Godot 4.3 feature list — cameras, physics bodies, rendering and compatibility features. https://docs.godotengine.org/en/4.3/about/list_of_features.html

## 10. Evidence boundary

The cited embodiment literature is predominantly VR research. It supports testing visuomotor synchrony and representation consistency; it does not prove a universal preference for full-body FPS. The current Seedrift source inspection confirms a camera toggle and procedural body assembly, not a completed skeletal full-body controller. All architecture and camera recommendations above are proposals pending a playable prototype and measured comparison.
