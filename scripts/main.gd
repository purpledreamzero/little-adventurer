extends Node2D

@onready var player: CharacterBody2D = $Player
@onready var completion_overlay: Control = $UI/CompletionOverlay
@onready var failure_overlay: Control = $UI/FailureOverlay
@onready var coin_container: Node2D = $Coins
@onready var coin_label: Label = $UI/CoinLabel

var level_completed := false
var level_failed := false
var coins_collected := 0


func _ready() -> void:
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


func _on_coin_collected(_coin: Area2D, value: int) -> void:
	coins_collected += value
	_update_coin_label()


func _update_coin_label() -> void:
	coin_label.text = "金幣：%d" % coins_collected


func _unhandled_input(event: InputEvent) -> void:
	if (level_completed or level_failed) and event.is_action_pressed("restart"):
		get_tree().reload_current_scene()
