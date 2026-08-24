class_name VirtualPlayerConstructor
#Purpose: constructor for the VirtualPlayer class
#Called from _on_setup_screen_select_virtual_players(_players)
#Parameters: _name is the string to set the player's name attribute to
#Returns: constructed instance of VirtualPlayer
static func make(_name: String,_level:int):
	# Stores the VirtualPlayer object being created+ creates virual player
	var virtual_player_object=preload("res://Player/VirtualPlayer.gd").new() 
	#sets the virtual player's name
	virtual_player_object.name=_name 
	virtual_player_object.level=_level
	return virtual_player_object

