@abstract
class_name OneTimeItem
extends Resource

@export var title: String = "Mysterious item"
@export_multiline var description: String = ""
@export var texture: Texture2D = null

@abstract
func use(round_screen: RoundScreen) -> bool
