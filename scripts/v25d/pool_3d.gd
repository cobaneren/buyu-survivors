class_name Pool3D
extends Node3D

@export var prewarm_count: int = 16

var _factory: Callable
var _inactive: Array[Node3D] = []
var _active: Array[Node3D] = []


func configure(factory: Callable, initial_count: int = -1) -> void:
	_factory = factory
	var count := prewarm_count if initial_count < 0 else initial_count
	for _i in range(count):
		var node := _create_item()
		if node != null:
			_deactivate_node(node)
			_inactive.append(node)


func acquire() -> Node3D:
	var node: Node3D
	if _inactive.is_empty():
		node = _create_item()
	else:
		node = _inactive.pop_back()
	if node == null:
		return null
	node.visible = true
	node.process_mode = Node.PROCESS_MODE_INHERIT
	_active.append(node)
	return node


func release(node: Node3D) -> void:
	if node == null:
		return
	var idx := _active.find(node)
	if idx != -1:
		_active.remove_at(idx)
	_deactivate_node(node)
	if not _inactive.has(node):
		_inactive.append(node)


func release_all() -> void:
	var copy := _active.duplicate()
	for node in copy:
		release(node)


func get_active() -> Array[Node3D]:
	return _active


func _create_item() -> Node3D:
	if not _factory.is_valid():
		return null
	var node := _factory.call() as Node3D
	if node != null:
		add_child(node)
	return node


func _deactivate_node(node: Node3D) -> void:
	node.visible = false
	node.process_mode = Node.PROCESS_MODE_DISABLED
	if node.has_method("on_pool_release"):
		node.on_pool_release()
