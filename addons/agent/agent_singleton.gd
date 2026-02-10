@tool
class_name AlphaAgentSingleton
extends RefCounted

# Singleton instance
static var instance: AlphaAgentSingleton = null

# PlanState enum (used for plan list)
enum PlanState {
	Plan,
	Active,
	Finish
}

# PlanItem class (used for plan list)
class PlanItem:
	var name: String = ""
	var state: PlanState = PlanState.Plan
	func _init(name: String, state: PlanState) -> void:
		self.name = name
		self.state = state

# Signal definitions
signal update_plan_list(plan_list: Array[PlanItem])
signal models_changed
signal roles_changed

# Main panel reference
var main_panel: AgentMainPanel = null

# EditorPlugin reference (if available)
var editor_plugin: EditorPlugin = null

# Search flag to avoid duplicate searches
var _has_tried_find_main_panel: bool = false

# Get singleton instance
static func get_instance() -> AlphaAgentSingleton:
	if instance == null:
		instance = AlphaAgentSingleton.new()
		# If main_panel already exists in the scene tree, automatically add a reference (try only once)
		instance._try_find_main_panel_in_scene_tree()
		
	return instance

# Try to find main_panel in the scene tree (used for editor test environment)
func _try_find_main_panel_in_scene_tree() -> void:
	if main_panel != null:
		return  # Already set, no need to search
	
	if _has_tried_find_main_panel:
		return  # Already tried searching, avoid duplicate searches
	
	_has_tried_find_main_panel = true
	
	var scene_tree = get_scene_tree()
	if scene_tree == null:
		return
	
	var root = scene_tree.root
	if root == null:
		return
	
	# Recursively find AgentMainPanel node
	var found_panel = _find_main_panel_recursive(root)
	if found_panel != null:
		main_panel = found_panel

# Recursively find AgentMainPanel node
func _find_main_panel_recursive(node: Node) -> AgentMainPanel:
	if node is AgentMainPanel:
		return node as AgentMainPanel
	
	for child in node.get_children():
		var result = _find_main_panel_recursive(child)
		if result != null:
			return result
	
	return null

# Set main_panel
func set_main_panel(panel: AgentMainPanel) -> void:
	main_panel = panel
	if panel != null:
		_has_tried_find_main_panel = true  # Already set, marked as searched

# Set EditorPlugin (when EditorPlugin functionality is needed)
func set_editor_plugin(plugin: EditorPlugin) -> void:
	editor_plugin = plugin

# Add autoload singleton (proxy to EditorPlugin)
func add_autoload_singleton(name: String, path: String) -> void:
	if editor_plugin != null:
		editor_plugin.add_autoload_singleton(name, path)
	else:
		push_warning("EditorPlugin unavailable, cannot add autoload singleton: " + name)

# Remove autoload singleton (proxy to EditorPlugin)
func remove_autoload_singleton(name: String) -> void:
	if editor_plugin != null:
		editor_plugin.remove_autoload_singleton(name)
	else:
		push_warning("EditorPlugin unavailable, cannot remove autoload singleton: " + name)

# Get scene tree (prioritize using main_panel's scene tree, otherwise use main loop)
func get_scene_tree() -> SceneTree:
	if main_panel != null:
		var tree = main_panel.get_tree()
		if tree != null:
			return tree
	
	var main_loop = Engine.get_main_loop()
	if main_loop != null:
		var scene_tree = main_loop as SceneTree
		if scene_tree != null:
			return scene_tree
	
	return null

# Wait for scene tree availability and wait for one frame (unified handling, compatible with plugin and editor environments)
func wait_for_scene_tree_frame() -> void:
	# Prioritize using main_panel's scene tree
	if main_panel != null:
		var tree = main_panel.get_tree()
		if tree != null:
			await tree.process_frame
			return
	
	# If main_panel's scene tree is unavailable, use the main loop's scene tree
	var main_loop = Engine.get_main_loop()
	if main_loop == null:
		push_warning("Unable to get main loop, skipping wait frame")
		return
	
	var scene_tree = main_loop as SceneTree
	if scene_tree != null:
		await scene_tree.process_frame
		return
	
	# If main loop is not SceneTree (may occur in editor scripts), use timer to wait
	# This situation is rare, but retained for compatibility
	var timer = main_loop.create_timer(0.016)  # Approx. one frame time (60fps)
	if timer != null:
		await timer.timeout
	else:
		push_warning("Unable to create timer, skipping wait frame")
