@abstract
extends Node
class_name ActionBase


enum Type {
	Ability,
	Attack,
	Item,
	Movement,
}

@export var is_interruptable : bool = true
@export var cooldown: float = 0.0
var _last_activation_sec :  float = -INF
var context : ActionContext
var _is_running : bool = false

@abstract func get_type() -> Type
@abstract func _execute() -> void
@abstract func _interrupt() -> void

func set_up(new_context : ActionContext):
	context = new_context

func can_use() -> bool:
	if context.get_current_action() == null or context.get_current_action().is_interruptable:
		var current_time : float = Time.get_ticks_msec() / 1000.0
		return cooldown <= current_time - _last_activation_sec
	return false

func try_use() -> bool:
	if not can_use():
		return false
	context.set_current_action(self)
	_last_activation_sec = Time.get_ticks_msec() / 1000.0
	_is_running = true
	_execute()
	print("[DEBUG] Action %s Executed"%self.name)
	return true

func interrupt() ->void:
	_is_running = false
	_interrupt()
	context.try_remove_action(self)

func finish() -> void:
	_is_running = false
	context.try_remove_action(self)
	print("[DEBUG] Action %s Finished"%self.name)
	
