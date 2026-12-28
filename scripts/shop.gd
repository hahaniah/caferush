extends Control

func _ready():
	$BackBtn.pressed.connect(func():
		get_tree().change_scene_to_file("res://scenes/levels.tscn")
	)
	make_shop()

func make_shop():
	$BankLabel.text = "coins: " + str(Game.bank)
	for old in $List.get_children():
		old.queue_free()

	for item in Data.shop_items:
		var owned = Game.upg_lvl(item["key"])
		var max_own = item.get("max", 3)
		var price = item["cost"] * (owned + 1)

		var row = HBoxContainer.new()

		var lbl = Label.new()
		lbl.text = item["name"] + " (" + str(owned) + "/" + str(max_own) + ")"
		lbl.custom_minimum_size = Vector2(300, 0)
		lbl.add_theme_font_size_override("font_size", 22)
		lbl.add_theme_color_override("font_color", Color("5a3e36"))
		row.add_child(lbl)

		var b = Button.new()
		b.add_theme_font_size_override("font_size", 22)
		if owned >= max_own:
			b.text = "maxed"
			b.disabled = true
		else:
			b.text = "buy " + str(price) + " coins"
			b.pressed.connect(func(): buy(item["key"], price))
		row.add_child(b)

		$List.add_child(row)

func buy(key, price):
	if Game.bank < price:
		$BankLabel.text = "not enough coins :("
		return
	Game.bank -= price
	Game.upg[key] = Game.upg_lvl(key) + 1
	Game.save_game()
	make_shop()
