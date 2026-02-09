extends MeshInstance3D

@export var arrow_material: StandardMaterial3D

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
	arrow_material.albedo_color = PALETTE[rng.randi_range(0, 5)]
	pass
