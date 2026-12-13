class_name LevelData
extends RefCounted
## Central metadata registry for Tiny Delivery's 5 worlds.

const LEVELS := [
	{
		"index": 1,
		"name": "Green Village",
		"subtitle": "Tutorial Town",
		"scene_path": "res://scenes/levels/Level1_GreenVillage.tscn",
		"bgm": "village",
		"accent_color": Color("#4ab85d"),
		"timed": false,
		"time_limit": 180.0,
		"star_2_time": 95.0,
		"star_3_time": 55.0,
		"description": "Sunny meadows, cozy cottages, and 3 friendly deliveries to learn the ropes!",
	},
	{
		"index": 2,
		"name": "Forest Town",
		"subtitle": "Woodland Bridges",
		"scene_path": "res://scenes/levels/Level2_ForestTown.tscn",
		"bgm": "forest",
		"accent_color": Color("#2d8a56"),
		"timed": true,
		"time_limit": 130.0,
		"star_2_time": 45.0,
		"star_3_time": 70.0,
		"description": "Navigate dense pine paths, cross wooden river bridges, and deliver 4 parcels!",
	},
	{
		"index": 3,
		"name": "Snowy City",
		"subtitle": "Slippery Streets",
		"scene_path": "res://scenes/levels/Level3_SnowyCity.tscn",
		"bgm": "snow",
		"accent_color": Color("#4aa6d8"),
		"timed": true,
		"time_limit": 135.0,
		"star_2_time": 45.0,
		"star_3_time": 70.0,
		"description": "Watch your footing on icy roads and dodge snowplows across 4 winter deliveries!",
	},
	{
		"index": 4,
		"name": "Desert Town",
		"subtitle": "Oasis Routes",
		"scene_path": "res://scenes/levels/Level4_DesertTown.tscn",
		"bgm": "desert",
		"accent_color": Color("#e0983b"),
		"timed": true,
		"time_limit": 150.0,
		"star_2_time": 45.0,
		"star_3_time": 75.0,
		"description": "Weave around prickly cacti and desert traffic along 4 long canyon routes!",
	},
	{
		"index": 5,
		"name": "Royal City",
		"subtitle": "The King's Express",
		"scene_path": "res://scenes/levels/Level5_RoyalCity.tscn",
		"bgm": "royal",
		"accent_color": Color("#9b59d6"),
		"timed": true,
		"time_limit": 165.0,
		"star_2_time": 45.0,
		"star_3_time": 80.0,
		"description": "Dash through the grand marble plaza and deliver the final royal parcel to the King!",
	},
]


static func get_level(index: int) -> Dictionary:
	for lvl in LEVELS:
		if int(lvl["index"]) == index:
			return lvl
	return LEVELS[0]
