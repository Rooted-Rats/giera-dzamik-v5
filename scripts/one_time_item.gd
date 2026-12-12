@abstract
class_name OneTimeItem
extends Resource

@export var title: String = "Mysterious item"
@export_multiline var description: String = ""
@export_multiline var flavor: String
@export var texture: Texture2D = null

func hover_info() -> HoverInfo:
	return HoverInfo.new(title, description, flavor)

@abstract
func use(round_screen: RoundScreen) -> bool
