class_name TutorialSpeaker
extends Resource

@export var display_name := "???"
@export var name_color := Color("ffdaed")
## Without a portrait the dialogue box shows the first letter of the name.
@export var portrait: Texture2D
@export_range(0.5, 2.0) var voice_pitch := 1.0
