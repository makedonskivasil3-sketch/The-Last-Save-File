extends SceneTree
## Records the key-art loop (scenes/keyart_loop.tscn) at the painting's own
## size, exactly one loop long, frame 0 = 0 s. Use tools/render_keyart_loop.sh.

const FPS := 30
const LOOP := 8.0
const SIZE := Vector2i(1344, 752)

var _frame := 0
var _mat: ShaderMaterial


func _initialize() -> void:
	root.content_scale_mode = Window.CONTENT_SCALE_MODE_DISABLED
	root.size = SIZE
	DisplayServer.window_set_size(SIZE)
	var scene: Control = load("res://scenes/keyart_loop.tscn").instantiate()
	root.add_child(scene)
	_mat = scene.get_node("Art").material
	_mat.set_shader_parameter("clock", 0.0)


func _process(_delta: float) -> bool:
	_mat.set_shader_parameter("clock", float(_frame) / FPS)
	_frame += 1
	return _frame > int(LOOP * FPS)
