extends Node2D

@onready var player: CharacterBody2D = $Player
@onready var completion_overlay: Control = $UI/CompletionOverlay
@onready var failure_overlay: Control = $UI/FailureOverlay
@onready var coin_container: Node2D = $Coins
@onready var coin_label: Label = $UI/CoinLabel
@onready var coin_pickup_audio: AudioStreamPlayer = $CoinPickupAudio

var level_completed := false
var level_failed := false
var coins_collected := 0
var coin_label_tween: Tween
var coin_label_original_scale := Vector2.ONE
var coin_label_original_pivot := Vector2.ZERO


func _ready() -> void:
	coin_label_original_scale = coin_label.scale
	coin_label_original_pivot = coin_label.pivot_offset
	_update_coin_label()

	for coin_node in coin_container.get_children():
		var coin := coin_node as Coin
		if coin == null:
			continue

		coin.collected.connect(_on_coin_collected)
		coin.body_entered.connect(_on_coin_body_entered.bind(coin))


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


func _on_coin_body_entered(body: Node2D, coin: Coin) -> void:
	if level_completed or level_failed or body != player:
		return

	coin.collect()


func _on_coin_collected(coin: Area2D, value: int) -> void:
	coins_collected += value
	_update_coin_label()
	_play_coin_label_animation()
	_spawn_coin_pickup_effect(coin.global_position)
	coin_pickup_audio.play()

func _play_coin_label_animation() -> void:
	if coin_label_tween != null and coin_label_tween.is_running():
		coin_label_tween.kill()
	coin_label.scale = coin_label_original_scale
	coin_label.pivot_offset = coin_label.size / 2.0
	coin_label_tween = create_tween()
	coin_label_tween.tween_property(coin_label, "scale", coin_label_original_scale * 1.18, 0.08).set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)
	coin_label_tween.tween_property(coin_label, "scale", coin_label_original_scale, 0.14).set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_OUT)
	coin_label_tween.finished.connect(_restore_coin_label_scale)

func _restore_coin_label_scale() -> void:
	coin_label.scale = coin_label_original_scale
	coin_label.pivot_offset = coin_label_original_pivot

func _spawn_coin_pickup_effect(world_position: Vector2) -> void:
	var effect := Node2D.new()
	add_child(effect)
	effect.global_position = world_position

	var directions: Array[Vector2] = [
		Vector2(-1, -1), Vector2(0, -1), Vector2(1, -1),
		Vector2(-1, 1), Vector2(0, 1), Vector2(1, 1)
	]
	var colors: Array[Color] = [
		Color(1.0, 0.82, 0.25), Color(1.0, 0.94, 0.55), Color(0.95, 0.63, 0.12)
	]
	var squares: Array[Polygon2D] = []

	for index in range(directions.size()):
		var square := Polygon2D.new()
		square.polygon = PackedVector2Array([
			Vector2(-2, -2), Vector2(2, -2),
			Vector2(2, 2), Vector2(-2, 2)
		])
		square.color = colors[index % colors.size()]
		square.position = directions[index] * 3.0
		effect.add_child(square)
		squares.append(square)

	var effect_tween := create_tween().set_parallel(true)
	for index in range(squares.size()):
		effect_tween.tween_property(squares[index], "position", directions[index] * 20.0, 0.22).set_trans(Tween.TRANS_QUAD).set_ease(Tween.EASE_OUT)
		effect_tween.tween_property(squares[index], "modulate:a", 0.0, 0.22)
	effect_tween.finished.connect(effect.queue_free)


func _update_coin_label() -> void:
	coin_label.text = "金幣：%d" % coins_collected


func _unhandled_input(event: InputEvent) -> void:
	if (level_completed or level_failed) and event.is_action_pressed("restart"):
		get_tree().reload_current_scene()
