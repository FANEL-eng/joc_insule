extends Node

var max_health: int = 100
var health: int = 100

var max_sword_uses: int = 20 
var sword_uses: int = 20

func reset() -> void:
	health = max_health
	sword_uses = max_sword_uses
