extends Area2D

signal clicked()

# tells game node when player's hand area has been clicked
#This is in case a card has been clicked to check a move. 
#leads to _on_card_click_area_clicked(): being called in game node

func _input_event(viewport, event, shape_idx):
	if event is InputEventMouseButton \
	and event.button_index == MOUSE_BUTTON_LEFT \
	and event.is_pressed(): # if area is clicked
		emit_signal("clicked")# tell the game node to execute _on_card_click_area_clicked():
		
