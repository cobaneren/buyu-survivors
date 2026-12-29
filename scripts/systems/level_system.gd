class_name LevelSystem
extends Node

## Oyuncunun deneyim (XP) ve seviye ilerlemesini yönetir.

signal xp_changed(current_xp: int, xp_needed: int, level: int)
signal level_up(new_level: int)

var level: int = 1
var current_xp: int = 0
var xp_needed: int = 45
var _pending_level_ups: int = 0


func reset() -> void:
	level = 1
	current_xp = 0
	xp_needed = _calc_xp_needed(level)
	_pending_level_ups = 0
	xp_changed.emit(current_xp, xp_needed, level)


func add_xp(amount: int) -> void:
	if amount <= 0:
		return
	current_xp += amount
	while current_xp >= xp_needed:
		current_xp -= xp_needed
		level += 1
		xp_needed = _calc_xp_needed(level)
		_pending_level_ups += 1
	xp_changed.emit(current_xp, xp_needed, level)


func consume_pending_level_up() -> bool:
	if _pending_level_ups <= 0:
		return false
	_pending_level_ups -= 1
	level_up.emit(level)
	return true


func has_pending_level_up() -> bool:
	return _pending_level_ups > 0


func _calc_xp_needed(lvl: int) -> int:
	return 45 + (lvl - 1) * 35
