extends CanvasLayer

func show_overlay(text: String) -> void:
	visible = true
	$ColorRect/GameOverText.text = text

func hide_overlay() -> void:
	visible = false
