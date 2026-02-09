extends Node3D

@export var sign_material: StandardMaterial3D

const C1 := Color("#00F0F0")
const C2 := Color("#0000F0")
const C3 := Color("#F0A000")
const C4 := Color("#00F000")
const C5 := Color("#A000F0")
const C6 := Color("#F00000")

const PALETTE := [C1, C2, C3, C4, C5, C6]

var rng: RandomNumberGenerator = RandomNumberGenerator.new()

func _ready() -> void:
	rng.randomize()

	if rng.randf() <= 0.1:
		sign_material.albedo_color = PALETTE[rng.randi_range(0, PALETTE.size() - 1)]
	else:
		sign_material.albedo_color = C1
