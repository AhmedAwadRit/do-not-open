extends SceneTree
## Writes docs/WALKTHROUGH.md from the same solutions the tests play, so it cannot be out of date.
## godot --headless --path game --script res://tests/walkthrough.gd

const Rules := preload("res://core/game.gd")
const Book := preload("res://core/endings.gd")
const Words := preload("res://tests/words.gd")


func _initialize() -> void:
	var out := "# Walkthrough\n\nAll %d endings, spoiled. This file is written by `game/tests/walkthrough.gd` from the solutions the tests play. There is usually more than one way; this is one.\n\nA second of standing around is half a minute on the wall clock. A second of sitting down or hiding is %d minutes. Words in quotes are answers to pick. Unless it says otherwise, let the shift start properly first: opening the door in the first 20 seconds is an ending of its own.\n" % [Book.TOTAL, Rules.WAIT_MIN_PER_SEC]
	var words := Words.new()
	var drawer := ""
	for e: Dictionary in Book.LIST:
		if e.drawer != drawer:
			drawer = e.drawer
			out += "\n## %s\n\n%s\n\n| No. | Ending | How |\n|---|---|---|\n" % [drawer, e.blurb]
		out += "| %03d | %s | %s |\n" % [e.n, e.title, words.how(e.id)]
	var f := FileAccess.open(ProjectSettings.globalize_path("res://") + "../docs/WALKTHROUGH.md", FileAccess.WRITE)
	f.store_string(out)
	f.close()
	print("docs/WALKTHROUGH.md ", out.length(), " characters")
	quit()
