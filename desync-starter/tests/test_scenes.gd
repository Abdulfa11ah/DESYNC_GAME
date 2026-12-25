extends RefCounted

func test(t) -> void:
	var scenes: Array[String] = []
	_scan("res://", scenes)
	for path in scenes:
		var asset: PackedScene = load(path)
		t.check(asset != null and asset.can_instantiate(), "scene " + path)
		if asset:
			var instance := asset.instantiate()
			t.root.add_child(instance)
			for collider in instance.find_children("*","CollisionShape2D",true,false):
				var shape: CollisionShape2D = collider
				var aligned := shape.global_transform.x.is_equal_approx(Vector2.RIGHT) and shape.global_transform.y.is_equal_approx(Vector2.DOWN)
				t.check(aligned and shape.shape is RectangleShape2D and shape.shape.get_rect().has_area(), "axis-aligned shape " + str(shape.get_path()))
			for layer in instance.find_children("*","TileMapLayer",true,false):
				t.check(not layer.collision_enabled and not layer.get_used_cells().is_empty(), "visual layer " + path)
				for cell in layer.get_used_cells():
					if not layer.get_cell_tile_data(cell):
						t.check(false, "invalid atlas region %s %s" % [path,cell])
			instance.free()
	print("Loaded ", scenes.size(), " scenes")

func _scan(path: String, result: Array[String]) -> void:
	for file in DirAccess.get_files_at(path):
		if file.ends_with(".tscn"):
			result.append(path.path_join(file))
	for dir in DirAccess.get_directories_at(path):
		if not dir.begins_with("."):
			_scan(path.path_join(dir), result)
