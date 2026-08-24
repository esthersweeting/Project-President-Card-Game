extends Area2D
signal clicked()
# Checks if area containing play_spaces has been clidked so game can take action if play_space has been clicked
func _input_event(viewport, event, shape_idx):
	if event is InputEventMouseButton \
	and event.button_index == MOUSE_BUTTON_LEFT \
	and event.is_pressed(): #If the playSpace is clicked, 
		emit_signal("clicked") #Tell the game class to call  _on_play_space_area_clicked()

