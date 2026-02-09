extends LineEdit

func _ready():
	text_changed.connect(_on_text_changed)

func _on_text_changed(new_text: String) -> void:
	var filtered := ""

	for c in new_text:
		if c.is_valid_int() or c == "-":
			filtered += c

	if filtered != new_text:
		text = filtered
		caret_column = text.length()
