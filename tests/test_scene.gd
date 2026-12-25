extends SceneTree
## Checks the main scene and HUD on a fresh checkout, without editor import.

func _initialize() -> void:
	call_deferred("_check_scene")


func _check_scene() -> void:
	var packed := load("res://scenes/main.tscn") as PackedScene
	if packed == null:
		_fail("Main scene could not be loaded")
		return
	var arena := packed.instantiate()
	if arena == null:
		_fail("Main scene could not be instantiated")
		return
	var script := arena.get_script() as Script
	if script == null or not script.can_instantiate():
		arena.free()
		_fail("Main scene script could not be instantiated")
		return
	root.add_child(arena)
	if not is_instance_valid(arena.get("hud")):
		_fail("HUD initialization failed")
		return
	var hud: Label = arena.get("hud")
	if not hud.text.contains("ROBOT ARENA DUEL"):
		_fail("HUD title missing")
		return
	if not is_instance_valid(arena.get("camera")):
		_fail("Camera initialization failed")
		return
	print("Scene startup: main scene, script, HUD, camera passed")
	quit(0)


func _fail(message: String) -> void:
	push_error(message)
	quit(1)
