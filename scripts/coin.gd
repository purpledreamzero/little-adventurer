class_name Coin
extends Area2D

signal collected(coin: Area2D, value: int)

@export_range(1, 999, 1) var value: int = 1:
	set(new_value):
		value = clampi(new_value, 1, 999)

var _collected := false


func collect() -> void:
	if _collected:
		return

	_collected = true
	set_deferred("monitoring", false)
	collected.emit(self, value)
	queue_free()
