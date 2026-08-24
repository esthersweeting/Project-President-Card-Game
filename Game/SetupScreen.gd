extends Node2D
var num_players:int # stores number of players in the game
var usernames: Array #stores players' usernames
var card_screen_locations: Array # locations of hand cards
var username_count: int=0 #Num of usernames input
var cards_per_row: int= 9 #for each hand
var y_distance_between: int = 100# verticall distance between cards
var y_offset_distance:int =370 # How far from the top to put hand
var x_distance_between: int = 110 # horizontal distance between cards
var x_offset_distance:int =70 # distance away from left of screen to put hand
var virtual_game:bool =false # is the game against the computer
var num_in_deck: int=52 # stores num of cards in game's deck
signal start(_players,_virtual)


#Purpose:stores user input from slider slider in num_players. Changes
#on screen instruction to "Enter your name" and deletes all the children of SelectNum
#Called :when button NumOk is pressed

func _on_num_ok_pressed():
	num_players=$SelectNum/NumPlayers.value #sets num_players as slider value
	$Instructions.text="Player "+str(username_count +1)+ " Enter Your Name" #Changes text in instructions label
	$".".remove_child($SelectNum) #Makes the slider, cover square and lots of labels disappear
	# Adds a location that is further along the screen for each card and makes a new row and starts from the left after 8 cards
	for i in num_in_deck/num_players+1:
		var x: int= x_distance_between*(i%cards_per_row)+x_offset_distance
		var y: int =y_offset_distance+y_distance_between*(i/cards_per_row)
		card_screen_locations.append(Vector2(x,y)) 
	

#Purpose: Gets text from EnterUsername, stores it in usernames, validdates to check entered username not null
#signals to inform game that setup inputs have all been given
# Called: when button NameOK is pressed
func _on_name_ok_pressed():
	if $SelectName/EnterUsername.text!="": # If there is text in EnterUsername - validates something's been entered
		usernames.append($SelectName/EnterUsername.text) #Add that text to usernames
		$SelectName/EnterUsername.text=""# Clear text from textbox
		username_count=username_count+1
		if not virtual_game:
			#Ask the next player for their name
			$Instructions.text="Player "+str(username_count +1)+ " Enter Your Name"
		#If enough names have been given - for playing the computer, only one is required
		if virtual_game or username_count==num_players:
			emit_signal("start",usernames,virtual_game)# calls _on_setup_screen_start in game object
	else:
		$Instructions.text="Error, Input a username" #Error message tells user they didn't enter usernname	
 


func _on_play_computer_pressed(): # If the user chanes whether they're playing the computer or a person
	if virtual_game==false: # If they had wanted to play people
		virtual_game=true# Set is to they're playing the computer
		$SelectNum/NumPlayers/PlayComputer.text= "Press to play against other people" # Make text in button appropriate
	else:# otherwise
		virtual_game=false #Mark game as not against computer
		$SelectNum/NumPlayers/PlayComputer.text= "Press to play against the computer" #make text appropriate
