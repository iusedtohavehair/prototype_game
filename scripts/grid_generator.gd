extends Node

func generate_grid(cols, rows):
	print("Generating grid with ", cols, " columns and ", rows, " rows")


func set_button_text(button: Button):
	var index = int(button.name)
	var type = grid_data[index]["type"]
	print('type: ', type)
	print('grid_data[index]["value"]: ', grid_data[index]["value"])
	if type == GRID_DATA_NAMES.MANDATORY:
		return "!"
	if type == GRID_DATA_NAMES.CHANGE_VISER:
		return "V"
	if type == GRID_DATA_NAMES.NORMAL:
		return str(grid_data[index]["value"])
	if type == GRID_DATA_NAMES.MULTIPLIER:
		return "x" + str(grid_data[index]["value"])
	if type == GRID_DATA_NAMES.SUBTRACTION:
		return "-" + str(grid_data[index]["value"])
	if type == GRID_DATA_NAMES.DIVISION:
		return "/" + str(grid_data[index]["value"])
	if type == GRID_DATA_NAMES.ADDITION:
		return "+" + str(grid_data[index]["value"])
	if type == GRID_DATA_NAMES.SEND:
		return "S"
	return str(grid_data[int(button.name)]["value"])
 