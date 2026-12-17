extends RefCounted

const INITIAL: = {
	"day": 1, "minute": 1090.0, "health": 100, "honour": 0, 
	"trust": 0, "reputation": 0, "food": 1, "bandages": 0, 
	"battery": 0, "memory": "", "radio": false, "escaped": false, 
	"aid": false, "loot": [], "dead": [], "x": 230.0, "y": 615.0
}

var data: Dictionary = INITIAL.duplicate(true)

func advance(minutes: float) -> void :
	data.minute += minutes
	while data.minute >= 1440.0:
		data.minute -= 1440.0
		data.day += 1

func decide(share: bool) -> bool:
	if data.memory != "" or (share and data.food < 1):
		return false
	if share:
		data.food -= 1
		data.honour += 2
		data.trust += 2
		data.reputation += 1
		data.memory = "partilhou"
	else:
		data.honour -= 1
		data.trust -= 2
		data.reputation -= 1
		data.memory = "recusou"
	return true

func take(id: String, item: String) -> bool:
	if id in data.loot:
		return false
	data.loot.append(id)
	data[item] += 1
	return true

func heal() -> bool:
	if data.health >= 100 or data.health <= 0 or data.bandages <= 0:
		return false
	data.health = mini(100, data.health + 40)
	data.bandages -= 1
	return true

func repair() -> bool:
	if data.radio or data.battery <= 0:
		return false
	data.battery -= 1
	data.radio = true
	return true

func escape() -> bool:
	if not data.radio or data.escaped:
		return false
	data.escaped = true
	data.reputation += 2 if data.trust > 0 else 1
	return true

func restore(saved: Dictionary) -> void :
	data = INITIAL.duplicate(true)
	for key in INITIAL:
		if saved.has(key):
			data[key] = saved[key]
