extends Control

@onready var grid = $CenterContainer/GridContainer
var lights_on = []
var mandatory_lights_position = []
var grid_data = {}
var cols = 8
var rows = 8
var mandatory_lights = 4
var total_lights = cols * rows
var clics = 0
var disabled_tokend = 4
var disabled_buttons = []

enum GRID_DATA_NAMES {
	EMPTY,
	NORMAL,
	MANDATORY,
	MULTIPLIER,
	SUBTRACTION,
	DIVISION,
	ADDITION,
	CHANGE_VISER,
	CONNECTED	
}

const TILE_COLORS = {
	GRID_DATA_NAMES.EMPTY: "black",
	GRID_DATA_NAMES.NORMAL: "white",
	GRID_DATA_NAMES.MANDATORY: "yellow",
	GRID_DATA_NAMES.MULTIPLIER: "green",
	GRID_DATA_NAMES.SUBTRACTION: "red",
	GRID_DATA_NAMES.DIVISION: "red",
	GRID_DATA_NAMES.ADDITION: "green",
	GRID_DATA_NAMES.CHANGE_VISER: "pink",
}


### INITIALIZATION FUNCTIONS ###
# Called when the node enters the scene tree for the first time.
func _ready() -> void:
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
		update_tile(i)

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
	return str(grid_data[int(button.name)]["value"])

func update_tile(index: int) -> void:
	print('update_tile', index)
	var button := grid.get_child(index) as Button
	var base: Color = TILE_COLORS[grid_data[index]["type"]]
	var lit: bool = lights_on[index]
	if lit:
		print('LIT: ', index, lit)
		button.modulate = base.lightened(0.3)  # allumé = plus vif
	else:
		print('UNLIT: ', index, lit)
		button.modulate = base.darkened(0.6)    # éteint = sombre


func set_grid_data():
	for i in range(total_lights):
		var random_tile_type = randf()
		var tile_type = GRID_DATA_NAMES.NORMAL
		if random_tile_type < 0.05:
			tile_type = GRID_DATA_NAMES.CHANGE_VISER
		elif random_tile_type < 0.10:
			tile_type = GRID_DATA_NAMES.DIVISION
		elif random_tile_type < 0.14:
			tile_type = GRID_DATA_NAMES.SUBTRACTION
		elif random_tile_type < 0.17:
			tile_type = GRID_DATA_NAMES.MULTIPLIER
		elif random_tile_type < 0.19:
			tile_type = GRID_DATA_NAMES.MANDATORY
		
		grid_data[i] = {
			"type": tile_type,
			"value": 0
		}
		set_tile_value(i)


func set_tile_value(index: int):
	var tile_type = grid_data[index]["type"]
	match tile_type:
		GRID_DATA_NAMES.MULTIPLIER:
			grid_data[index]["value"] = randi() % 10 + 1
		GRID_DATA_NAMES.SUBTRACTION:
			grid_data[index]["value"] = randi() % 10 + 1
		GRID_DATA_NAMES.DIVISION:
			grid_data[index]["value"] = randi() % 5 + 1
		GRID_DATA_NAMES.ADDITION:
			grid_data[index]["value"] = randi() % 10 + 1
		GRID_DATA_NAMES.CHANGE_VISER:
			grid_data[index]["value"] = randi() % 4
		GRID_DATA_NAMES.MANDATORY:
			grid_data[index]["value"] = 0
		GRID_DATA_NAMES.NORMAL:
			grid_data[index]["value"] =  randi() % 4


func get_coordinates(index: int):
	var x = index % cols
	var y = index / cols
	return Vector2(x, y)

func calculate_side_index(coordinates: Vector2):
	var side_index = []
	if coordinates.x > 0:
		side_index.append(coordinates.x - 1 + coordinates.y * cols)
	if coordinates.x < cols - 1:
		side_index.append(coordinates.x + 1 + coordinates.y * cols)
	if coordinates.y > 0:
		side_index.append(coordinates.x + (coordinates.y - 1) * cols)
	if coordinates.y < rows - 1:
		side_index.append(coordinates.x + (coordinates.y + 1) * cols)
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
	if Input.is_action_just_pressed("send"):
		calculate_score()

func calculate_score():
	pass
## When we click on a button - check if it is a disabled button and if left or right click
func _on_grid_container_gui_input(event: InputEvent, button: Button) -> void:
	if event is InputEventMouseButton and event.pressed:
		match event.button_index:
			MOUSE_BUTTON_LEFT:
				if int(button.name) in disabled_buttons:
					return
				left_click(button)
			MOUSE_BUTTON_RIGHT:
				right_click(button)

## When we left click on a button
func left_click(button: Button):
	#check if button is a neighbor of a disabled button
	var index = int(button.name)
	var coordinates = get_coordinates(index)
	var side_indexes = calculate_side_index(coordinates)
	for side_index in side_indexes:
		if int(side_index) in disabled_buttons:
			print("Button is a neighbor of a disabled button")
			return
	for side_index in side_indexes:
		lights_on[side_index] = not lights_on[side_index]
		update_tile(side_index)
	lights_on[index] = not lights_on[index]
	update_tile(index)
	#check_win()
	clics += 1

	get_grid_data(index)

	print("Clics: ", clics)

## When we right click on a button
## TODO add var with button name
func right_click(button: Button):
	if int(button.name) in disabled_buttons:
		disabled_buttons.erase(int(button.name))
		button.modulate = "white" if lights_on[int(button.name)] else "red"
		disabled_tokend += 1
		return
	if disabled_tokend <= 0:
		return
	disabled_buttons.append(int(button.name))
	button.modulate = "blue"
	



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
