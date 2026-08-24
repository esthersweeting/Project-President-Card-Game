class_name CardConstructor 
#Purpouse to construct a card
#Called in: deck scene in createCards() method
#Parameters: _suit should be capital letter: C- clubs D- diamonds etc.
# rank should be string of number 1-13 corresponding to ace, 2,3...jack,queen king
#value should be int 2-14 2 of corresponding to cards 2-ace 
#Returns: A card object with the arguments as attributes

static func make(_suit: String, _rank:String, _value: int , _img_code: String): 
	var card_scene=preload("res://Card/card.tscn").instantiate() # card_scene stores an instance of card
	card_scene.suit=_suit #sets the card object's suit to _suit
	card_scene.rank=_rank #sets the card object's rank to _rank
	card_scene.value=_value #sets the card object's value to _value
	card_scene.img_code=_img_code #sets the card object's img_code to _img_code
	return card_scene

