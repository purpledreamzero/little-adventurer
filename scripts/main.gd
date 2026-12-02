extends Node2D

@onready var player: CharacterBody2D = $Player
@onready var completion_overlay: Control = $UI/CompletionOverlay
@onready var failure_overlay: Control = $UI/FailureOverlay

var level_completed := false
var level_failed := false


func _on_finish_area_body_entered(body: Node2D) -> void:
	if level_completed or level_failed or body != player:
		return

	level_completed = true
	player.velocity = Vector2.ZERO
	player.set_physics_process(false)
	completion_overlay.show()


func _on_fall_area_body_entered(body: Node2D) -> void:
	if level_completed or level_failed or body != player:
		return

	level_failed = true
	player.velocity = Vector2.ZERO
	player.set_physics_process(false)
	failure_overlay.show()


func _unhandled_input(event: InputEvent) -> void:
	if (level_completed or level_failed) and event.is_action_pressed("restart"):
		get_tree().reload_current_scene()
