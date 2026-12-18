class_name ActionContext
extends RefCounted

var player: PlayerController

func _init(player_controller: PlayerController) -> void:
	player = player_controller

func get_current_action() -> ActionBase:
	return player.current_action
	
func set_current_action(action: ActionBase):
	if player.current_action != null:
		player.current_action.interrupt()
	player.current_action = action

func try_remove_action(action: ActionBase):
	if player.current_action != null && player.current_action == action:
		player.current_action = null

func get_attack_speed() -> float:
	return player.attack_speed

func get_movement_speed() -> float:
	return player.move_speed

func get_movement_input() -> Vector3:
	return player.get_movement_input()

func set_facing_direction(direction: Vector3) -> void:
	player.set_facing_direction(direction)

func set_control_locked(locked: bool) -> void:
	player.set_control_locked(locked)

func play_animation(animation_name: StringName) -> void:
	player.play_animation(animation_name)

func get_velocity() -> Vector3:
	return player.velocity

func set_velocity(value: Vector3) -> void:
	player.velocity = value
