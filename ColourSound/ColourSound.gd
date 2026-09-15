extends Node2D
var options_open: bool=false # Stores whether the colour options menu is open
var behind_z: int=-200
var front_z: int=29
#option_numbers, background_colours and rectangle_colours are all paralell arrays 
var option_numbers: Array=[1,2] # numbers found in the PlaySpaceBackground images before.png in filename
var background_colours: Array =["12411d","002E50"] #hex codes for background
var rectangle_colours: Array = ["277f23","00517C"]# hex codes for area under player hancs (colorRect in CardClickArea)
var sd_trk_arr: Array= [null,preload("res://ColourSound/game-music-loop-19-153393.mp3"),preload("res://ColourSound/save-as-115826.mp3")]
var sd_trk: int=0
var bg_col: int=1
var button_text:String= "Colour/ Sound"
var exit_text="Back to game"
signal update_playspaces(colour_option,rect_colour)

func _process(delta):
	pass

#Called when ColourSound button pressed 
func _on_colour_sound_pressed():
	if options_open:
		
		#Make the buttons for chosing the colour invisible
		$ColOption1.visible=false
		$ColOption2.visible=false
		
		options_open=false #Mark the colour option menu as closed
		$BackgroundColour.z_index=behind_z#put background behing game	
		
		$SoundOption1.visible=false
		$SoundOption2.visible=false
		$SoundOff.visible=false
		
		$ColourSound.text=button_text
		
	else:
		#Mak the buttons visible
		$ColOption1.visible=true
		$ColOption2.visible=true
		
		options_open=true#Mark colour option menu open
		$BackgroundColour.z_index=front_z# Put background forward to hide ga

		$SoundOption1.visible=true
		$SoundOption2.visible=true
		$SoundOff.visible=true
		
		$ColourSound.text=exit_text

func _on_col_option_2_pressed():
	$BackgroundColour.color=background_colours[1] #Set background colour to blue
	emit_signal("update_playspaces",option_numbers[1],rectangle_colours[1]) #Ask the game class to colour other objects
	bg_col=2
	print(bg_col)
	
func _on_col_option_1_pressed():
	$BackgroundColour.color=background_colours[0] # Set background to green
	emit_signal("update_playspaces",option_numbers[0],rectangle_colours[0])# Ask game class to colour other objects
	bg_col=1
	print(bg_col)
	

# The following three functions:
# Called: When the corresponding sound option button is pressed
#Pupose: Changes the sound track
func _on_sound_option_1_pressed():
	set_sound(1)

func _on_sound_option_2_pressed():
	set_sound(2)

func _on_sound_off_pressed():
	set_sound(0)

# Called: when the background music track ends
#Purpose: to play the track again so the music is on loop
func _on_music_player_finished():
	$MusicPlayer.play()
	
	
# Called: when one of the sound option buttons is pressed
# Purpose: To set the background music to a different track

func set_sound(_track_index: int): 
	$MusicPlayer.stream=sd_trk_arr[_track_index]
	$MusicPlayer.play()
	sd_trk=_track_index
	print(sd_trk)
