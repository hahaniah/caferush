extends Control

func _ready():
	for i in range(Data.levels.size()):
		var b = Button.new()
		b.custom_minimum_size = Vector2(160, 110)
		b.add_theme_font_size_override("font_size", 24)
		if i < Game.unlocked:
			b.text = "level " + str(i + 1) + "\n" + stars_txt(int(Game.stars[i]))
			b.pressed.connect(func():
				Game.level = i
				Game.show_story = true
				get_tree().change_scene_to_file("res://scenes/kitchen.tscn")
			)
		else:
			b.text = "locked"
			b.disabled = true
		$Grid.add_child(b)

	$BackBtn.pressed.connect(func():
		get_tree().change_scene_to_file("res://scenes/title.tscn")
	)
	$ShopBtn.pressed.connect(func():
		get_tree().change_scene_to_file("res://scenes/shop.tscn")
	)

func stars_txt(n):
	var s = ""
	for i in range(3):
		if i < n:
			s += "★"
		else:
			s += "☆"
	return s
