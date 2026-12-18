extends ActionBase
class_name Action_Ability

func get_type() -> Type:
	return ActionBase.Type.Ability
	
func _execute() -> void:
	finish()
	
func _interrupt() -> void:
	pass
