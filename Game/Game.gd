extends Node2D
var players :Array # stores the game's player objects
var deck =preload("res://Deck/deck.tscn").instantiate()
var card_slot_locations: Array #Stores where the cards in the player's hands should go.
var player_index:int # Stores the index of the player whose turn it is
var play_space: Array # Array of the places where cards are put
var top_card_num: int# stores the number of cards that has been played last turn
var top_card_val: int=0# Stores the value of the last card played
var last_player: int =-1 # Stores the index of the last player who played rather than passed
var empty_play_space : Array #paralell to play_space, stores whether each has a card in it
var high_filler_card=deck.create_blank_card(true) # card to replace hand cards when removed. High value so sorted to back
# True if last person to play not played again after it's their turn again so other players afterwards can play what they want.
# Normally when last player's cards been finished
var last_player_passed:bool=false 
var finished_cards:Array # Stores all the players' indexes who have finished their cards
var finished_cards_index: int =-1# points to the last item in finished_cards
var points_to_win: int =2# The number of points a player needs to win the game
var round_count: int=1 # Number of rounds
var how_to_play= preload("res://HowToPlay/how_to_play.tscn").instantiate() # Instance of how to play object
var custom_rules= preload("res://CustomRules/custom_rules.tscn").instantiate()# Instance of custom rules object
var reset_with_2:bool=false
var ace_val:int=14


#Called when the node enters the scene tree for the first time.
func _ready():

	add_child(how_to_play)# adds how to play as child node so it can appear on screen
	add_child(custom_rules)
	how_to_play.visible=false# hides how to play
	custom_rules.visible=false# hides custom rules
	
#Purpose: To use data from SetupScreen node to make array of Players (mostly VirtualPlayers)
#Calls: make() from both the PlayerConstructor and VirtualPlayerConstructor classes
#Called: when NameOk pressed - through _on_name_ok_pressed():
#Paramaters: _players contains aray of names of non-virtual players

func select_virtual_players():
	var player_constructor=preload("res://Constructors/PlayerConstructor.gd") #allows code in PlayerConstructor.gd to be read in this file
	#allows code in VirtualPlayerConstructor.gd to be read in this file
	var virtual_player_constructor=preload("res://Constructors/VirtualPlayerConstructor.gd")	
	var virtual_names: Array= [ "Daniel", "Eva", "Rachel", "Bob", "Dave", "Sarah"] # Stores names of virtual players
	var num_players: int =$SetupScreen.num_players# stores total number of players
	players.append(player_constructor.make($SetupScreen.usernames[0]) )# adds human player to players
	for i in num_players-1: #Loops through each virtual player
		players.append(virtual_player_constructor.make(virtual_names[i],1))# Adds computer players to players
	card_slot_locations=$SetupScreen.card_screen_locations
	remove_child($SetupScreen)
	
# Called: _on_setup_screen_start()
#Purpose: To create player objects for multipler game
	
func select_players():
	var player_constructor=preload("res://Constructors/PlayerConstructor.gd") #allows code in PlayerConstructor.gd to be read in this file
	
	var usernames: Array= $SetupScreen.usernames # Stores names of players
	var num_players: int =$SetupScreen.num_players# stores total number of players
	for i in num_players: 
		players.append(player_constructor.make(usernames[i]))# Adds players
	card_slot_locations=$SetupScreen.card_screen_locations # getting the places to put the cards from the setup screen before it's deleted
	remove_child($SetupScreen) #deleting the setup screen

# Purpose: Shuffles the cards and gives them to the players
#calls shuffle and split 
#Called from setup()
func deal():
	deck.shuffle()
	var hands: Array =deck.split(players.size()) # sets hands to an array of arrays of random cards
	for i in players.size(): #Loops through all their players
		players[i].hand=hands[i]# gives them their hand
		

#Purpouse: Sorts the cards into ascending order
#Called from setup and who_has_cards
#Parameters: _player_index is index of item in players. 
#This is an insertion sort style algorithm
func card_sort(_player_index):
	var player_hand: Array= players[_player_index].hand # Temporarily stores the player's hand
	for i in range(1,player_hand.size()):
		var temp_card= player_hand[i] # stores the card being compared so not overwritten
		var count: int =i-1 # Used for counting elements until smaller than temp_card
		# While loop compares items in player_hand until one is smaller than temp_card
		#also moves items along
		while player_hand[count].value>temp_card.value and count>=0: 
			player_hand[count+1]=player_hand[count] 
			count=count-1
			player_hand[count+1]=temp_card
	players[_player_index].hand=player_hand

#Called _on_setup_screen_start()	
#Respinsible for beginning a round including giving out appripriate cards to players and reseting the playSpaceds
# calls deal(), card_sort, swap_players(), reset_played()
func setup():
	deck.visible=true
	deal()
	for i in players.size():
		card_sort(i)
		players[i].has_cards=true
		finished_cards.append(null)
	swap_players()
	reset_played()

# Called: after the last username is input and the user selects OK
#Calls: setup(), swap_players(), select_players() or select_virtual_players()
#Purpose to setup the game including creating the players, dealing out the cards and hiding the SetupScreen
func _on_setup_screen_start(_players,_virtual):
	#Creating the playSpaces to go in play_space and positioning them
	var play_space_x_offset: int= 190 # distance between left of screen and first PlaySpace
	var play_space_gap: int =260 #Horizontal distance between PlaySpaces
	var play_space_y_offset:int =270# distance between top and PlaySpaces
	var num_play_spaces:int =4
	for i in num_play_spaces:
		play_space.append(load("res://PlaySpace/play_space.tscn").instantiate()) # create PlaySpace instance + add it to play_space
		add_child(play_space[i]) #add it as child node
		 #Positions PlaySpaces so they're evenly spaced
		play_space[i].position=Vector2(play_space_gap*i+play_space_x_offset,play_space_y_offset)
		empty_play_space.append(true)# 
	if _virtual: # If the user choses to play the computer
		select_virtual_players()
	else: #otherwise
		select_players()
	add_child(deck)
	setup() #deal the cards and display one player's cards on screen
	#Hiding the cards so you can't see the wrong player's underneath the current player's cards
	for i in deck.cards.size(): 
		deck.cards[i].visible=false
		
	#Making features such as the play button needed for gameplay but not setup visible
	$Pass.visible=true
	$Play.visible=true
	$CardClickArea.visible=true
	$PlaySpaceClickArea/CollisionShape2D.visible=true
	$CustomRulesScreen/CustomRulesSettings.visible=false
	# Put the first player's cards on screen
	player_index=players.size()-1
	swap_players()
	
	
# Used to change from one player to the next
#Called in the _on_play_pressed() and on_pass_pressed methods	
#Calls: full_reset_img(), tint(), and set_img() in PlaySpace
func swap_players():
	#Hiding the cards of the current player
	print("Screen")
	var time_start= Time.get_ticks_usec()# Records num of microseconds since game engine started
	
	for i in players[player_index].hand.size():
		players[player_index].hand[i].visible=false
	
	#Moving on to the next player and making their cards visible
	player_index=(player_index+1)%players.size()
	#Looping through each card in the new player's hand
	for i in players[player_index].hand.size():
		# Setting the positions to the right positions and makding the cards visible
		players[player_index].hand[i].position=card_slot_locations[i]
		players[player_index].hand[i].visible=true
		players[player_index].hand[i].set_img()
		players[player_index].hand[i].z_index=i# Staking the higher cards above lower ones where they overlap
	
	if player_index==last_player:
		top_card_num=0
		
	$PlayerName.text=players[player_index].name
	$ErrorMessages.text="Click the cards you want to play"
	#Marking all the playSpaces as empty
	for i in empty_play_space.size():
		empty_play_space[i]=true
		play_space[i].tint()
	# Resetinig the card images if the current player was the last to go
	if player_index==last_player:
		for i in play_space.size():
			play_space[i].full_reset_img()
	print(Time.get_ticks_usec()-time_start)		# Prints num of microseconds taken to run method
# Called: when the play button is pressed
# Calls: play(), who_has_cards(), swap_players(), card_sort() ,virtual_play() and setup()
# Also calls tint() and full_reset_img() in PlaySpace object
# Purpose, to pass on control to the next player after a valid move or wait for a user to make a valid move

func _on_play_pressed():
	# sets cards_to_play_on to cards in play_space if valid move, 
	#otherwise, it's set to null
	var cards_to_play_on= play() 
	#
	if cards_to_play_on!=null: 
		#Mark it as though the current player went
		last_player_passed=false # This means the last player didn't pass
		last_player=player_index# and the current player is the last to have played
		
		
		for i in play_space.size(): # loop through each PlaySpace in play_space
			if cards_to_play_on[i]!=null: # If there is a card in this PlaySpace
				play_space[i].card_to_play_on=cards_to_play_on[i] # Set the previous cards to the current cards
				play_space[i].tint() # tint to make cards look like player before's
			else:
				play_space[i].full_reset_img()# set the image to nothing
				play_space[i].card_to_play_on==null #set the previous card to nothing
			play_space[i].card=null	#set the current card to nothing
					
		who_has_cards(player_index) #Check if current player has cards+ sort player's cards
		swap_players()
		
		while players[player_index] is VirtualPlayer: # While current player is virutal
			card_sort(player_index) # sort their cards
			virtual_play() # make a computer move
			await get_tree().create_timer(2).timeout	 # wait 2 secs
			who_has_cards(player_index) # sort their cards
			swap_players()
		if finished_cards_index==players.size()-1 and (not end()): # If time for a new round
			setup() #set up new round
			
		
#Calls: put_card()
#Called: When CardClickArea is clicked
# Purpose: to put cards that have been clicked in the PlaySpaces
func _on_card_click_area_clicked():
	await get_tree().create_timer(0.001).timeout# Wait so cards will register clicks pre being checked if clicked
	var play_space_index=0 #Start from the first PlaySpace in play_space 
	
	#While the play_spaces are full
	while play_space_index<play_space.size() and empty_play_space[play_space_index]==false : 
		play_space_index=play_space_index+1 #move onto the next one
	if play_space_index<play_space.size():	# If there is an empty one
		for i in players[player_index].hand.size(): #Loop though the cards
			if players[player_index].hand[i].clicked==true: #Find the card that has been clicked
				players[player_index].hand[i].clicked=false# Mark it as not clicked
				put_card(play_space_index,i)# put it in a PlaySpace
				
	
# Called: When the PlaySpaceClickArea is clicked
#Calls:reset_play_space()
#Purpose: to empty card from PlaySpace in play_space if clicked
func _on_play_space_area_clicked():
	#Wait so it checks whether play_space has been clicked after play_space has logged click
	await get_tree().create_timer(0.001).timeout 
	for i in play_space.size(): #Loop through  sll PlaySpaces
		if play_space[i].clicked==true: # if  clicked
			play_space[i].clicked=false # mark  it as not clicked
			reset_play_space(i)# set it to how it was after last player's turn
			
# Calls: reset_play_spaces()
# Called by _on_play_pressed()
# Purpose: to validate player moves
# returns array of cards played or nothing if invalid move			
func play():
	var played: Array #stores acutal cards in play spaces
	var values: Array #paralell to player, stores values
	for i in 4: #Loop puts appropriate values in played+ filler 0s in values
		played.append(play_space[i].card)
		values.append(0)
	var value: int=0 #stores value of cards
	var card_count: int=played.size() #stores num of cards in the play_spaces
	#Checking which playSpaces have which cards in them
	for i in played.size(): # sets card_count and puts right data in values.
		if played[i]==null:
			card_count=card_count-1
		else:

			values[i]=played[i].value
	if card_count==0:
		$ErrorMessages.text="If you can't or don't want to play, press pass please"
		return null
	#Checking all cards have the same value
	for i in played.size():#both for loops loop through all the cards
		for j in values.size():
			#if statement checks that each value is either a filler or equal to other non filler.
			if not (values[i]==0 or values[j]==0 or  values[i]==values[j]):
				$ErrorMessages.text="Please play cards with the same value (eg. all threes)"
				reset_play_spaces()
				
				return null
			elif values[i]!=0:
				value=values[i]
	# If statement checks for valid move on other move, for player being able to go because they played last
	#for the player making the first move of the game or the person who could've started passing.
	if (value>top_card_val and card_count==top_card_num ) or last_player==player_index or last_player==-1 or last_player_passed or (value==2 and reset_with_2):
		#Loops through all the cards in the play space and player's hand. If any mathch then they're raplaced with blank cards
		for i in players[player_index].hand.size():	
			for j in played.size():
				if played[j]!=null and played[j].img_code==players[player_index].hand[i].img_code:
					players[player_index].hand[i]=high_filler_card
			
		top_card_val=value
		top_card_num=card_count	
	else:
		if card_count!=top_card_num:
			$ErrorMessages.text="Play a diffferent number of cards please"
			reset_play_spaces()
			return null
		$ErrorMessages.text=" Please play a larger card"
		reset_play_spaces()
		return null
	return played

#Called when pass button is pressed, 
#Calls swap_players(), reset_play_spaces(), reset_played(), card_sort(), virual_play(), setup() and who_has_cards()
#Purpose: passing control onto next player
func _on_pass_pressed():
	var played : bool = false
	for i in empty_play_space.size():
		if empty_play_space[i]==false:
			played=true
	if played:
		$ErrorMessages.text=" Your cards must be removed from the pile to pass"
		reset_play_spaces()
		
	else:
		swap_players()
		if player_index==last_player: # If the current player was the last to play
			reset_played()
			top_card_num=0
		while players[player_index] is VirtualPlayer: #While the player's are virtual 
			card_sort(player_index) # Sort the player's cards
			virtual_play() # Make a computer move
			await get_tree().create_timer(2).timeout# Wait 2 secs
			who_has_cards(player_index)# Check who has cards
			swap_players() 
		if finished_cards_index==players.size()-1 and (not end()): #If everyone has finished their cards but it's not time to end the game
			setup() # Setvup a new round
			
# Called by 	_on_pass_pressed(), _on_play_pressed(), virtual_play()
#Calls card_sort		
#Purpose: Checks if a given player whose index is passed into player index has cards left.
#If not it edits the finsed_cards variables
func who_has_cards(_player_index):
	card_sort(_player_index)
	# If the first card in the player's hand is a high filler card and the player is marked as having cards
	if players[_player_index].hand[0].value==high_filler_card.value and players[player_index].has_cards: #
		finished_cards_index=finished_cards_index+1 # Add one to the number of players who have finished their cards
		finished_cards[finished_cards_index]=_player_index# Store the index of the player who had finished their cards
		players[player_index].has_cards=false# Mark the player as having no cards
	
		
# Precondition, has to be called when there are at least two elements in finished_cards 
#called by _on_play_pressed() if all the players have finished their cards.
#Purpose checking if the game has been finished
func end():
	#Incrementing Scores
	players[finished_cards[0]].score=players[finished_cards[0]].score+2
	players[finished_cards[1]].score=players[finished_cards[1]].score+1
	
	#Checking is anyone has reached the number of points needed to win
	if players[finished_cards[1]].score>= points_to_win or players[finished_cards[0]].score>= points_to_win:
		
		# These three sections of code output the correct winner worked out by seeing who has the most points
		if players[finished_cards[1]].score>  players[finished_cards[0]].score:
			var temp: String =players[finished_cards[1]].name+" you win!"
			$ErrorMessages.text=temp
		elif players[finished_cards[1]].score<  players[finished_cards[0]].score:
			var temp: String =players[finished_cards[0]].name+" you win!"
			$ErrorMessages.text=temp
		else:
			var temp: String = players[finished_cards[0]].name+ " and "+players[finished_cards[1]].name+" You both win!"
			$ErrorMessages.text=temp
		finished_cards_index=-1
		return true
	#If nobody has won, move onto the next round, mark nobody as having finsihed their cards and set up the next round
	else:
		round_count=round_count+1
		finished_cards_index=-1
		for i in players.size()-1:
			finished_cards[i]=null
		return false
		
# Called in setup() and end _on_pass_played()
#Precondition - must be called after play_space contains PlaySpaces
#Completely clears all play spaces to what they were like when instantiated
func reset_played():
	last_player_passed=true 
	for i in play_space.size(): 
		play_space[i].full_reset_img()# Set image to background image
		play_space[i].card_to_play_on=null # Remove previous card from PlaySpace
		play_space[i].card=null # Remove card from PlaySpace
		play_space[i].untint()# Remove blue tint marking card as other players
			
	top_card_num=0 # There are now no cards in the PlaySpaces
	top_card_val=0# Therefore the highest value in them is nothing
	
# Calls: reset_img() and tint in PlaySpace class
# Called by: reset_play_spaces() and _on_play_space_area_clicked()
#Purpose: to set the attributes of a play space to how they were before current player's turn 
#Parameters: _index is and index of play_space 
func reset_play_space(_index):
	if empty_play_space[_index]==false: #if the play space has been clicked and isn't empty
			empty_play_space[_index]=true #Mark PlaySpace as empty
			play_space[_index].reset_img() #Put its texture back to how it was before current player had turn
			play_space[_index].card.visible=true # Makes the card reappear in player's hand
			play_space[_index].card=null # Clears the card from the PlaySpace
			play_space[_index].tint() # Retints the PlaySpace to indicate that the card in the PlaySpace doesn't belong to current player

#Calls: reset_play_spaces
#Called by: on_pass_pressed, on_play_pressed
#Purpose: resets PlaySpace attributes to how they were before current player's turn
func reset_play_spaces(): 
	await get_tree().create_timer(1.5).timeout # Leaves a bit of time for the user to procces that the cards have been removed
	for i in play_space.size(): 
		reset_play_space(i)
		

# Called: When Exit_HowToPlay button is clicked
#Purpouse: showing the how to play tutorial

func _on_exit_how_to_play_pressed():
	var button_text: String= "How To Play" # Stores the Exit_HowToPlay button's text for opening the menu
	var exit_button_text: String="Back To Game"# Stores text for closing menu

	if how_to_play.visible==true: #If the how to play menu is open
		# Close the how to play menu ie.
		$HowToPlayItems/MouseBlockRect.visible=false # Allow mouse clicks to other objects
		how_to_play.visible=false# And hide it
		$HowToPlayItems/Exit_HowToPlay.text= button_text# And chang the button's text to how to play
		
	else:
		$HowToPlayItems/MouseBlockRect.visible=true # Block mouse clicks to other objects
		how_to_play.visible=true # Let the user to see other how to play options
		$HowToPlayItems/Exit_HowToPlay.text=exit_button_text # Update button text to return to game


# Calls card_sort, put_card, reset_played
#Called by _on_pass_pressed(), _on_play_pressed()
#Purpose: Making computer moves
# Precondition: must be called when the current player is a virtualPlayer
				
func virtual_play():
	await get_tree().create_timer(1).timeout
	card_sort(player_index) # Sorts the current player's hand
	
	if player_index==last_player:
		reset_played() # Resets the playSpaces so nothing is in them if the player whose turn it is was the last to go
	if  players[player_index].level==0 :
		
		var can_go:bool = false # Stores whether a valid move has been identified
		if top_card_num==0 and 	players[player_index].hand[0].value<high_filler_card.value:#If no cards in PlaySpaces and the player has cards
			can_go=true
			last_player=player_index#Mark current player as the last to have gone
		
			top_card_val=players[player_index].hand[0].value #Value of top card is same as first card in player's hand
			play_space[0].card_to_play_on=players[player_index].hand[0]
			put_card(0,0) # Puts the first card in player's handd in first playSpace
			players[player_index].hand[0]=high_filler_card # Overwrites the card played with a blank one that will sort to the end of the hand
			top_card_num=1 #Mark so future moves know there is one card to play on
			last_player_passed=false 
		
			await get_tree().create_timer(3).timeout # Wait 3 secs so user can acknowledge virtual move
			card_sort(player_index)# Sort the current player's hand 
			
		else: # If the player has no cards or not enough people have passed
			for i in players[player_index].hand.size()-top_card_num: #Loop through all the cards in the hand
				var value: int =players[player_index].hand[i].value # Store the value of the current card
				var count: int =i # count is the index of the card which could be played
				# Count cards of the same value until the same number of cards has been found as in the PlaySpaces
				#and ignore any high_filler_card cards
				while count-i < top_card_num and players[player_index].hand[i].value>top_card_val and value>top_card_val and players[player_index].hand[count].value==value and value<high_filler_card.value:
					count=count+1
			
	
				if count-i==top_card_num and value<high_filler_card.value: #If there are enough cards of the right value
					last_player=player_index # Mark current player as last to have played
					count=count-1 # decrement count to point to highest index of card that'll be played
		
					for j in top_card_num: # While not enough cards put in PlaySpaces
						put_card(j,count)# put card pointed to by count in the next PlaySpace
						play_space[j].card_to_play_on=players[player_index].hand[count]
						players[player_index].hand[count]=high_filler_card # Replace the card in the hand with a filler
						count=count-1# Move on to the card below that in the hand
					top_card_val=value
					await get_tree().create_timer(3).timeout #Wait 3 secs
					card_sort(player_index)# Move onto next lowest card
					
					break# Once a suitable move found break from loop		
									
	elif players[player_index].level==1:
		if top_card_num==0 and 	players[player_index].hand[0].value<high_filler_card.value:#If no cards in PlaySpaces and the player has cards
			last_player=player_index#Mark current player as the last to have gone		
			var count: int=0
			var value=	players[player_index].hand[0].value # Set value to value of current player's first card
			while players[player_index].hand[count].value==value and count<play_space.size(): # While the cards are all of the same value
				put_card(count,count)# Put them in playSpaces
				play_space[count].card_to_play_on=players[player_index].hand[count]
				players[player_index].hand[count]=high_filler_card # Overwrites the card played with a blank one that will sort to the end of the hand
				count=count+1
			top_card_num=count #Mark so future moves know there is cards to play on
			top_card_val=value 
			last_player_passed=false 
			 
		else: # If the player has no cards or not enough people have passed
			var extra_val:int=0 # The highest value where the player has more cards of that value than there are in the playSpaces
			
			for i in players[player_index].hand.size()-top_card_num: #Loop through all the cards in the hand
				var value: int =players[player_index].hand[i].value # Store the value of the current card
				var count: int =i # count is the index of the card which could be played
				# Count cards of the same value and ignore any high_filler_card cards
				if value>extra_val  and value<high_filler_card.value and value>top_card_val and players[player_index].hand[i].value>top_card_val :
					while count<players[player_index].hand.size() and players[player_index].hand[count].value==value:
						count=count+1
				
				if count-i>top_card_num: #If there are too many cards
					extra_val=value #Mark the card's value as the lowest value with too many cards
			
	
				elif count-i==top_card_num and value<high_filler_card.value: #If there are enough cards of the right value
					last_player=player_index # Mark current player as last to have played
					count=count-1 # decrement count to point to highest index of card that'll be played
					for j in top_card_num: # While not enough cards put in PlaySpaces
						play_space[j].card_to_play_on=players[player_index].hand[count]
						put_card(j,count)# put card pointed to by count in the next PlaySpace
						players[player_index].hand[count]=high_filler_card # Replace the card in the hand with a filler
						count=count-1# Move on to the card below that in the hand
					top_card_val=value
					await get_tree().create_timer(3).timeout #Wait 3 secs
					card_sort(player_index)# Move onto next lowest card
				
					break# Once a suitable move found break from loop				
	
				
# Called: called in _on_card_area_clicked() and also io virtual_play() 
#Calls: set_texture and untint() in PlaySpace class
#Purpose to put a card in a play_space
#Parameters: _play_space_index is an index in play_space
func put_card(_play_space_index: int, _hand_index: int):
	var path: String ="res://CardPictures/" # stores file path to card pngs
	play_space[_play_space_index].card=players[player_index].hand[_hand_index] # Sets the card in play_space to the current card
	players[player_index].hand[_hand_index].visible=false	# Hides the card in the hand
	# Makes the PlaySpace's texture look like the card
	play_space[_play_space_index].set_texture(path+players[player_index].hand[_hand_index].img_code)
	empty_play_space[_play_space_index]=false # Marks the PlaySpace as full
	play_space[_play_space_index].untint() #Removes tint that indicates card isn't current player's
	
# called: when cColourSoundSettings button is pressed 
# Purpouse, makes the colour buttons visible
func _on_colour_sound_pressed():
	$ColourSound/ColOption1.visible=true
	$ColourSound/ColOption2.visible=true


#Called: when one of the colour buttons withing ColourSoundsSettings is pressed
#Calls: get_texture() and set_texture() in plauSpace object
#Purpose: to change the playSpaces from blue to red.
# Parameters : rect_colours is a string hex code, colour opt is an int that links to a file in PlaySpaceBackground
func _on_colour_sound_settings_update_playspaces(colour_opt,rect_colours):
	var extension: String= ".png"
	var path: String= "res://PlaySpace/PlaySpaceBackground"
	$CardClickArea/ColorRect.color=rect_colours # Changes colour of rectangle behind hand to rect_colours
	for i in play_space.size():
		play_space[i].img=path+str(colour_opt)+extension # Sets img to different file for when reset_img() and full_reset_img() called in PlaySpace class
		
		if play_space[i].get_texture()==load(path+str(colour_opt%2+1)+extension ): # If the current texture is the other colour not a card
			play_space[i].set_texture(play_space[i].img) # Set the texture of the card_img to the new background texture

#Called: when the reset with two button in custom rules is pressed
func _on_custom_rules_settings_pressed():
	var front:int =29
	var back:int =-200
	var button_text: String= "Custom Rules" # Stores the text for opening the options
	var exit_button_text: String="Back To Game"# Stores text for closing menu
	if custom_rules.visible==true: #If the custom rules options screen is open
		# Close the screen ie.
		$ColourSoundSettings/BackgroundColour.z_index=back # Allow mouse clicks to other objects
		custom_rules.visible=false# And hide it
		$CustomRulesScreen/CustomRulesSettings.text= button_text# And chang the button's text to how to play
		
	else:
		$ColourSoundSettings/BackgroundColour.z_index=front# Block mouse clicks to other objects
		custom_rules.visible=true # Let the user to see other how to play options
		$CustomRulesScreen/CustomRulesSettings.text=exit_button_text # Update button text to return to game
	reset_with_2=custom_rules.checked
