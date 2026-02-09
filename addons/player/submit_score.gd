extends Button

@onready var score_request: HTTPRequest = get_tree().get_first_node_in_group("score_request") as HTTPRequest

func _on_pressed() -> void:
	var score_label := get_tree().get_first_node_in_group("score_label") as Label
	var name_box := $"../Name Text" as LineEdit
	if name_box.text != "":
		submit_score(name_box.text, score_label.text.replace("Distance: ", "").replace("m", ""))
		name_box.text = ""
	Input.set_mouse_mode(Input.MOUSE_MODE_VISIBLE)
	release_focus()

func submit_score(player_name: String, score: String) -> void:
	var url := Config.server_base_url + "/api/score"
	var block_spawner := get_tree().get_first_node_in_group("block_spawner") as Node3D

	var payload := {
		"player_name": player_name,
		"score": score,
		"seed": str(block_spawner.rng.seed),
		"datetime": Time.get_datetime_string_from_system(true)
	}

	var json := JSON.stringify(payload)
	var headers := PackedStringArray(["Content-Type: application/json"])

	var err := score_request.request(url, headers, HTTPClient.METHOD_POST, json)
	if err != OK:
		push_error("Score submit request failed to start: %s" % err)

func _ready() -> void:
	score_request.request_completed.connect(on_score_request_completed)

func on_score_request_completed(result: int, response_code: int, headers: PackedStringArray, body: PackedByteArray) -> void:
	var text := body.get_string_from_utf8()
	print("submit result=", result, " code=", response_code, " body=", text)
