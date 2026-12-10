class_name TutorialConfig
extends Resource

## Checked in order; the first that matches an event plays.
@export var sequences: Array[TutorialSequence]
@export var default_speaker: TutorialSpeaker
## Whole uppercase words in dialogue text get these colours.
@export var glossary: Dictionary[String, Color]
## Ignores saved progress so every sequence plays again; for testing the tutorial.
@export var always_replay := false


func decorate(text: String) -> String:
	if glossary.is_empty():
		return text
	var pattern := RegEx.create_from_string("\\b(%s)\\b" % "|".join(PackedStringArray(glossary.keys())))
	var result := ""
	var cursor := 0
	for found in pattern.search_all(text):
		var word := found.get_string()
		result += text.substr(cursor, found.get_start() - cursor)
		result += "[color=#%s]%s[/color]" % [glossary[word].to_html(false), word]
		cursor = found.get_end()
	return result + text.substr(cursor)
