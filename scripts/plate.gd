extends Panel
var stuff = []

func _ready():
	position = Vector2(560, 440)
	size = Vector2(220, 220)
	add_to_group("plate")
func _can_drop_data(_pos, data):
	return typeof(data) == TYPE_STRING

func _drop_data(_pos, data):
	if Data.needs_station.has(data):
		$Label.text = "use the " + Data.needs_station[data] + " first!"
		await get_tree().create_timer(1.0).timeout
		show_stuff()
		return
		stuff.append(data)
		show_stuff()
		print(stuff)

func show_stuff():
	if stuff.size() == 0:
		$Label.text = "drop stuff here"
	else:
		$Label.text = ", ".join(stuff)
func add_food(food):
	stuff.append(food)
	show_stuff()
	
func matches(dish):
	var need = Data.recipes[dish]
	if need.size() != stuff.size():
		return false
	for n in need:
		if not stuff.has(n):
			return false
	return true
	
func clear():
	stuff = []
	show_stuff()
		

	
