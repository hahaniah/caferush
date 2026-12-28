extends PanelContainer

var order = []
var got= []
var patience = 100.0
var leaving= false
var vip = false
var kitchen
var order_lbl
var bar

func _ready():
	custom_minimum_size = Vector2(170, 110)

	var box = VBoxContainer.new()
	box.mouse_filter = Control.MOUSE_FILTER_IGNORE
	add_child(box)

	order_lbl= Label.new()
	order_lbl.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	box.add_child(order_lbl)

	bar = ProgressBar.new()
	bar.max_value = 100
	bar.value = 100
	bar.show_percentage= false
	bar.custom_minimum_size = Vector2(0, 16)
	bar.mouse_filter = Control.MOUSE_FILTER_IGNORE
	box.add_child(bar)
	if vip:
		patience = 70
		self_modulate = Color(1, 0.85, 0.35)
	update_text()

func _process(delta):
	if leaving:
		return
	var rush = Data.levels[kitchen.level]["rush"]
	var vip_speed = 1.5 if vip else 1.0
	patience -= 5.0 * rush * (1 - Game.upg_lvl("patience") * 0.2) * delta
	bar.value = patience

	if patience < 30:
		bar.modulate = Color(1, 0.45, 0.4)
	elif patience < 60:
		bar.modulate = Color(1, 0.85, 0.5)

	if patience <= 0:
		leaving= true
		kitchen.customer_left_angry()
		queue_free()

func _gui_input(event):
	if event is InputEventMouseButton and event.pressed and event.button_index == MOUSE_BUTTON_LEFT:
		kitchen.serve(self)

func update_text():
	var t= "I want:"
	if vip:
		t = "★ VIP ★\n" + t
	for i in range(order.size()):
		if got.has(i):
			t += "\n✓ " + order[i]
		else:
			t += "\n" + order[i]
	order_lbl.text = t
