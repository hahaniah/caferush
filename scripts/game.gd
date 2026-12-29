extends Node

var level = 0
var unlocked = 1
var bank = 0
var stars = [0,0,0,0,0]
var upg = {}
var boosts = {}
var show_story = false

func _ready():
	load_game()

func save_game():
	var d = {"unlocked": unlocked, "bank": bank, "stars": stars, "upg": upg, "boosts": boosts}
	var f = FileAccess.open("user://save.json", FileAccess.WRITE)
	f.store_string(JSON.stringify(d))

	

func load_game():
	if not FileAccess.file_exists("user://save.json"):
		return
	var f = FileAccess.open("user://save.json", FileAccess.READ)
	var d = JSON.parse_string(f.get_as_text())
	if d == null:
		return
	unlocked = int(d.get("unlocked", 1))
	bank = int(d.get("bank", 0))
	stars = d.get("stars", stars)
	upg = d.get("upg", {})
	boosts = d.get("boosts", {})

func upg_lvl(key):
	return int(upg.get(key, 0))
func boosts_left(key):
	return int(boosts.get(key, 0))
