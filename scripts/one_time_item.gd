@abstract
class_name OneTimeItem
extends Resource

@export var title: String = "Mysterious item"
@export_multiline var description: String = ""
@export var texture: Texture2D = null
@export var price: int = 5

@abstract
func use(round_screen: RoundScreen) -> bool
