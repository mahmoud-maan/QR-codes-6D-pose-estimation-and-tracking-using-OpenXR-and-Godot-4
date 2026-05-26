# 6D Pose Estimation of QR Codes using Godot 4 and OpenXR

**6D pose estimation** (3D position + 3D orientation) of QR codes on **Meta Quest 3**, built with **Godot 4** and **OpenXR**. When the headset camera sees a QR code in passthrough, the app overlays RGB coordinate axes at the marker’s pose and shows live world-space coordinates.

## Demo

<video src="https://github.com/user-attachments/assets/c752a0e0-69ee-4ac7-8f5d-874ad3eee9e4" controls width="720">
  <a href="https://github.com/user-attachments/assets/c752a0e0-69ee-4ac7-8f5d-874ad3eee9e4"></a>
</video>



## How it works

Detection and tracking happen **outside Godot**. The Quest runtime reads the passthrough camera, finds QR codes, and estimates their 6D pose. Godot only listens for those trackers and draws the visualization.

```
Physical QR code
      │
      ▼
Quest 3 camera + OpenXR marker tracking  →  6D pose (position + rotation)
      │
      ▼
Godot XRServer  →  OpenXRMarkerTracker
      │
      ▼
SpatialEntitiesManager  →  XRAnchor3D + coordinate axes overlay
```

### Step by step

1. **Detection (OpenXR / Quest)** — The headset camera captures the scene. Meta’s built-in marker tracking detects QR patterns and decodes them. OpenXR exposes each marker as an `OpenXRMarkerTracker` with a name, pose, and optional payload string.

2. **Bridge (Godot `XRServer`)** — Godot receives tracker updates through `XRServer`. When a new marker appears, it emits `tracker_added`; when it leaves the view, `tracker_removed`.

3. **Visualization (`SpatialEntitiesManager`)** — The manager listens to those signals, filters for QR markers (`OpenXRMarkerTracker`), and for each one:
   - Creates an `XRAnchor3D` linked to the tracker name
   - Instantiates `coordinate_display.tscn` (RGB axes + live X/Y/Z labels)
   - Removes the anchor when the marker is lost

4. **Per-frame updates** — `XRAnchor3D` follows the tracker pose automatically. `coordinate_display.gd` reads `global_position` each frame and updates the labels. No manual pose math is needed in application code.

Multiple QR codes are supported: each detected marker gets its own anchor and axis overlay.

## Requirements

- **Meta Quest 3** (or another OpenXR headset with marker tracking)
- **Godot 4.6+** with OpenXR
- **Passthrough** enabled on the headset
- **Developer mode** for running exported builds

Key OpenXR settings in `project.godot`:

```ini
openxr/enabled=true
openxr/environment_blend_mode=2                          # passthrough
openxr/extensions/spatial_entity/enable_marker_tracking=true
openxr/extensions/spatial_entity/enable_builtin_marker_tracking=true
openxr/extensions/meta/passthrough=true
```

## Getting started

1. Clone the repository and open it in Godot 4.
2. Connect your Quest 3 via USB or Wi‑Fi debugging.
3. Export to Android (preset included) or run from the editor with the headset connected.
4. Point the headset at a printed or on-screen QR code.
5. RGB axes appear at the marker’s 6D pose and follow it as you move.

## Limitations

This demo reflects what the **OpenXR marker tracker** provides on Quest 3, not a limitation of the Godot visualization layer.

- **Pose updates are slow.** Tracking does not feel real-time. Pose data likely arrives at a lower frequency than the render frame rate, so the overlay can lag behind fast motion. This tracker is **not suitable for rapidly fast moving objects** or applications that need tight, low-latency 6D tracking.

- **Lighting matters.** Detection and pose estimation work best in **well-lit environments**. Dim or uneven lighting reduces reliability.

- **Marker size and distance.** QR codes should be **relatively large** and held **close to the headset**. Small or distant codes are harder to detect and track stably.

## Project layout

| File | Role |
|------|------|
| `main.tscn` / `main.gd` | XR setup: initialize OpenXR and enable the HMD viewport |
| `spatial_entities_manager.gd` | Creates/removes `XRAnchor3D` nodes for each QR marker |
| `coordinate_display.tscn` / `.gd` | RGB axis gizmo and live coordinate labels |
| `openxr_action_map.tres` | OpenXR input bindings |
| `addons/godotopenxrvendors/` | OpenXR vendor plugin (Meta Quest support). This will be gitingnored.|

## What I learned

- **6D pose comes from the runtime, not from custom CV in Godot.** On Quest 3, QR detection and pose estimation are handled by OpenXR’s spatial entity / marker tracking extensions. The game engine’s job is to subscribe to trackers and visualize them.

- **`XRAnchor3D` is the right node for spatial markers.** Linking `tracker` to an `OpenXRMarkerTracker` name gives automatic pose updates every frame without writing update logic.

- **Dynamic vs static tracking.** QR codes appear and disappear, so nodes must be created at runtime via `tracker_added` / `tracker_removed` signals, not pre-placed in the scene like controllers or hands.

- **Passthrough is required for real-world markers.** Marker tracking uses the passthrough camera feed; blend mode and Meta passthrough extensions must be enabled in project settings.


## Resources

- [Godot XR documentation](https://docs.godotengine.org/en/stable/tutorials/xr/index.html)
- [OpenXR specification](https://www.khronos.org/openxr/)
- [Godot OpenXR Vendors plugin](https://github.com/GodotVR/godot_openxr_vendors)

## What could this be used for?

This project is a starting point, not a production app. With stable, static QR markers in good lighting, the same approach could support:

- **MR prototyping** — anchor virtual objects to real-world markers in passthrough
- **Spatial calibration** — visualize marker pose while setting up an AR/MR scene
- **Indoor wayfinding** — place printed codes at fixed locations to trigger contextual overlays
- **Robotics calibration** — use QR markers as known reference frames to align robot, camera, or end-effector coordinates with the physical workspace (within the tracker’s accuracy limits)


---

