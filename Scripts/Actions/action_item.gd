extends ActionBase
class_name Action_Item

func get_type() -> Type:
	return ActionBase.Type.Item
	
func _execute() -> void:
	finish()
	
func _interrupt() -> void:
	pass
