class_name Input_Buffer

const INPUT_EXPIRATION_AGE_SEC : float = 1.0
# Dictionary with input name as key and the timestamp of the press as value
var _inputs : Dictionary[StringName, float] = {}
var _oldest_input : StringName = &""

#func pop_next() -> StringName:
#	if inputs.size() == 0:
#		return &""
#		
#	clear_expired_inputs()
#	if inputs.size() == 0:
#		return &""
#	
#	var input_name : StringName = get_oldest_input()
#	inputs.erase(input_name)
#	return input_name

func erase_input(input_name : StringName) -> bool:
	var is_erased : bool = _inputs.erase(input_name)
	if is_erased:
		update_oldest_input()
	return is_erased


func add_input(input_name : StringName):
	var current_time = Time.get_ticks_msec() / 1000.0
	clear_expired_inputs(current_time)
	_inputs[input_name] = current_time
	update_oldest_input()
	
	
func clear_expired_inputs(current_time : float = -1.0):
	if current_time < 0.0:
		current_time = Time.get_ticks_msec() / 1000.0
	var expired_inputs :  Array[StringName] = []
	for input_name in _inputs:
		if current_time - _inputs[input_name]>INPUT_EXPIRATION_AGE_SEC:
			expired_inputs.append(input_name)
	if expired_inputs.size() >0:
		for input_name in expired_inputs:
			_inputs.erase(input_name)
		update_oldest_input()
		
func get_oldest_input() ->StringName:
	return _oldest_input
		
func update_oldest_input():
	if _inputs.size() == 0:
		_oldest_input = &""
	elif _inputs.size() == 1:
		_oldest_input = _inputs.keys()[0]
	else:
		var older_input_timestamp : float = INF
		var older_input_name : StringName = &""
		for input_name in _inputs:
			if _inputs[input_name] < older_input_timestamp:
				older_input_timestamp = _inputs[input_name]
				older_input_name = input_name
		_oldest_input = older_input_name
