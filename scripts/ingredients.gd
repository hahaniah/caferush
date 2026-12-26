extends TextureRect

@export var food_name = "bun"

func _ready():
	custom_minimum_size = Vector2(90, 90)
	expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
	
	var path = "res://art/ingredients/" + food_name + ".png"
	if ResourceLoader.exists(path):
		texture = load(path)
	else:
		var lbl = Label.new()
		lbl.text = food_name
		add_child(lbl)
func _get_drag_data(_pos):
	var pic = TextureRect.new()
	pic.texture = texture
	pic.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	pic.size = Vector2(70,70)
	set_drag_preview(pic)
	return food_name
