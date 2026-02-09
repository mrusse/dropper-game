extends TextureButton

func _ready() -> void:
	pass

func _on_pressed() -> void:
	var settings_panel := $"../SettingsPanel" as Panel
	if settings_panel.visible == true:
		settings_panel.visible = false
		$"../MusicIcon".visible = false
		$"../ControlsPanel".visible = false
		$"../InfoPanel".visible = false
		$"../SFXIcon".visible = false
		$"../MusicVolumeBar".visible = false
		$"../SFXVolumeBar".visible = false
	else:
		settings_panel.visible = true
		$"../MusicIcon".visible = true
		$"../ControlsPanel".visible = true
		$"../InfoPanel".visible = true
		$"../SFXIcon".visible = true
		$"../MusicVolumeBar".visible = true
		$"../SFXVolumeBar".visible = true	
