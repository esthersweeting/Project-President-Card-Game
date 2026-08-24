extends Node2D
var slide_count: int=0#stores num of slide (corresponding to file name of its image)
var num_slides=15 #sotres num of slides
var file_path_n_name: String= "res://HowToPlay/slide"# path + first part of file name to slide images
var file_end: String=  ".png" # file extension for slide images

# Called when the node enters the scene tree for the first time.
func _ready():
	$Slide.texture=load(file_path_n_name+str(slide_count+1)+file_end)# Displays the first slide

#called when user presses the next button
func _on_next_pressed(): 
	slide_count=(slide_count+1)%(num_slides) # Moves onto next slide Mod option incase need to loop back to first slide at end
	$Slide.texture=load(file_path_n_name+ str(slide_count+1)+ file_end) #loads texture of next slide


func _on_back_pressed():
	slide_count=(slide_count+num_slides-1)%(num_slides) # goes to previous slide 
	$Slide.texture=load(file_path_n_name+ str(slide_count+1)+file_end) #sets image to previous slide's image
	



