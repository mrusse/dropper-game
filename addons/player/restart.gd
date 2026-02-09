extends Button

# Called when the node enters the scene tree for the first time.
func _ready() -> void:
	pass # Replace with function body.

func _on_pressed() -> void:
	var rng: RandomNumberGenerator = RandomNumberGenerator.new()
	rng.randomize()
	
	print("Generated new random seed for restart:", rng.seed)
	
	GameState.music_position = 0.0
	GameState.set_seed = rng.seed
	GameState.has_set_seed = true
	get_tree().reload_current_scene()
