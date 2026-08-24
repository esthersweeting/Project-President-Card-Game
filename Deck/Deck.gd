extends Node2D
#card_constructor allows code in CardConstructor.gd to be read in this file
var card_constructor=preload("res://Constructors/CardConstructor.gd")
var cards: Array # This aray will store the 52 cards in a deck. It will be an array of card objects.

# Called when the node enters the scene tree for the first time.
func _ready():
	create_cards()
	

#Purpouse: to put the 52 standard playing cards in the array cards. All the clubbs then diamonds, then hearts 
#then spades will be appended in ascending order from 2 to ace.
#Calls: make in CardConstructor 
#Called in: _ready() in the deck scene
func create_cards():
	var suits: Array = ["C","D","H","S"] # each letter represents a suit, clubs diamonds etc.
	#Each string in ranks represents the rank of a card, 11 being a jack ,12 being a queen and 13 being a king. 
	# ranks is used to generate appropriate image codes without converting an integer to a string.
	var ranks: Array = ["2","3","4","5","6","7","8","9","10","11","12","13","1"] 
	var lowValue : int =2 #stores the lowest possible value of any card
	
	for i in range( suits.size()): # i reprents an index in suits, this loop loops through the four suits.
		for j in range (ranks.size()):# j represents an index in ranks and also the lowValue+j represents the value of the card being created
			var image_code: String = suits[i]+ranks[j]+".png" # image_code combines suit,rank and file extension for searching for png file
			cards.append(card_constructor.make(suits[i],ranks[j],j+lowValue,image_code)) #makes a card and adds it to cards
			$".".add_child(cards[i*ranks.size()+j]) #required for the game engine
			cards[i*ranks.size()+j].position=Vector2(i*200,j*75)

#Purpose: shuffling the cards, called from ready in Deck scene
func shuffle():
	for i in 52:
		var temp=cards[i] # Stores card is in cards[i] so not lost when overwritten
		var random: int=randi()%52 #Random number between 0 and 51 generated and stored in random
		cards[i]=cards[random]#This line and the line below swap the cards in cards[i] and cards[random]
		cards[random]=temp
		# Below Just for testing
		var pos: Vector2=cards[i].position
		cards[i].position=cards[random].position
		cards[random].position=pos
#Purpouse: Dividing cards evenly between players
#Called from: deal method in game class
#Parameters: _num_parts is the number of players got from size of players in game
#Returns: an array of evenly sized card arrays.
func split(_num_parts: int):
	var hands: Array # Array of the hands
	var remainders: int = (cards.size())%_num_parts #Stores the num of players needing extra cards
	var cards_per_hand: int = (cards.size())/_num_parts #Stores minimum number of cards in a hand ( some may have 1 extra card)
	var given_cards_count: int =0 # stores num of cards already in a hand.
	for i in remainders: # Loops through the players who get extra cards
		var temp: Array # Stores a hand before it's added to hands
		for j in cards_per_hand+1: #Loops though num of cards needed to put in hand.
			temp.append(cards[given_cards_count]) #adds a card to temp
			given_cards_count=given_cards_count+1 
		hands.append(temp)
	for i in _num_parts-remainders:  #Same as for i in remainders loop for rest of players 
		var temp: Array  # Stores a hand before it's added to hands
		for j in cards_per_hand: 
			temp.append(cards[given_cards_count])
			given_cards_count=given_cards_count+1
		hands.append(temp)
	return hands
		
# Creates cards with no texture,suit or rank and either a high or low value
func create_blank_card(_want_high: bool):# 
	if _want_high: # If a high card is wanted, make one with a high value
		return card_constructor.make("","",9223372036854775807,"") 
	return card_constructor.make("","",0,"") # Otherwise make one with the value 0
	


