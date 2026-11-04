# Seedrift Evidence Note — 2026-11-04

## Decision

The highest-impact current issue is the `physics_worst_budget` failure and repeated dummy-renderer `mesh_get_surface_count` warnings during terrain movement. Seedrift's planetary clipmap was rebuilding all three rings and replacing them in one update. The focused correction is a staggered clipmap update: one ring is generated and swapped per idle frame while the previous ring remains active until its replacement is ready.

## Evidence

1. Godot's official processing guidance distinguishes `_physics_process()` as fixed-rate work for physics interactions and `_process()` as variable-rate idle work. Terrain mesh generation is not physics integration and should not be coupled to the fixed-step path.
   Source: https://docs.godotengine.org/en/stable/tutorials/scripting/idle_and_physics_processing.html

2. NVIDIA's GPU Gems geometry-clipmap chapter describes clipmaps as nested regular grids that are incrementally shifted as the viewer moves. It specifically notes that only a small region normally needs updating and that coarse levels update less frequently. Replacing every terrain ring at once is contrary to that incremental-update pattern.
   Source: https://developer.nvidia.com/gpugems/gpugems2/part-i-geometric-complexity/chapter-2-terrain-rendering-using-gpu-based-geometry

3. Godot's ArrayMesh documentation defines procedural mesh surfaces as finalized arrays and supports explicit surface construction. Seedrift continues to build valid ArrayMesh surfaces, but now schedules their ring swaps across idle frames instead of doing all replacements in one burst.
   Source: https://docs.godotengine.org/en/stable/classes/class_arraymesh.html

4. Godot's Node documentation states that `queue_free()` defers node deletion and that physics processing is fixed-rate. Seedrift keeps the previous ring alive until the replacement is attached, then queues the old ring for deletion, reducing the chance that physics/render synchronization observes a half-destroyed terrain node.
   Source: https://docs.godotengine.org/en/stable/classes/class_node.html

## Scope and limitation

This is a CPU-side adaptation of the geometry-clipmap principle for the current Godot Compatibility renderer. It is not yet a GPU vertex-texture clipmap. The next audit must confirm whether staggered replacement lowers the worst physics sample and reduces null-mesh warnings before adding more terrain detail.
