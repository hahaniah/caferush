extends Control

var customer_script = preload("res://scripts/customer.gd")

var level= 0
var money= 0
var streak = 0
var spawn_timer= 0.0
var happy = 100
var time_left = 60.0
var playing = true
var freeze_left = 0.0

@onready var plate = $Plate
@onready var customers= $Customers
@onready var money_lbl = $MoneyLabel
@onready var streak_lbl = $StreakLabel
@onready var happy_lbl = $HappyLabel
@onready var time_lbl = $TimeLabel
@onready var goal_lbl = $GoalLabel

func _ready():
	get_tree().paused = false
	level = Game.level
	time_left = Data.levels[level]["time"] + Game.upg_lvl("time") * 10
	if Game.upg_lvl("pan2") == 0:
		$Stations/Pan2.visible = false
	update_hud()
	spawn_customer()
	if Game.show_story:
		Game.show_story = false
		show_story_popup()
	$PauseBtn.pressed.connect(pause_game)
	make_boost_bar()
	

func _process(delta):
	if not playing:
		return
	if freeze_left > 0:
		freeze_left -= delta
	time_left -= delta
	if time_left <= 0:
		time_left = 0
		end_level(false)		
		return
	spawn_timer -= delta
	if spawn_timer <= 0:
		spawn_timer = 4.0
		if customers.get_child_count() < Data.levels[level]["max_cust"]:
			spawn_customer()
	update_hud()

func spawn_customer():
	var c = customer_script.new()
	c.kitchen = self
	var dishes = Data.levels[level]["dishes"]
	var d = dishes.pick_random()
	c.order = [d]
	# sometimes they want 2 things
	if randf() < Data.levels[level]["double"]:
		var d2 = dishes.pick_random()
		if d2 != d:
			c.order.append(d2)
		# vips!! not on level 1 tho
	if level > 0 and randf() < 0.17:
		c.vip = true
	customers.add_child(c)

func serve(c):
	if not playing or c.leaving:
		return
	if plate.stuff.size() == 0:
		return

	var idx = -1
	for i in range(c.order.size()):
		if not c.got.has(i) and plate.matches(c.order[i]):
			idx = i
			break

	if idx != -1:
		var earned = Data.prices[c.order[idx]] + int(c.patience / 10) + Game.upg_lvl("tips") * 3
		streak += 1
		earned += min(streak - 1, 5) * 2
		if c.vip:
			earned *= 2
		money += earned
		fly_coins(c)
		float_text("+$" + str(earned), c)
		if streak >= 2:
			streak_pop(streak)
		change_happy(2)
		print("+$" + str(earned))
		c.got.append(idx)
		c.update_text()
		if c.got.size() == c.order.size():
			c.leave(true)
		else:
			c.patience = min(100, c.patience + 20)
	else:
		streak = 0
		change_happy(-5)
		print("wrong order :(")

	plate.clear()
	update_hud()

func customer_left_angry():
	streak = 0
	change_happy(-10)

func update_hud():
	money_lbl.text = "$" + str(money)
	streak_lbl.text = "streak: " + str(streak)
	happy_lbl.text = "happy: " + str(happy) + "%"
	time_lbl.text = "time: " + str(int(time_left))
	goal_lbl.text = "goal: $" + str(Data.levels[level]["goal"])

func change_happy(n):
	happy = clamp(happy + n, 0, 100)
	update_hud()
	if happy <= 0:
		end_level(true)

func end_level(failed):
	if not playing:
		return
	playing = false
	get_tree().paused = true
	Game.bank += money

	var goal = Data.levels[level]["goal"]
	var won = not failed and money >= goal
	var title = ""
	var btn_text = ""

	if won:
		var got = 1
		if money >= goal * 2:
			got = 3
		elif money >= goal * 1.5:
			got = 2
		if got > Game.stars[level]:
			Game.stars[level] = got
		if level + 2 > Game.unlocked and level + 1 < Data.levels.size():
			Game.unlocked = level + 2
		if level < Data.levels.size() - 1:
			title = "level done! " + star_text(got)
			btn_text = "next level"
		else:
			title = "u beat the whole game!! " + star_text(got)
			btn_text = "yay"
	else:
		title = "oh no, try again"
		btn_text = "retry"
	Game.save_game()
	show_popup(title, btn_text, won)

func show_popup(title, btn_text, won):
	var dark = ColorRect.new()
	dark.color = Color(0, 0, 0, 0.5)
	dark.set_anchors_preset(Control.PRESET_FULL_RECT)
	dark.process_mode = Node.PROCESS_MODE_ALWAYS
	add_child(dark)

	var center = CenterContainer.new()
	center.set_anchors_preset(Control.PRESET_FULL_RECT)
	dark.add_child(center)

	var box = PanelContainer.new()
	center.add_child(box)

	var v = VBoxContainer.new()
	box.add_child(v)

	var lbl = Label.new()
	lbl.text = title
	lbl.add_theme_font_size_override("font_size", 36)
	lbl.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	v.add_child(lbl)

	var btn = Button.new()
	btn.text = btn_text
	btn.add_theme_font_size_override("font_size", 28)
	v.add_child(btn)

	btn.pressed.connect(func():
		get_tree().paused = false
		if won:
			get_tree().change_scene_to_file("res://scenes/levels.tscn")
		else:
			get_tree().reload_current_scene()
	)

func star_text(n):
	var s = ""
	for i in range(3):
		if i < n:
			s += "★"
		else:
			s += "☆"
	return s
	
func show_story_popup():
	var ch = Data.chapters[level]
	get_tree().paused = true
	
	var dark = ColorRect.new()
	dark.color = Color (0,0,0, 0.5)
	dark.set_anchors_preset(Control.PRESET_FULL_RECT)
	dark.process_mode = Node.PROCESS_MODE_ALWAYS
	add_child(dark)
	
	var center = CenterContainer.new()
	center.set_anchors_preset(Control.PRESET_FULL_RECT)
	dark.add_child(center)
	
	var box = PanelContainer.new()
	center.add_child(box)
	
	var v = VBoxContainer.new()
	box.add_child(v)
	
	var title = Label.new()
	title.text = ch["name"]
	title.add_theme_font_size_override("font_size", 32)
	title.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	v.add_child(title)
	
	var txt = Label.new()
	txt.text = Data.chef_name + ": " + ch["says"]
	txt.add_theme_font_size_override("font_size", 22)
	txt.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	txt.custom_minimum_size = Vector2(450, 0)
	v.add_child(txt)
	
	var btn = Button.new()
	btn.text = "lets cook!"
	btn.add_theme_font_size_override("font_size", 26)
	v.add_child(btn)
	
	btn.pressed.connect(func():
		dark.queue_free()
		get_tree().paused = false
	)
func pause_game():
	if not playing:
		return
	get_tree().paused = true
	
	var dark = ColorRect.new()
	dark.color = Color(0,0,0,0.5)
	dark.set_anchors_preset(Control.PRESET_FULL_RECT)
	dark.process_mode = Node.PROCESS_MODE_ALWAYS
	add_child(dark)
	
	var center = CenterContainer.new()
	center.set_anchors_preset(Control.PRESET_FULL_RECT)
	dark.add_child(center)
	
	var box = PanelContainer.new()
	center.add_child(box)
	
	var v = VBoxContainer.new()
	box.add_child(v)
	
	var lbl = Label.new()
	lbl.text = "paused"
	lbl.add_theme_font_size_override("font_size", 36)
	lbl.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	v.add_child(lbl)
	
	var resume = Button.new()
	resume.text = "resume"
	resume.add_theme_font_size_override("font_size", 26)
	v.add_child(resume)
	
	var quit = Button.new()
	quit.text = "quit level"
	quit.add_theme_font_size_override("font_size", 26)
	v.add_child(quit)
	
	resume.pressed.connect(func():
		dark.queue_free()
		get_tree().paused = false
	)
	quit.pressed.connect(func():
		get_tree().paused = false
		get_tree().change_scene_to_file("res://scenes/levels.tscn")
	)
func fly_coins(from):
	var start = from.global_position + from.size / 2
	var end = money_lbl.global_position
	for i in range(5):
		var coin = Label.new()
		coin.text = "$"
		coin.add_theme_font_size_override("font_size", 32)
		coin.add_theme_color_override("font_color", Color("f2b705"))
		coin.position = start + Vector2(randf_range(-20, 20), 0)
		add_child(coin)
		var t = create_tween()
		t.tween_interval(i * 0.06)
		t.tween_property(coin, "position", end, 0.5).set_trans(Tween.TRANS_QUAD).set_ease(Tween.EASE_IN)
		t.tween_callback(coin.queue_free)
		t.tween_callback(bump_money)
	
func bump_money():
	money_lbl.pivot_offset = money_lbl.size / 2
	var t = create_tween()
	t.tween_property(money_lbl, "scale", Vector2(1.3, 1.3), 0.06)
	t.tween_property(money_lbl, "scale", Vector2(1,1), 0.1)
	
func float_text(txt, from):
	var l = Label.new()
	l.text = txt
	l.add_theme_font_size_override("font_size", 26)
	l.add_theme_color_override("font_color", Color("2d6a4f"))
	l.position = from.global_position + Vector2(30, 0)
	add_child(l)
	var t = create_tween().set_parallel(true)
	t.tween_property(l, "position:y", l.position.y - 50, 0.8)
	t.tween_property(l, "modulate:a", 0.0, 0.8)
	t.tween_property(l, "modulate:a", 0.0, 0.8)
	
func streak_pop(n):
	var l = Label.new()
	l.text = "x" + str(n) + "STREAK!"
	l.add_theme_font_size_override("font_size", 56)
	l.add_theme_color_override("font_color", Color("e07a5f"))
	l.add_theme_color_override("font_outline_color", Color(1, 1, 1))
	l.add_theme_constant_override("outline_size", 10)
	add_child(l)
	var sz = l.get_minimum_size()
	l.position = Vector2(640, 220) - sz/2
	l.pivot_offset = sz/2
	l.scale = Vector2(0.3, 0.3)
	var t = create_tween()
	t.tween_property(l, "scale", Vector2(1.2, 1.2), 0.15)
	t.tween_property(l, "scale", Vector2(1,1), 0.1)
	t.tween_interval(0.4)
	t.tween_property(l, "modulate:a", 0.0, 0.3)
	t.tween_callback(l.queue_free)			
	
func make_boost_bar():
	for old in $BoostBar.get_children():
		old.queue_free()
	for b in Data.boost_info:
		var btn = Button.new()
		btn.text = b["name"] + "x" + str(Game.boosts_left)
		btn.add_theme_font_override((font-size, 18))
		if Game.boosts_left(b[key] = 0;
		btn.disabled = true
		btn.pressed.connect(func() use boost(b[key])))
		$BoostBar.add_child(btn)
func use_boost(key):
	if not playing:
		return
	if Game.boosts_left(key) <= 0:
		return
	Game.boosts[key] = Game.boosts_left(key) -1
	Game.save_game()
	
	if key == "freeze":
		freeze_left = 5.0
	elif key == "time":
		time_left += 15
	elif key == "chef":
		for st om $Stations.get_children():
			st.finish_now()
	
	make_boost_bar()
	
