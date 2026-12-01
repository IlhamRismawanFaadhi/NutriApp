extends LineEdit


var caret: bool = true:
	set(value):
		if caret != value:
			caret = value
			if caret :
				secret = false
				$VisibleButton/Enable.visible = true
				$VisibleButton/Disable.visible = false
			else:
				secret = true
				$VisibleButton/Enable.visible = false
				$VisibleButton/Disable.visible = true

func _on_visible_button_pressed() -> void:
	if caret == false:
		caret = true
		
	else:
		caret = false
		
