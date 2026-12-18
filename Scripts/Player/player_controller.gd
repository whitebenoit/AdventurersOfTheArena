extends CharacterBody3D
class_name PlayerController

@export var move_speed: float = 6.0
@export var acceleration: float = 40.0
@export var rotation_speed: float = 12.0
@export var gravity: float = 20.0
@export var camera: Camera3D
@onready var actions_container_node : Node3D = $Actions
@onready var animation_player: AnimationPlayer = $AnimationPlayer
var action_context : ActionContext
@onready var input_buffer : Input_Buffer = Input_Buffer.new()
var _control_locked: bool = false


## Action slots. Each maps to an input action name in the Input Map.
## Keys: the slot name. Values: an ActionBase node (or null).
var actions: Dictionary = {
	ActionBase.Type.Attack: null,
	ActionBase.Type.Ability: null,
	ActionBase.Type.Item: null,
	ActionBase.Type.Movement: null,
}

## Input Map action names for the four buttons. Set these up in
## Project > Project Settings > Input Map (e.g. J, K, L, U).
const BUTTON_ATTACK := &"action_attack"
const BUTTON_ABILITY := &"action_ability"
const BUTTON_ITEM := &"action_item"
const BUTTON_MOVEMENT := &"action_movement"

var actions_input_mapping: Dictionary = {
	&"action_attack": 	ActionBase.Type.Attack,
	&"action_ability": 	ActionBase.Type.Ability,
	&"action_item": 	ActionBase.Type.Item,
	&"action_movement": ActionBase.Type.Movement,
}

@export var current_action : ActionBase = null

func _ready() -> void:
	action_context = ActionContext.new(self)
	
	if camera == null:
		camera = get_viewport().get_camera_3d()
	
	for node in actions_container_node.get_children():
		if node is ActionBase:
			set_action(node.get_type(), node)
			actions[node.get_type()] = node


func set_action(action_type : ActionBase.Type, action: ActionBase) -> void:
	var old_action: ActionBase = actions.get(action_type)
	if old_action != null:
		old_action.on_unequip()
		if old_action.get_parent() == self:
			old_action.queue_free()

	actions[action_type] = action

	if action != null:
		if action.get_parent() != null:
			action.get_parent().remove_child(action)
		actions_container_node.add_child(action)
		action.set_up(action_context)

func _query_input_buffer():
	var input_name : StringName = input_buffer.get_oldest_input()
	if input_name != &"":
		var action_selected: ActionBase = actions[actions_input_mapping[input_name]]
		if action_selected != null:
			var is_action_used :bool = action_selected.try_use()
			if is_action_used:
				input_buffer.erase_input(input_name)
		

func _unhandled_input(event: InputEvent) -> void:
	for input_name : StringName in actions_input_mapping:
		if event.is_action_pressed(input_name):
			input_buffer.add_input(input_name)
			#var action_selected: ActionBase = actions_input_mapping[input_name]
			#if action_selected != null:
			#	action_selected.try_use()

#func _try_use(action_type : ActionBase.Type) -> bool:
#	var action_selected: ActionBase = actions.get(action_type)
#	if action_selected != null:
#		return action_selected.try_use()
#	return false
	
func _process(delta: float) -> void:
	_query_input_buffer()

func _physics_process(delta: float) -> void:
	# Gravity
	if not is_on_floor():
		velocity.y -= gravity * delta
	else:
		velocity.y = 0.0

	# Movement from WASD / Arrow keys (ui_left/right/up/down are mapped to arrows by default).
	var input_dir := Input.get_vector(&"move_left", &"move_right", &"move_forward", &"move_back")
	var direction := Vector3.ZERO

	if input_dir != Vector2.ZERO:
		direction = _camera_relative_direction(input_dir)

	var target_velocity := direction * move_speed
	velocity.x = move_toward(velocity.x, target_velocity.x, acceleration * delta)
	velocity.z = move_toward(velocity.z, target_velocity.z, acceleration * delta)

	if direction.length() > 0.01:
		var target_angle := atan2(direction.x, direction.z)
		rotation.y = lerp_angle(rotation.y, target_angle, rotation_speed * delta)

	move_and_slide()

func play_animation(animation_name: StringName) -> void:
	if animation_player != null and animation_player.has_animation(animation_name):
		animation_player.play(animation_name)

func _camera_relative_direction(input_dir: Vector2) -> Vector3:
	if camera == null:
		return Vector3(input_dir.x, 0, input_dir.y).normalized()
	var camera_basis := camera.global_transform.basis
	var forward := -camera_basis.z
	var right := camera_basis.x
	forward.y = 0.0
	right.y = 0.0
	forward = forward.normalized()
	right = right.normalized()
	return (right * input_dir.x + forward * -input_dir.y).normalized()
