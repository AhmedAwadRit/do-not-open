extends Node
## Photographs every pocket item into assets/icons. Run it, then import again.
func _ready() -> void:
	Store.ephemeral = true; var m: Node = load("res://main.tscn").instantiate(); m.testing = true; add_child(m)
	while m.mode == m.LOADING: await get_tree().process_frame
	DirAccess.make_dir_recursive_absolute(ProjectSettings.globalize_path("res://assets/icons")); await m.ui.photograph(m.room, self)
	for id: String in m.ui.icons: (m.ui.icons[id] as ImageTexture).get_image().save_png("res://assets/icons/%s.png" % id)
	print("icons ", m.ui.icons.size()); get_tree().quit()
