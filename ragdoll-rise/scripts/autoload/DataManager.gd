extends Node

const SAVE_PATH = "user://save_data.json"

func save():
	var data = GameState.save_data()
	var file = FileAccess.open(SAVE_PATH, FileAccess.WRITE)
	if file:
		file.store_string(JSON.stringify(data))
		file.close()
		print("Game saved.")

func load_save():
	if not FileAccess.file_exists(SAVE_PATH):
		print("No save file found.")
		return

	var file = FileAccess.open(SAVE_PATH, FileAccess.READ)
	if file:
		var json_text = file.get_as_text()
		file.close()
		var data = JSON.parse_string(json_text)
		if data:
			GameState.load_data(data)
			print("Game loaded.")
