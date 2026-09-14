class_name SeedriftInteractable
extends Node3D

@export var interaction_id: StringName = &"interactable"
@export var prompt := "Interact"
@export var interaction_range := 3.0

func get_interaction_prompt() -> String:
    return prompt

func can_interact(actor: Node) -> bool:
    return is_instance_valid(actor) and global_position.distance_to(actor.global_position) <= interaction_range

func interact(actor: Node) -> void:
    pass
