extends SceneTree

func _initialize() -> void:
	call_deferred("_run")

func _run() -> void:
	var packed: PackedScene = load("res://scenes/cyber_ops.tscn")
	if packed == null:
		push_error("Cyber Ops scene failed to load.")
		quit(1)
		return
	var instance := packed.instantiate()
	if instance == null:
		push_error("Cyber Ops scene failed to instantiate.")
		quit(1)
		return
	root.add_child(instance)
	await process_frame
	if not is_instance_valid(instance):
		push_error("Cyber Ops UI did not remain alive after initialization.")
		quit(1)
		return
	instance.queue_free()
	print("WYZEN CYBER OPS: scene loaded and initialized.")
	quit(0)
