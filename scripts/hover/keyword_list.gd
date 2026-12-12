class_name KeywordList
extends Resource

## Matched as whole, case-sensitive words.
@export var entries: Array[Keyword]

var _pattern: RegEx
var _by_word: Dictionary[String, Keyword] = {}


func decorate(text: String) -> String:
	var result := ""
	var cursor := 0
	for found in _matches(text):
		var word := found.get_string()
		result += text.substr(cursor, found.get_start() - cursor)
		result += "[color=#%s]%s[/color]" % [_by_word[word].color.to_html(false), word]
		cursor = found.get_end()
	return result + text.substr(cursor)


func _matches(text: String) -> Array[RegExMatch]:
	if _pattern == null:
		_compile()
	if _by_word.is_empty():
		return []
	return _pattern.search_all(text)


func _compile() -> void:
	for entry in entries:
		for word in entry.words():
			_by_word[word] = entry
	var words := _by_word.keys()
	# Longest first, so MAX CAP is matched before CAP gets the chance.
	words.sort_custom(func(a: String, b: String) -> bool: return a.length() > b.length())
	_pattern = RegEx.create_from_string("\\b(%s)\\b" % "|".join(PackedStringArray(words)))
