extends Area2D
var clicked: bool=false # true if playSpace been clicked and click not dealt with (in this project by game scene)
var card_to_play_on=null # last card played that player must go on
var card=null # current player's card which can be taken in or out after playSpace clicked (see _on_play_space_area_clicked() in game scene)
var tinted: bool=false # stores whether BlueTint rect if visible or not
var img: String = "res://PlaySpace/PlaySpaceBackground1.png" # Stores the file path to img shown in TextureRect when no card is there
var path_to_cards: String = "res://CardPictures/" # File path to card pngs

#Function detects when playSpace been clicked
func _input_event(viewport, event, shape_idx):
	if event is InputEventMouseButton \
	and event.button_index == MOUSE_BUTTON_LEFT \
	and event.is_pressed():# If clicked
		clicked=true# Mark playSpace as clicked

# Called when the node enters the scene tree for the first time.
func _ready():
	$TextureRect.texture=load(img) # sets the image to img

#sets TextureRect's texture to whatever passed in as argument
func set_texture(_texture):
	$TextureRect.texture=load(_texture)
	
	
# called in the game object when  _on_play_space_area_clicked() is run and clicked=true
func reset_img():
	if card_to_play_on==null:# If no card to play on 
		$TextureRect.texture=load(img)# set textureRect's texture to img
	else:
		$TextureRect.texture=load(path_to_cards+card_to_play_on.img_code)# set textureRect's texture to card_to_play_on's image

#puts the image back to the godot icon rather than just the previous card
func full_reset_img():
	$TextureRect.texture=load(img)

#makes the rectangle visible, if it's being put over another card
func tint():
	if card_to_play_on!=null: #if there is a card to play on
		$BlueTint.visible=true #make BlueTint visible

# hides BlueTint
func untint():
	$BlueTint.visible=false

#returns  TextureRect's texture for access from other scenes
func get_texture():
	return	$TextureRect.texture
