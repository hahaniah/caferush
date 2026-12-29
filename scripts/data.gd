extends Node

var recipes = {
	"burger": ["bun","patty","lettuce","tomato","cheese"],
	"salad": ["lettuce","tomato"],
	"slider": ["bun","patty"],
	"sandwich": ["bun","lettuce","tomato"],
	"fries": ["potato"],
	"soda": ["cola","ice"],
	"smoothie": ["berry","ice"],
	"cookie": ["dough"],
	"combo": ["bun","patty","potato","cola"]
}

var prices = {"soda": 6, "salad": 8, "fries": 9, "slider": 10, "cookie": 12, "sandwich": 14, "smoothie": 16, "burger": 22, "combo": 32}

var needs_station = {
	"patty": "pan",
	"tomato": "board",
	"lettuce": "board",
	"potato": "fryer",
	"berry": "blender",
	"dough": "oven"
}

var cook_times = {"pan": 3.0, "board": 2.0, "fryer": 4.0, "blender": 2.5, "oven": 5.0}

var levels = [
	{"goal": 50, "time": 75, "max_cust": 2, "rush": 1.0, "double": 0.0, "dishes": ["burger","slider","soda"]},
	{"goal": 90, "time": 80, "max_cust": 3, "rush": 1.0, "double": 0.0, "dishes": ["burger","slider","soda","salad","fries"]},
	{"goal": 150, "time": 90, "max_cust": 3, "rush": 1.1, "double": 0.2, "dishes": ["burger","slider","soda","salad","fries","sandwich","smoothie"]},
	{"goal": 220, "time": 100, "max_cust": 4, "rush": 1.2, "double": 0.3, "dishes": ["burger","slider","soda","salad","fries","sandwich","smoothie","cookie"]},
	{"goal": 320, "time": 110, "max_cust": 4, "rush": 1.3, "double": 0.4, "dishes": ["burger","slider","soda","salad","fries","sandwich","smoothie","cookie","combo"]}
]
var shop_items = [
	{"key": "patience", "name": "calm customers", "cost": 50},
	{"key": "tips", "name": "better tips", "cost": 60},
	{"key": "time", "name": "extra time", "cost": 80},
	{"key": "pan2", "name": "2nd pan", "cost": 120, "max": 1},
	{"key": "fast_pan", "name": "faster pan", "cost": 70},
	{"key": "fast_board", "name": "sharper knife", "cost": 50},
	{"key": "fast_fryer", "name": "better fryer", "cost": 70},
	{"key": "fast_blender", "name": "turbo blender", "cost": 60},
	{"key": "fast_oven", "name": "hotter oven", "cost": 90}
]

var chef_name = "Chef Pip"

var chapters = [
	{"name": "chapter 1: opening day", "says": "welcome to the cafe! our very first customers are lining up. take a deep breath and cook ur heart out!"},
	{"name": "chapter 2: word gets out", "says": "someone posted about us online and the line is getting longer. new dishes on the menu today!"},
	{"name": "chapter 3: lunch rush", "says": "lunch time!! these people are hungry and NOT patient. keep that streak going!"},
	{"name": "chapter 4: the food critic", "says": "a famous food critic just walked in. no pressure but shes watching every dish"},
	{"name": "chapter 5: grand finale", "says": "everyone in town wants a meal today. this is it chef, u got this!"}
]
var boost_info = [
	{"key": "freeze","name": "freeze", "cost": 40},
	{"key": "time", "name": "+15 sec", "cost": 50},
	{"key": "chef", "name": "instant cook", "cost": 60}
]
	
