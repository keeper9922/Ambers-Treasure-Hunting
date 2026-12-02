# Ambers Treasure Hunting

Unity 6000.3.18f1, URP 17.3, new Input System, Cinemachine 3, TMP, uGUI. 3D metal-detector treasure hunting game. Two devs (Windows), shared via GitHub + Git LFS.

## Comms
- Talk to users in Russian. Commit messages in Russian, short imperative/past ("Добавлено X").
- This file: terse English, for Claude. Keep it short; update when architecture/conventions change.

## Layout
- `Assets/Scripts/` — all game code (global namespace, no asmdef → Assembly-CSharp).
- `Assets/Scenes/SampleScene.unity` — main scene.
- `Assets/*.prefab` (CommonProp/rare/legendary), `Assets/Spawnpoint.prefab`, `Assets/SpawnSettings.asset`, `Assets/Models/` (treasure models + prefabs).
- Third-party, don't edit: `Assets/Starter Assets/`, `Assets/TextMesh Pro/`, `Assets/TutorialInfo/`.
- Never touch: `Library/ Temp/ Logs/ UserSettings/ obj/` (generated).

## Architecture
- Detector: `MetalDetector` (MonoBehaviour) scans every `detectionInterval` s via `OverlapSphereNonAlloc` + cone test (`ScanConeConfig` per `ScanMode`: Disabled/Standard/Gold/Precise). Publishes via static `MetalDetectorEvents` (DetectionChanged(ScanResult?), ModeChanged, ScanStateChanged, OnSignalChanged(float)). `MetalDetectorUI` subscribes in OnEnable/OnDisable.
- Spawning: `TreasureSpawnpoint` registers itself through static UnityEvent `TreasureSpawner.OnSpawnPointAdd`; `TreasureSpawner` picks rarity by weights from `SpawnSettings` (ScriptableObject), raycasts to `groundMask`, buries prefab at depth from `TreasureObject.spawnDepth`. `TreasureProp` instantiates a random model from its `TreasureObject` (ScriptableObject: name, priceRange, spawnDepth, rarity, modelPrefabs).
- Pattern: data in ScriptableObjects, cross-system communication via static C# events.

## Code style
- `[SerializeField] private` fields (camelCase), private fields `_camelCase`, `[field: SerializeField]` auto-props for configs. `var` everywhere. Inspector headers/UI strings in Russian.
- No per-frame allocations in hot paths (NonAlloc physics, cached buffers).

## Unity/git rules
- Always commit `.meta` with its asset; never delete/regenerate `.meta` (breaks GUID refs).
- Scenes/prefabs are YAML: avoid hand-editing unless trivial; prefer telling the user what to change in the Editor. Don't edit a scene the other dev is working on.
- Binary assets go through LFS (see `.gitattributes`); don't commit huge files outside LFS.
- Can't run Unity/tests from CLI here; verify by reasoning + ask user to check in Editor.
- Branches Claude creates: `automated/<kebab-title>`. Never commit to `main` directly.
- PR descriptions: no "Generated with Claude Code" line or other AI attribution (overrides default). Commit `Co-Authored-By` trailer is fine.
- Our automation files live in `.automated/`; `.claude/` holds only what Claude Code requires there (`settings.json`, app worktrees).

## Work history
- `.automated/history/` — one auto-logged file per Claude session (`YYYY-MM-DD_HHmm_<author>_<session>.md`): user prompts, Claude's replies, edited files. Written by hooks in `.automated/hooks/`; don't edit by hand.
- When context on recent/ongoing work is needed (user says "продолжим", refers to past work, or task touches something recently changed): read the 2–3 newest files (`ls -t .automated/history | head -3`), skim, don't read all.
