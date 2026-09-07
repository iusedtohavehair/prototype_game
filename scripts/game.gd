extends Control

@onready var grid = $CenterContainer/GridContainer
@onready var send_label = $sends
@onready var score_label = $score
@onready var clics_label = $clics
var lights_on = []
var mandatory_lights_position = []
var grid_data = {}
var cols = 8
var rows = 8
var mandatory_lights = 4
var total_lights = cols * rows
var clics = 5
var disabled_tokend = 4
var disabled_buttons = []
var sends = 4
var total_score = 0
const BASE_CLICS = 4
var current_highlights = []



 #########################################################
 ############ TILES GENERATION FUNCTIONS ############

enum GRID_DATA_NAMES {
	EMPTY,
	NORMAL,
	MANDATORY,
	MULTIPLIER,
	SUBTRACTION,
	DIVISION,
	ADDITION,
	PERK,
	CONNECTED,
	SEND
}

const TILE_COLORS = {
	GRID_DATA_NAMES.EMPTY: "black",
	GRID_DATA_NAMES.NORMAL: "white",
	GRID_DATA_NAMES.MANDATORY: "yellow",
	GRID_DATA_NAMES.MULTIPLIER: "green",
	GRID_DATA_NAMES.SUBTRACTION: "red",
	GRID_DATA_NAMES.DIVISION: "red",
	GRID_DATA_NAMES.ADDITION: "green",
	GRID_DATA_NAMES.PERK: "pink",
	GRID_DATA_NAMES.SEND: "blue",
}


const TILE_WEIGHTS = {
	GRID_DATA_NAMES.PERK: 1,
	GRID_DATA_NAMES.DIVISION: 5,
	GRID_DATA_NAMES.SUBTRACTION: 4,
	GRID_DATA_NAMES.MULTIPLIER: 3,
	GRID_DATA_NAMES.MANDATORY: 2,
	GRID_DATA_NAMES.SEND: 1,
	GRID_DATA_NAMES.NORMAL: 84,  # le reste
}

const MULTIPLIER_VALUES = {
	2: 45,
	3: 25,
	4: 15,
	5: 10,
	6: 5
}

const SUBTRACTION_VALUES = {
	1: 20,
	2: 15,
	3: 10,
	4: 10,
	5: 10,
	6: 5,
	7: 5,
	8: 5,
	9: 5,
	10: 5,
	11: 5,
	12: 5
}

const DIVISION_VALUES = {
	1: 20,
	2: 15,
	3: 10,
	4: 10,
	5: 10
}

const PERK_VALUES = {
	1: 10,
	2: 5,
	3: 5,
	4: 5
}

const ADDITION_VALUES = {
	1: 30,
	2: 15,
	3: 5,
	4: 10,
	5: 10,
	6: 4,
	7: 4,
	8: 3,
	9: 2,
	10: 1
}


func set_tile_value(index: int):
	var tile_type = grid_data[index]["type"]
	match tile_type:
		GRID_DATA_NAMES.MULTIPLIER:
			grid_data[index]["value"] = _pick_weighted(MULTIPLIER_VALUES)
		GRID_DATA_NAMES.SUBTRACTION:
			grid_data[index]["value"] = _pick_weighted(SUBTRACTION_VALUES)
		GRID_DATA_NAMES.DIVISION:
			grid_data[index]["value"] = _pick_weighted(DIVISION_VALUES)
		GRID_DATA_NAMES.PERK:
			grid_data[index]["value"] = _pick_weighted(PERK_VALUES)
		GRID_DATA_NAMES.MANDATORY:
			grid_data[index]["value"] = 0
		GRID_DATA_NAMES.NORMAL:
			grid_data[index]["value"] =  _pick_weighted(ADDITION_VALUES)
		GRID_DATA_NAMES.SEND:
			grid_data[index]["value"] = 0

func _pick_weighted(weights: Dictionary):
	var total_weight: float = 0.0
	for weight in weights.values():
		total_weight += weight

	var roll = randf() * total_weight
	var cumulative: float = 0.0
	for key in weights:
		cumulative += weights[key]
		if roll < cumulative:
			return key
	return weights.keys()[0]

func randomize_tile(index: int) -> void:
	var tile_type = _pick_weighted_tile_type()
	grid_data[index] = { "type": tile_type, "value": 0 }
	set_tile_value(index)
	lights_on[index] = randf() < 1.0 / 3.0

func _pick_weighted_tile_type() -> int:
	var total_weight: float = 0.0
	for weight in TILE_WEIGHTS.values():
		total_weight += weight

	var roll = randf() * total_weight
	var cumulative: float = 0.0
	for tile_type in TILE_WEIGHTS:
		cumulative += TILE_WEIGHTS[tile_type]
		if roll < cumulative:
			return tile_type
	return GRID_DATA_NAMES.NORMAL

func set_button_text(button: Button):
	var index = int(button.name)
	var type = grid_data[index]["type"]
	print('type: ', type)
	print('grid_data[index]["value"]: ', grid_data[index]["value"])
	if type == GRID_DATA_NAMES.MANDATORY:
		return "!"
	if type == GRID_DATA_NAMES.PERK:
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

#########################################################
#########################################################
### END OF TILES GENERATION FUNCTIONS #####################



### INITIALIZATION FUNCTIONS ###
# Called when the node enters the scene tree for the first time.
func _ready() -> void:
	update_stats()
	set_lights_on()
	set_grid_data()
	set_tiles_on()

func set_lights_on():
	#initialize the grid data to false
	var starting_lights = randi() % total_lights
	for i in range(total_lights):
		lights_on.append(false)

	##setting lights on tiles
	for i in range(starting_lights):
		var random_light = randi() % (cols * rows)
		if lights_on[random_light]:
			i -= 1
			continue
		lights_on[random_light] = true


func set_tiles_on():
	for i in range(total_lights):
		grid.columns = cols
		var button = Button.new()
		button.custom_minimum_size = Vector2(100, 100)
		button.name = str(i)
		button.text = set_button_text(button)
		grid.add_child(button)
		button.gui_input.connect(_on_grid_container_gui_input.bind(button))
		button.mouse_entered.connect(_on_button_mouse_entered.bind(button.name))
		button.mouse_exited.connect(_on_button_mouse_exited.bind(button.name))
		update_tile(i)


func update_tile(index: int) -> void:
	print('update_tile', index)
	var button := grid.get_child(index) as Button
	var base: Color
	if index in disabled_buttons:
		base = Color("blue")
	else:
		base = TILE_COLORS[grid_data[index]["type"]]
	var lit: bool = lights_on[index]
	if lit:
		print('LIT: ', index, lit)
		button.modulate = base.lightened(0.3)  # allumé = plus vif
	else:
		print('UNLIT: ', index, lit)
		button.modulate = base.darkened(0.6)    # éteint = sombre


func set_grid_data():
	for i in range(total_lights):
		randomize_tile(i)

func refresh_tile(index: int) -> void:
	var button := grid.get_child(index) as Button
	button.text = set_button_text(button)
	update_tile(index)

func get_coordinates(index: int):
	var x = index % cols
	var y = int(index / cols)
	return Vector2(x, y)

func calculate_side_index(coordinates: Vector2) -> Array:
	var side_index: Array = []
	var x := int(coordinates.x)
	var y := int(coordinates.y)
	if x > 0:
		side_index.append(x - 1 + y * cols)
	if x < cols - 1:
		side_index.append(x + 1 + y * cols)
	if y > 0:
		side_index.append(x + (y - 1) * cols)
	if y < rows - 1:
		side_index.append(x + (y + 1) * cols)
	return side_index

func toggle_light(index: int):
	lights_on[index] = not lights_on[index]
	check_win()

func check_win():
	for i in range(total_lights):
		if lights_on[i]:
			return false
	print("You win!")
	return true

## When we click on the reset button
## TODO reset the game correctly
func _on_reset_pressed() -> void:
	disabled_buttons.clear()
	for i in range(total_lights):
		lights_on[i] = false
	for i in range(total_lights):
		if i in mandatory_lights_position:
			lights_on[i] = true
		else:
			lights_on[i] = false
		var button = grid.get_child(i)
		button.modulate = "white" if lights_on[i] else "red"
	clics = 0
	print("Clics: ", clics)

## When we click on the quit button
func _on_quit_pressed() -> void:
	get_tree().quit()

func _process(_delta):
	if (Input.is_action_just_pressed("send") && lights_on.count(true) > 0) or clics <= 0:
		sends -= 1
		clics += BASE_CLICS
		calculate_score()

### SCORE FUNCTIONS ###

func calculate_score() -> int:
	var components = get_all_connected_components_ordered()
	var total_score: int = 0
	var region_score_strings: Array = []

	if components.is_empty():
		print("Aucune région allumée.")
		print("Score total = 0")
		return 0

	for i in range(components.size()):
		var result = score_component(components[i])
		total_score += result["score"]
		region_score_strings.append(str(result["score"]))
		print("Région ", i + 1, " — formule: ", result["formula"])
		print("  tuiles: ", _format_region_tiles(components[i]))

	if components.size() == 1:
		print("Score total = ", region_score_strings[0])
	else:
		print("Score total = ", " + ".join(region_score_strings), " = ", total_score)
	
	# Grant sends from scored tiles before regenerating the board
	for component in components:
		for idx in component:
			if grid_data[idx]["type"] == GRID_DATA_NAMES.SEND:
				sends += 1

	# Regenerate the whole grid, except locked tiles
	for i in range(total_lights):
		if i in disabled_buttons:
			continue
		randomize_tile(i)
		refresh_tile(i)
	update_stats()
	return total_score


func _tile_point_value(index: int) -> int:
	var tile_type = grid_data[index]["type"]
	match tile_type:
		GRID_DATA_NAMES.NORMAL:
			return grid_data[index]["value"]
		GRID_DATA_NAMES.MANDATORY, GRID_DATA_NAMES.PERK:
			return 1
		GRID_DATA_NAMES.SEND:
			return 0
		_:
			return 0


func _tile_formula_part(index: int) -> String:
	var tile_type = grid_data[index]["type"]
	match tile_type:
		GRID_DATA_NAMES.NORMAL:
			return str(grid_data[index]["value"])
		GRID_DATA_NAMES.MANDATORY:
			return "!"
		GRID_DATA_NAMES.PERK:
			return "V"
		_:
			return ""


func _contributes_to_base_score(tile_type: int) -> bool:
	return tile_type == GRID_DATA_NAMES.NORMAL \
		or tile_type == GRID_DATA_NAMES.MANDATORY \
		or tile_type == GRID_DATA_NAMES.PERK


func _sort_component(component: Array) -> Array:
	var sorted_component = component.duplicate()
	sorted_component.sort_custom(_compare_tile_region_order)
	return sorted_component


func _format_region_tiles(component: Array) -> String:
	var parts: PackedStringArray = []
	for idx in _sort_component(component):
		var coords = get_coordinates(idx)
		parts.append("(%d,%d) %s" % [coords.x, coords.y, _tile_label(idx)])
	return ", ".join(parts)


func _tile_label(index: int) -> String:
	var tile_type = grid_data[index]["type"]
	var value = grid_data[index]["value"]
	match tile_type:
		GRID_DATA_NAMES.NORMAL:
			return str(value)
		GRID_DATA_NAMES.SEND:
			return "S"
		GRID_DATA_NAMES.MULTIPLIER:
			return "x" + str(value)
		GRID_DATA_NAMES.DIVISION:
			return "/" + str(value)
		GRID_DATA_NAMES.MANDATORY:
			return "!"
		GRID_DATA_NAMES.PERK:
			return "V"
		GRID_DATA_NAMES.SUBTRACTION:
			return "-" + str(value)
		GRID_DATA_NAMES.ADDITION:
			return "+" + str(value)
		_:
			return str(value)


func find_connected_lit_tiles(start_index: int) -> Array:
	var component: Array = []
	var visited: Dictionary = {}
	var queue: Array = [start_index]
	visited[start_index] = true

	while queue.size() > 0:
		var current: int = int(queue.pop_front())
		component.append(current)
		var coords = get_coordinates(current)
		for neighbor in calculate_side_index(coords):
			var neighbor_index: int = int(neighbor)
			if not lights_on[neighbor_index]:
				continue
			if visited.has(neighbor_index):
				continue
			visited[neighbor_index] = true
			queue.append(neighbor_index)

	return component


func get_all_connected_components_ordered() -> Array:
	var components: Array = []
	var global_visited: Dictionary = {}

	for y in range(rows):
		for x in range(cols):
			var index = x + y * cols
			if not lights_on[index] or global_visited.has(index):
				continue
			var component = find_connected_lit_tiles(index)
			for tile in component:
				global_visited[tile] = true
			components.append(component)

	return components


func _compare_tile_region_order(a_index: int, b_index: int) -> bool:
	var a_coords = get_coordinates(a_index)
	var b_coords = get_coordinates(b_index)
	if a_coords.y != b_coords.y:
		return a_coords.y < b_coords.y
	return a_coords.x < b_coords.x


func score_component(component: Array) -> Dictionary:
	var sorted_component = _sort_component(component)

	var base_parts: PackedStringArray = []
	var base_total: int = 0
	for idx in sorted_component:
		var tile_type = grid_data[idx]["type"]
		if not _contributes_to_base_score(tile_type):
			continue
		var points = _tile_point_value(idx)
		base_total += points
		base_parts.append(_tile_formula_part(idx))

	var modifiers: Array = []
	for idx in sorted_component:
		var tile_type = grid_data[idx]["type"]
		if tile_type == GRID_DATA_NAMES.MULTIPLIER or tile_type == GRID_DATA_NAMES.DIVISION:
			modifiers.append(idx)

	modifiers.sort_custom(_compare_tile_region_order)

	var formula: String
	if base_parts.is_empty():
		formula = "0"
	elif base_parts.size() == 1:
		formula = base_parts[0]
	else:
		formula = "(" + " + ".join(base_parts) + ")"

	var score = base_total
	for idx in modifiers:
		var tile_type = grid_data[idx]["type"]
		var value = grid_data[idx]["value"]
		if tile_type == GRID_DATA_NAMES.MULTIPLIER:
			score *= value
			formula = "(" + formula + " × " + str(value) + ")"
		elif tile_type == GRID_DATA_NAMES.DIVISION and value != 0:
			score = int(score / value)
			formula = "(" + formula + " / " + str(value) + ")"
	
	total_score += score
	update_stats()


	return {
		"score": score,
		"formula": formula + " = " + str(score),
	}


func update_stats():
	score_label.text = "Score: " + str(total_score)
	send_label.text = "Sends: " + str(sends)
	clics_label.text = "Clics: " + str(clics)


func calculate_tile_path(index: int):
	var coordinates = get_coordinates(index)
	var side_indexes = calculate_side_index(coordinates)
	for side_index in side_indexes:
		if int(side_index) in disabled_buttons:
			return
	return side_indexes

func reset_tiles(component: Array):
	print("reset_tiles")
	for index in component:
		lights_on[index] = false
		var button = grid.get_child(index)
		button.modulate = "white"
		disabled_buttons.append(index)
		disabled_tokend += 1
		update_tile(index)
	clics += 1
	print("Clics: ", clics)
### END OF SCORE FUNCTIONS ###


## When we click on a button - left or right click
func _on_grid_container_gui_input(event: InputEvent, button: Button) -> void:
	if event is InputEventMouseButton and event.pressed:
		match event.button_index:
			MOUSE_BUTTON_LEFT:
				left_click(button)
			MOUSE_BUTTON_RIGHT:
				right_click(button)

## When we left click on a button
func left_click(button: Button):
	var index = int(button.name)
	var coordinates = get_coordinates(index)
	var side_indexes = calculate_side_index(coordinates)
	for side_index in side_indexes:
		lights_on[side_index] = not lights_on[side_index]
		update_tile(side_index)
	lights_on[index] = not lights_on[index]
	update_tile(index)
	#check_win()
	clics -= 1
	clics_label.text = "Clics: " + str(clics)

	get_grid_data(index)

	print("Clics: ", clics)

## When we right click on a button — lock/unlock (protect from send regen only)
func right_click(button: Button):
	var index = int(button.name)
	if index in disabled_buttons:
		disabled_buttons.erase(index)
		disabled_tokend += 1
		update_tile(index)
		return
	if disabled_tokend <= 0:
		return
	disabled_buttons.append(index)
	disabled_tokend -= 1
	update_tile(index)

func _on_button_mouse_entered(index: int):
	_on_button_mouse_exited()
	
	var coordinates = get_coordinates(index)
	var targets = calculate_side_index(coordinates)
	targets.append(index) 
	
	for target_index in targets:
		var button = grid.get_child(target_index)
		
		current_highlights.append(target_index)
		
		button.modulate = button.modulate.lightened(0.8)	
		print("current_highlights: ", current_highlights)

func _on_button_mouse_exited():
	for index in current_highlights:
		update_tile(index)
	current_highlights.clear()

## HERE on fait la declaration de toutes les types de tuiles 
## tile 0: tuile vide
## tile 1: tuile normale
## tile 2: obligatoire
## tile 3: avec multiplier
## tile 4: avec soustraction
## tile 5: avec division
## tile 6: avec addition
## tile 7: change de viseur
## tile 8: doivent etre connectees



### GRID DATA FUNCTIONS ###

func get_grid_data(index: int):
	print(grid_data[index])
	return grid_data[index]
