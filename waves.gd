extends Node2D

var current_wave = 0


var waves = {
	1: {
		"enemies": {"ghoul": 8},
		"spawn_time": 5.5,
		"max_population": 6
	},
	2: {
		"enemies": {"ghoul": 12},
		"spawn_time": 5.2,
		"max_population": 8
	},
	3: {
		"enemies": {"ghoul": 16},
		"spawn_time": 5.0,
		"max_population": 10
	},
	4: {
		"enemies": {"ghoul": 20},
		"spawn_time": 4.8,
		"max_population": 12
	},
	5: {
		"enemies": {"duck": 75},
		"spawn_time": 3.5,
		"max_population": 20
	},

	6: {
		"enemies": {"ghoul": 20, "cultist": 3, "duck": 5},
		"spawn_time": 4.5,
		"max_population": 14
	},
	7: {
		"enemies": {"ghoul": 25, "cultist": 5, "duck": 6},
		"spawn_time": 4.2,
		"max_population": 16
	},
	8: {
		"enemies": {"ghoul": 30, "cultist": 6, "duck": 7},
		"spawn_time": 4.0,
		"max_population": 18
	},
	9: {
		"enemies": {"ghoul": 35, "cultist": 8, "duck": 8},
		"spawn_time": 3.8,
		"max_population": 20
	},
	10: {
		"enemies": {"duck": 95},
		"spawn_time": 3.2,
		"max_population": 25
	},

	11: {
		"enemies": {"ghoul": 30, "cultist": 10, "duck": 10},
		"spawn_time": 3.5,
		"max_population": 22
	},
	12: {
		"enemies": {"ghoul": 35, "cultist": 12, "duck": 12},
		"spawn_time": 3.3,
		"max_population": 24
	},
	13: {
		"enemies": {"ghoul": 40, "cultist": 15, "duck": 13},
		"spawn_time": 3.2,
		"max_population": 26
	},
	14: {
		"enemies": {"ghoul": 45, "cultist": 18, "duck": 15},
		"spawn_time": 3.0,
		"max_population": 28
	},
	15: {
		"enemies": {"duck": 120},
		"spawn_time": 2.9,
		"max_population": 30
	},

	16: {
		"enemies": {"ghoul": 40, "cultist": 20, "duck": 15},
		"spawn_time": 2.8,
		"max_population": 30
	},
	17: {
		"enemies": {"ghoul": 45, "cultist": 22, "duck": 15},
		"spawn_time": 2.6,
		"max_population": 32
	},
	18: {
		"enemies": {"ghoul": 50, "cultist": 25, "duck": 16},
		"spawn_time": 2.5,
		"max_population": 34
	},
	19: {
		"enemies": {"ghoul": 55, "cultist": 28, "duck": 16},
		"spawn_time": 2.4,
		"max_population": 36
	},
	20: {
		"enemies": {"duck": 150},
		"spawn_time": 2.6,
		"max_population": 35
	},

	21: {
		"enemies": {"ghoul": 60, "cultist": 35, "duck": 18},
		"spawn_time": 2.2,
		"max_population": 40
	},
	22: {
		"enemies": {"ghoul": 65, "cultist": 40, "duck": 18},
		"spawn_time": 2.1,
		"max_population": 42
	},
	23: {
		"enemies": {"ghoul": 70, "cultist": 45, "duck": 20},
		"spawn_time": 2.0,
		"max_population": 44
	},
	24: {
		"enemies": {"ghoul": 75, "cultist": 50, "duck": 20},
		"spawn_time": 1.9,
		"max_population": 46
	},
	25: {
		"enemies": {"duck": 185},
		"spawn_time": 2.3,
		"max_population": 40
	},

	26: {
		"enemies": {"ghoul": 80, "cultist": 55, "duck": 20},
		"spawn_time": 1.8,
		"max_population": 50
	},
	27: {
		"enemies": {"ghoul": 85, "cultist": 60, "duck": 22},
		"spawn_time": 1.7,
		"max_population": 52
	},
	28: {
		"enemies": {"ghoul": 90, "cultist": 65, "duck": 22},
		"spawn_time": 1.6,
		"max_population": 54
	},
	29: {
		"enemies": {"ghoul": 95, "cultist": 70, "duck": 24},
		"spawn_time": 1.5,
		"max_population": 56
	},
	30: {
		"enemies": {
			"duck": 120,
			"ghoul": 120,
			"cultist": 80
		},
		"spawn_time": 1.2,
		"max_population": 70
	},
}


func get_wave_data(wave_num):	
	if wave_num == null:
		current_wave += 1
		wave_num = current_wave
	
	if waves.has(wave_num):
		return waves[wave_num]
	return {}
