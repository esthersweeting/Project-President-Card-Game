extends Node2D
var suit : String # Stores letter representation of suit eg. C for clubs
var rank : String #Stores nums representing card's value 2- 14 for 2 to ace
var value : int # Stores int values of ranks
var img_code: String# File name of the card in CardPictures folder with appropriate suit + rank
var clicked: bool= false# true if card been clicked and click not dealt with (in this project by game scene)
# Stores file path to images. The full route to an image is img_location then img_code
var img_location: String="res://CardPictures/"


# sets the picture of the card to the correct picture given in img_code
func set_img():
	$Image.texture=load(img_location+img_code)
# Returns the image's texture
func get_texture():
	return $Image.texture
