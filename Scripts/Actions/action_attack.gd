extends ActionBase
class_name Action_Attack

func get_type() -> Type:
	return ActionBase.Type.Attack
	
func _execute() -> void:
	finish()
	
func _interrupt() -> void:
	pass
