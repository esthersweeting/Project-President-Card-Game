class_name PlayerConstructor
#Purpose: constructor for the Player class
#Called from _on_setup_screen_select_virtual_players(_players)
#Parameters: _name is the string to set the player's name attribute to
#Returns: constructed instance of Player
static func make(_name: String):
	var player_object=preload("res://Player/Player.gd").new()# Stores the Player object being created
	player_object.name=_name #Sets the new player constructor's name to the name given as an argument
	return player_object#


