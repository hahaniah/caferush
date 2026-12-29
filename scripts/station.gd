extends Panel

@export var kind = "pan"
@export var label_text = "pan"

var state= ""
var food= ""
var timer = 0.0
var burn_time = 6.0
var lbl
var plate

func _ready():
	custom_minimum_size = Vector2(130, 100)
	plate = get_tree().get_first_node_in_group("plate")

	lbl = Label.new()
	lbl.set_anchors_preset(Control.PRESET_FULL_RECT)
	lbl.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	lbl.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	lbl.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	add_child(lbl)
	reset()

func _can_drop_data(_pos, data):
	return typeof(data) == TYPE_STRING

func _drop_data(_pos, data):
	if state != "":
		return
	if Data.needs_station.get(data, "") != kind:
		print("wrong station lol")
		return
	state = "cooking"
	food = data
	timer = Data.cook_times[kind] * (1 - Game.upg_lvl("fast_" + kind) * 0.2)
	lbl.text = food + "..."

func _process(delta):
	if state == "cooking":
		timer -= delta
		if timer <= 0:
			state = "ready"
			timer = burn_time
			lbl.text = food + " ready! (click)"
			
	elif state == "ready":
		timer -= delta
		if timer <= 2:
			# blink red bc its about to burn
			if int(timer * 5) % 2 == 0:
				modulate = Color(1, 0.6, 0.5)
			else:
				modulate = Color(1, 1, 1)
		if timer <= 0:
			state = "burnt"
			modulate = Color(0.4, 0.4, 0.4)
			lbl.text = "burnt!! (click to toss)"

func _gui_input(event):
	if event is InputEventMouseButton and event.pressed and event.button_index == MOUSE_BUTTON_LEFT:
		if state == "ready":
			plate.add_food(food)
			reset()
		elif state == "burnt":
			reset()


func reset():
	state = ""
	food = ""
	modulate = Color(1, 1, 1)
	lbl.text = label_text
func finish_now():
	if state == "cooking":
		timer = 0
