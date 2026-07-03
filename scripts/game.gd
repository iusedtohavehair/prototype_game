extends Control

@onready var grid = $CenterContainer/GridContainer
var grid_data = []
var grid_complement = []
var mandatory_lights_position = []
var cols = 8
var rows = 8
var mandatory_lights = 4
var total_lights = cols * rows
var clics = 0
var disabled_tokend = 4
var disabled_buttons = []

# Called when the node enters the scene tree for the first time.
func _ready() -> void:
	set_mandatory_lights(mandatory_lights)
	initialize_grid()


func set_mandatory_lights(_mandatory_lights: int):
	#initialize the grid data to false
	for i in range(total_lights):
		grid_data.append(false)
	for i in range(total_lights):
		grid_complement.append(false)

	##setting mandatory tiles

	#set the random starting lights
	for i in range(_mandatory_lights):
		var random_light = randi() % (cols * rows)
		if grid_data[random_light]:
			i -= 1
			continue
		grid_data[random_light] = true
		mandatory_lights_position.append(int(random_light))

# Called every frame. 'delta' is the elapsed time since the previous frame.
func initialize_grid():
	grid.columns = cols
	for i in range(cols * rows):
		grid_data.append(false)
		var button = Button.new()
		button.text = str(i)
		button.custom_minimum_size = Vector2(100, 100)
		button.modulate = "white" if grid_data[i] else "red"
		grid.add_child(button)
		button.gui_input.connect(_on_grid_container_gui_input.bind(button))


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
	grid_data[index] = not grid_data[index]
	var button = grid.get_child(index)
	button.modulate = "white" if grid_data[index] else "red"
	check_win()

func check_win():
	for i in range(total_lights):
		if grid_data[i]:
			return false
	print("You win!")
	return true

## When we click on the reset button
func _on_reset_pressed() -> void:
	disabled_buttons.clear()
	for i in range(total_lights):
		grid_data[i] = false
	for i in range(total_lights):
		if i in mandatory_lights_position:
			grid_data[i] = true
		else:
			grid_data[i] = false
		var button = grid.get_child(i)
		button.modulate = "white" if grid_data[i] else "red"
	clics = 0
	print("Clics: ", clics)

## When we click on the quit button
func _on_quit_pressed() -> void:
	get_tree().quit()


## When we click on a button - check if it is a disabled button and if left or right click
func _on_grid_container_gui_input(event: InputEvent, button: Button) -> void:
	if event is InputEventMouseButton and event.pressed:
		match event.button_index:
			MOUSE_BUTTON_LEFT:
				if int(button.text) in disabled_buttons:
					return
				left_click(button)
			MOUSE_BUTTON_RIGHT:
				right_click(button)

## When we left click on a button
func left_click(button: Button):
	#check if button is a neighbor of a disabled button
	var index = int(button.text)
	var coordinates = get_coordinates(index)
	var side_indexes = calculate_side_index(coordinates)
	print(side_indexes)
	for side_index in side_indexes:
		if int(side_index) in disabled_buttons:
			print("Button is a neighbor of a disabled button")
			return
	for side_index in side_indexes:
		toggle_light(side_index)
	grid_data[index] = not grid_data[index]
	button.modulate = "white" if grid_data[index] else "red"
	clics += 1

	print("Clics: ", clics)

## When we right click on a button
func right_click(button: Button):
	if int(button.text) in disabled_buttons:
		disabled_buttons.erase(int(button.text))
		button.modulate = "white" if grid_data[int(button.text)] else "red"
		disabled_tokend += 1
		return
	if disabled_tokend <= 0:
		return
	disabled_buttons.append(int(button.text))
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

func get_tile_type(index: int):
	return tile_types[index]
