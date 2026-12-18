extends ActionBase
class_name Action_Movement

func get_type() -> Type:
	return ActionBase.Type.Movement
	
func _execute() -> void:
	finish()
	
func _interrupt() -> void:
	pass
