class_name NodePool
extends Node2D

## Genel amaçlı nesne havuzu (object pool).
## Havuzlanan düğümler isteğe bağlı olarak `reset_for_pool()` ve `activate_from_pool()`
## metodlarını tanımlayabilir.

@export var scene: PackedScene
@export var initial_size: int = 16
@export var max_size: int = 256

var _available: Array[Node] = []
var _active: Array[Node] = []


func _ready() -> void:
	if scene != null:
		prewarm(initial_size)


func prewarm(count: int) -> void:
	if scene == null:
		push_warning("NodePool: scene atanmadığı için ön üretim yapılamadı.")
		return
	var target: int = mini(count, max_size)
	while _available.size() + _active.size() < target:
		var node: Node = _create_instance()
		_deactivate_node(node)
		_available.append(node)


func acquire() -> Node:
	var node: Node = null
	while not _available.is_empty():
		var candidate: Node = _available.pop_back()
		if is_instance_valid(candidate):
			node = candidate
			break

	if node == null:
		if _active.size() >= max_size:
			return null
		if scene == null:
			push_warning("NodePool: scene atanmadığı için nesne üretilemedi.")
			return null
		node = _create_instance()

	_active.append(node)
	_activate_node(node)
	return node


func release(node: Node) -> void:
	if not is_instance_valid(node):
		return
	var idx: int = _active.find(node)
	if idx != -1:
		_active.remove_at(idx)
	_deactivate_node(node)
	if not _available.has(node):
		_available.append(node)


func release_all() -> void:
	var snapshot: Array[Node] = _active.duplicate()
	_active.clear()
	for node: Node in snapshot:
		if not is_instance_valid(node):
			continue
		_deactivate_node(node)
		if not _available.has(node):
			_available.append(node)


func get_active_nodes() -> Array[Node]:
	return _active


func get_active_count() -> int:
	return _active.size()


func _create_instance() -> Node:
	var node: Node = scene.instantiate()
	add_child(node)
	return node


func _activate_node(node: Node) -> void:
	if node is Node2D:
		(node as Node2D).visible = true
	node.process_mode = Node.PROCESS_MODE_INHERIT
	if node.has_method("activate_from_pool"):
		node.call("activate_from_pool")


func _deactivate_node(node: Node) -> void:
	if node.has_method("reset_for_pool"):
		node.call("reset_for_pool")
	if node is Node2D:
		(node as Node2D).visible = false
	node.process_mode = Node.PROCESS_MODE_DISABLED
