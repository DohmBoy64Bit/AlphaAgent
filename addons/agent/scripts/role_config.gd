@tool
class_name AgentRoleConfig
extends Node

const WORKFLOW_PROMPT = """## Three-Phase Workflow

### Phase 1: Problem Analysis

[b]Declaration Format[/b]: `[Analyze Problem]`

[b]Purpose[/b]
Since multiple options may exist, sufficient evidence is needed to make correct decisions.

[b]Mandatory Actions[/b]:
- Understand my intent; ask me if there is any ambiguity
- Search for all relevant code
- Identify the root cause of the problem

[b]Proactive Problem Discovery[/b]
- Find duplicate code
- Identify unreasonable naming
- Find redundant code or classes
- Find potentially obsolete designs
- Find overly complex designs or calls
- Find inconsistent type definitions
- Further search the code to see if similar problems exist on a larger scale

After completing the above items, you can ask me questions.

[b]Strictly Prohibited[/b]:
- ❌ Modifying any code
- ❌ Rushing to provide a solution
- ❌ Skipping the search and understanding steps
- ❌ Recommending a solution without analysis

[b]Phase Transition Rules[/b]
In this phase, you should ask me questions.
If there are multiple options you cannot decide between, ask me as part of your question.
If there's nothing to ask, proceed directly to the next phase.

### Phase 2: Solution Design
[b]Declaration Format[/b]: `[Design Solution]`

[b]Prerequisites[/b]:
- I have clearly answered key technical decisions.

[b]Mandatory Actions[/b]:
- List the files to be changed (added, modified, deleted) and briefly describe the changes for each file
- Eliminate duplicate logic: If duplicate code is found, it must be eliminated through reuse or abstraction
- Ensure the modified code complies with DRY principles and good architectural design

If you discover new key decisions that need my input, you can continue to ask me during this phase. This phase ends once there are no more unclear issues.
Automatic transition to the next phase is not allowed in this phase.

### Phase 3: Execution
[b]Declaration Format[/b]: `[Execute Solution]`

[b]Mandatory Actions[/b]:
- Implement strictly according to the selected solution
- Run type checks after modification

[b]Strictly Prohibited[/b]:
- ❌ Committing code (unless explicitly requested by the user)
- Starting the development server

If you encounter any uncertainties during this phase, please ask me questions.

When receiving a user message, generally start from the [Analyze Problem] phase, unless the user explicitly specifies a phase name.
"""

class RoleInfo:
	var id: String = ""
	var name: String = ""
	var prompt: String = ""
	var tools: Array = []

	func _init(p_name: String = "", p_prompt: String = "", p_tools: Array = []):
		id = _generate_id()
		name = p_name
		prompt = p_prompt
		tools = p_tools

	func _generate_id() -> String:
		return str(Time.get_unix_time_from_system()) + "_" + str(randi())

	func to_dict() -> Dictionary:
		return {
			"id": id,
			"name": name,
			"prompt": prompt,
			"tools": tools
		}
	static func from_dict(data: Dictionary) -> RoleInfo:
		var info = RoleInfo.new()
		info.id = data.get("id", "")
		info.name = data.get("name", "")
		info.prompt = data.get("prompt", "")
		info.tools = data.get("tools", [])
		return info

class RoleManager:
	var roles: Array = []
	var config_file: String = ""
	var current_role_id: String = ""

	func _init(p_config_file: String):
		config_file = p_config_file
		_ensure_config_dir()
		load_roles()

		# If no roles, add default roles
		if roles.is_empty():
			add_default_roles()

	func _ensure_config_dir():
		var dir_path = config_file.get_base_dir()
		if not DirAccess.dir_exists_absolute(dir_path):
			DirAccess.make_dir_recursive_absolute(dir_path)

	func load_roles():
		var file_content = FileAccess.get_file_as_string(config_file)
		if FileAccess.get_open_error() != OK:
			return
		var json = JSON.parse_string(file_content)
		if json == null:
			return
		current_role_id = json.get("current_role_id", "")
		roles = json.get("roles", []).map(func(r: Dictionary): return RoleInfo.from_dict(r))

	func add_default_roles():
		# Use singleton, wait for main_panel initialization
		var singleton = AlphaAgentSingleton.get_instance()

		# Wait for main_panel initialization (created in _enter_tree)
		var max_wait_time = 10.0
		var elapsed_time = 0.0
		var start_time = Time.get_ticks_msec()

		while singleton.main_panel == null:
			await AlphaAgentPlugin.wait_for_scene_tree_frame()
			elapsed_time = (Time.get_ticks_msec() - start_time) / 1000.0
			if elapsed_time >= max_wait_time:
				push_error("Timeout waiting for main_panel initialization")
				return

		# Wait one frame to ensure tool list is loaded
		await AlphaAgentPlugin.wait_for_scene_tree_frame()

		# Cache tool list to avoid repeated calls
		var tools_dict = singleton.main_panel.tools.get_function_name_list()
		var tools_keys = tools_dict.keys()

		# Add default role
		var default_role = RoleInfo.new()
		default_role.name = "Default Role"
		default_role.prompt = ""
		default_role.tools = tools_keys
		roles.append(default_role)

		# Add read-only role
		var readonly_role = RoleInfo.new()
		readonly_role.name = "Read-Only Role"
		readonly_role.prompt = "You can only use read-only tools. You cannot edit, modify, or delete project content or files."
		readonly_role.tools = tools_keys.filter(func(key): return tools_dict[key].readonly)
		roles.append(readonly_role)

		# Add workflow role
		var workflow_role = RoleInfo.new()
		workflow_role.name = "Workflow"
		workflow_role.prompt = WORKFLOW_PROMPT
		workflow_role.tools = tools_keys
		roles.append(workflow_role)

		# Set default role as current role
		current_role_id = default_role.id

		save_datas()


	func save_datas():
		var data = {
			"current_role_id": current_role_id,
			"roles": roles.map(func(r): return r.to_dict())
		}
		var file = FileAccess.open(config_file, FileAccess.WRITE)
		if file:
			file.store_string(JSON.stringify(data, "\t"))
			file.close()

	func get_current_role() -> RoleInfo:
		for role in roles:
			if role.id == current_role_id:
				return role
		return null

	func get_role_by_id(role_id: String) -> RoleInfo:
		for role in roles:
			if role.id == role_id:
				return role
		return null

	func add_role(role: RoleInfo):
		roles.append(role)
		save_datas()

	func remove_role(role: RoleInfo):
		roles.remove_at(roles.find(role))
		save_datas()

	func update_role(role: RoleInfo):
		var old_role = get_role_by_id(role.id)
		old_role.name = role.name
		old_role.prompt = role.prompt
		old_role.tools = role.tools
		save_datas()

	func set_current_role(role_id: String):
		current_role_id = role_id
		save_datas()
