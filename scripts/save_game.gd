extends Node
## Autoload "SaveGame": salva dinheiro, distância e qualidade gráfica em user://save.json.
## No Android fica na pasta do app; na Web, no armazenamento do navegador (IndexedDB).

const PATH := "user://save.json"

var data := {"money": 0.0, "distance": 0.0, "quality": 1}


func _ready() -> void:
	load_game()


func load_game() -> void:
	if not FileAccess.file_exists(PATH):
		return
	var f := FileAccess.open(PATH, FileAccess.READ)
	if f == null:
		return
	var parsed = JSON.parse_string(f.get_as_text())
	if parsed is Dictionary:
		for k in data:
			if parsed.has(k):
				data[k] = parsed[k]


func save() -> void:
	var f := FileAccess.open(PATH, FileAccess.WRITE)
	if f == null:
		return
	f.store_string(JSON.stringify(data))


func add_distance(meters: float) -> void:
	data["distance"] = float(data["distance"]) + meters
	data["money"] = float(data["money"]) + meters * 0.1


func _notification(what: int) -> void:
	if what == NOTIFICATION_WM_CLOSE_REQUEST or what == NOTIFICATION_APPLICATION_PAUSED:
		save()
