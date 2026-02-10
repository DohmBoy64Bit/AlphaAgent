@tool
class_name AgentTools
extends Node

@export_tool_button("Test") var test_action = test

var thread: Thread = null

# Read-only tools list
var readonly_tools_list: Array[String] = [
	"get_project_info",
	"get_editor_info",
	"get_project_file_list",
	"get_class_doc",
	"get_image_info",
	"get_tileset_info",
	"read_file",
	"check_script_error"
]

func test():
	var tool = AgentModelUtils.ToolCallsInfo.new()
	tool.function.name = "update_script_file_content"
	tool.function.arguments = JSON.stringify({
		"script_path": "res://new_script.gd",
		"content": "test 11111",
		"line": 10,
		"delete_line_count": 1,
	})
	#var image = load("res://icon.svg")
	print(await use_tool(tool))
	#print(ProjectSettings.get_setting("input"))
	#var process_id = OS.create_instance(["--headless", "--script", "res://game.gd"])
	pass

# Get function name list
func get_function_name_list():
	return {
		"update_plan_list": {
			"readonly": false,
			"group": "Agent",
			"description": "Used to manage the Agent's plan list"
		},
		"get_project_info": {
			"readonly": true,
			"group": "Query Operations",
			"description": "Get current engine information and project configuration information."
		},
		"get_editor_info": {
			"readonly": true,
			"group": "Query Operations",
			"description": "Get current editor related information."
		},
		"get_project_file_list": {
			"readonly": true,
			"group": "Query Operations",
			"description": "Get a list of files and their UIDs in the current project."
		},
		"get_class_doc": {
			"readonly": true,
			"group": "Query Operations",
			"description": "Get documentation information for Godot native classes."
		},
		"get_image_info": {
			"readonly": true,
			"group": "Query Operations",
			"description": "Get image file information."
		},
		"get_tileset_info": {
			"readonly": true,
			"group": "Query Operations",
			"description": "Get TileSet information."
		},
		"read_file": {
			"readonly": true,
			"group": "File Operations",
			"description": "Read file content."
		},
		"create_folder": {
			"readonly": false,
			"group": "File Operations",
			"description": "Create a folder."
		},
		"write_file": {
			"readonly": false,
			"group": "File Operations",
			"description": "Full replacement write of file content."
		},
		"add_script_to_scene": {
			"readonly": false,
			"group": "Scene Operations",
			"description": "Load a script onto a node."
		},
		"sep_script_to_scene": {
			"readonly": false,
			"group": "Scene Operations",
			"description": "Detach a script from a node."
		},
		"check_script_error": {
			"readonly": true,
			"group": "Debug Operations",
			"description": "Check for syntax errors in the script."
		},
		"open_resource": {
			"readonly": false,
			"group": "Editor Operations",
			"description": "Open a resource file using the editor."
		},
		"update_script_file_content": {
			"readonly": false,
			"group": "Editor Operations",
			"description": "Call the editor interface to update the content of a script file."
		},
		"update_scene_node_property": {
			"readonly": false,
			"group": "Editor Operations",
			"description": "Call the editor interface to set a node's property in the scene."
		},
		"set_resource_property": {
			"readonly": false,
			"group": "Editor Operations",
			"description": "Call the editor interface to set resource properties."
		},
		"set_singleton": {
			"readonly": false,
			"group": "Editor Operations",
			"description": "Call the editor interface to set an autoload script or scene."
		},
		"execute_command": {
			"readonly": false,
			"group": "Command Line Operations",
			"description": "Execute command line commands."
		},
	}

# Get read-only tools list
func get_readonly_tools_list() -> Array[Dictionary]:
	var tool_list: Array[Dictionary] = []
	for tool in get_tools_list():
		if readonly_tools_list.has(tool.function.name):
			tool_list.push_back(tool)
	return tool_list

# Get filtered tools list
func get_filtered_tools_list(filter_list: Array) -> Array[Dictionary]:
	return get_tools_list().filter(func(tool: Dictionary) -> bool:
		return filter_list.has(tool.function.name)
	)

# Get tools list
func get_tools_list() -> Array[Dictionary]:
	return [
#region Generation Related
		# update_plan_list
		{
			"type": "function",
			"function": {
				"name": "update_plan_list",
				"description": "For complex tasks given by the user, they can be split into multiple execution stages. This tool is needed to divide the task into several stages. It can also update the status of existing stage tasks.",
				"parameters": {
					"type": "object",
					"properties": {
						"tasks": {
							"type": "array",
							"description": "Split stage tasks, the number should be between 5 and 10. Sorted by execution order. **Note**: Only one task in the list should be in 'active' status.",
							"items": {
								"type": "object",
								"properties": {
									"name": {
										"type": "string",
										"description": "Name of the stage task to execute.",
									},
									"state": {
										"type": "string",
										"enum": ["plan", "active", "finish"],
										"description": "Current status of the stage."
									}
								},
								"required": ["name", "state"]
							}
						},
					},
					"required": ["tasks"]
				}
			}
		},

#endregion
#region Query
		# get_project_info
		{
			"type": "function",
			"function": {
				"name": "get_project_info",
				"description": "Get current Godot engine information. Includes Godot version, CPU model, CPU architecture, memory info, graphics card info, device model, current system time, etc., as well as some project information, such as project name, project version, project description, main scene, game window info, global physics info, global rendering settings, theme info, etc. Also autoloads and input mappings, which need to be read from project.godot.",
				"parameters": {
					"type": "object",
					"properties": {},
					"required": []
				}
			}
		},
		# get_editor_info
		{
			"type": "function",
			"function": {
				"name": "get_editor_info",
				"description": "Get information about currently open scenes in the editor and information related to scripts being opened and edited in the editor.",
				"parameters": {
					"type": "object",
					"properties": {},
					"required": []
				}
			}
		},
		# get_project_file_list
		{
			"type": "function",
			"function": {
				"name": "get_project_file_list",
				"description": "Get all files and their UID list in the current project. **Restriction**: Some projects have many files; unless explicitly stated by the user, do not read the full directory list.",
				"parameters": {
					"type": "object",
					"properties": {
						"start_path": {
							"type": "string",
							"description": "Can specify the directory to read, must be an absolute path starting with res://. Only files and directories under this directory will be returned.",
						},
						"interation": {
							"type": "number",
							"description": "Number of iterations, only effective when start_path has a value. If it's 1, it will only query one level of files and directories. Default is -1, which queries all levels.",
						}
					},
					"required": []
				}
			}
		},
		# get_class_doc
		{
			"type": "function",
			"function": {
				"name": "get_class_doc",
				"description": "Get documentation for Godot native classes. Documentation contains properties, methods, parameters, return values, signals, enum constants, parent class, derived classes, etc. Direct query returns a list of requested information. Specific data can be queried individually. **Note**: By default, try to query partial information unless you have no knowledge of this class. **Restriction**: Only Godot native classes can be queried. If it is a user-defined class, file content should be read for analysis.",
				"parameters": {
					"type": "object",
					"properties": {
						"class_name": {
							"type": "string",
							"description": "Class name to query",
						},
						"signals": {
							"type": "array",
							"description": "List of signal names to query",
						},
						"properties": {
							"type": "array",
							"description": "List of property names to query",
						},
						"enums": {
							"type": "array",
							"description": "List of enums to query",
						}
					},
					"required": ["class_name"]
				}
			}
		},
		# get_image_info
		{
			"type": "function",
			"function": {
				"name": "get_image_info",
				"description": "Get image file information, can obtain image format, size, UID, etc.",
				"parameters": {
					"type": "object",
					"properties": {
						"image_path": {
							"type": "string",
							"description": "Directory of the image file to read, must be an absolute path starting with res://.",
						},
					},
					"required": ["image_path"]
				}
			}
		},
		# get_tileset_info
		{
			"type": "function",
			"function": {
				"name": "get_tileset_info",
				"description": "Get all information for TileSet, including texture origin, modulation, Z-index, Y-sort origin, terrain, probability, physics, navigation, custom data, and light occlusion.",
				"parameters": {
					"type": "object",
					"properties": {
						"scene_path": {
							"type": "string",
							"description": "Scene path where the TileSet is located, must be a path starting with res://.",
						},
						"tile_map_path": {
							"type": "string",
							"description": "Path in the scene tree to the TileMapLayer node where the TileSet is attached. Starting from the scene's root node, separated by '/'.",
						},
					},
					"required": ["scene_path","tile_map_path"]
				}
			}
		},
#endregion
#region File Operations
		# read_file
		{
			"type": "function",
			"function": {
				"name": "read_file",
				"description": "Read file content. Can specify start and end line numbers. Default is 1 and -1, meaning read to the end of the file. **Restriction**: This tool reads up to 500 lines of file content. The returned content includes total line count, start line number, and end line number.",
				"parameters": {
					"type": "object",
					"properties": {
						"path": {
							"type": "string",
							"description": "File directory to read, must be an absolute path starting with res://.",
						},
						"start": {
							"type": "integer",
							"description": "Start line number of the file to read, default is 1.",
						},
						"end": {
							"type": "integer",
							"description": "End line number of the file to read, default is -1, meaning read to the end of the file. **Note**: Content of the end line number will not be returned.",
						}
					},
					"required": ["path", "start", "end"]
				}
			}
		},
		# create_folder
		{
			"type": "function",
			"function": {
				"name": "create_folder",
				"description": "Create a folder. Create an empty folder with a specified name in the given directory. If no name is provided, it's called 'New Folder'; if there's a duplicate, a suffix (number) is added. **Restriction**: Each created folder should have a parent folder.",
				"parameters": {
					"type": "object",
					"properties": {
						"path": {
							"type": "string",
							"description": "File directory to write, must be an absolute path starting with res://.",
						}
					},
					"required": ["path"]
				}
			}
		},
		# write_file
		{
			"type": "function",
			"function": {
				"name": "write_file",
				#"description": "Write file content. File format should be resource file (.tres) or script file (.gd), Godot shader (.gdshader), scene file (.tscn), text file (.txt or .md), CSV file (.csv). Call this tool when creation or modification is clearly mentioned.",
				"description": "Full replacement write of file content. File format should be resource file (.tres), Godot shader (.gdshader), text file (.txt or .md), CSV file (.csv). Call this tool when creation or modification is clearly mentioned. **Restriction**: This tool should not be used to modify scripts and scene files.",
				"parameters": {
					"type": "object",
					"properties": {
						"path": {
							"type": "string",
							"description": "File directory to write, must be an absolute path starting with res://.",
						},
						"content": {
							"type": "string",
							"description": "File content to write. String with \n for new lines."
						}
					},
					"required": ["path", "content"]
				}
			}
		},
#endregion
#region Scene Operations
		# add_script_to_scene
		{
			"type": "function",
			"function": {
				"name": "add_script_to_scene",
				"description": "Load a script onto a node. If you need to attach a script to a node, this tool should be preferred.",
				"parameters": {
					"type": "object",
					"properties": {
						"scene_path": {
							"type": "string",
							"description": "File directory to write, must be an absolute path starting with res://.",
						},
						"script_path": {
							"type": "string",
							"description": "File directory to write, must be an absolute path starting with res://.",
						}
					},
					"required": ["scene_path","script_path"]
				}
			}
		},
		# sep_script_to_scene
		{
			"type": "function",
			"function": {
				"name": "sep_script_to_scene",
				"description": "Detach a script from a node. If you need to detach a script from a node, this tool should be preferred.",
				"parameters": {
					"type": "object",
					"properties": {
						"scene_path": {
							"type": "string",
							"description": "File directory to write, must be an absolute path starting with res://.",
						},
					},
					"required": ["scene_path"]
				}
			}
		},
#endregion
#region Debug
		# check_script_error
		{
			"type": "function",
			"function": {
				"name": "check_script_error",
				"description": "Use the Godot script engine to check for syntax errors in the script, only gd scripts can be checked. **Dependency**: The script file to be checked must exist.",
				"parameters": {
					"type": "object",
					"properties": {
						"path": {
							"type": "string",
							"description": "Script path to be checked, must be an absolute path starting with res://.",
						},
					},
					"required": ["name"]
				}
			}
		},
#endregion
#region Editor Operations
		# open_resource
		{
			"type": "function",
			"function": {
				"name": "open_resource",
				"description": "Immediately open or switch to the corresponding resource using the Godot editor. Resources should be scene files (.tscn) or script files (.gd). **Dependency**: The scene or resource file to be opened must exist.",
				"parameters": {
					"type": "object",
					"properties": {
						"path": {
							"type": "string",
							"description": "Resource path to be opened, must be an absolute path starting with res://.",
						},
						"type": {
							"type": "string",
							"enum": ["scene", "script"],
							"description": "Type of open",
						},
						"line": {
							"type": "number",
							"description": "If a script is opened, you can specify a line number, default is -1",
						},
						"column": {
							"type": "number",
							"description": "If a script is opened, you can specify a column number, default is 0",
						},
					},
					"required": ["name", "type"]
				}
			}
		},
		# update_script_file_content
		{
			"type": "function",
			"function": {
				"name": "update_script_file_content",
				"description": "Directly call the editor interface to update the content of a script file. Based on the line number and the number of deleted lines, delete several lines at the corresponding line and then insert content. If not deleting, content will be added **before** the corresponding line. This tool can be used to add, delete, or replace line content in a file. File content is a string with escaped characters for returns and newlines. **Note**: Try not to modify the entire text, but rather specify the minimum line numbers that need modification to change the content. This tool can be called multiple times. **Restriction**: Line numbers will change after code modification; read_file must be used after the call to read the modification results. **Dependency**: The script file to be opened must exist.",
				"parameters": {
					"type": "object",
					"properties": {
						"script_path": {
							"type": "string",
							"description": "Resource path to be opened, must be an absolute path starting with res://. **Dependency**: The script file to be opened must exist.",
						},
						"content": {
							"type": "string",
							"description": "File content to be written. Multiline content should be separated by escaped carriage returns, and code indentation should be separated by escaped tabs. **Example**: Correct content: \\ttest line\\n\\ttest line 2, Incorrect content: \\\\ttest line\\\\n\\\\ttest line 2",
						},
						"line": {
							"type": "number",
							"description": "Can specify a line number, starting from 1, default is 1.",
						},
						"delete_line_count": {
							"type": "number",
							"description": "Number of lines to delete, default is 0, meaning no deletion.",
						}
					},
					"required": ["script_path", "content", "line", "delete_line_count"]
				}
			}
		},
		# update_scene_node_property
		{
			"type": "function",
			"function": {
				"name": "update_scene_node_property",
				"description": "Call the editor interface to set a certain property of a certain node in a certain scene to a certain value. For types of values that can be set, refer to the corresponding types of the Variant.Type enum values in the official Godot documentation.",
				"parameters": {
					"type": "object",
					"properties": {
						"scene_path": {
							"type": "string",
							"description": "Scene path to be opened, must be a path starting with res://.",
						},
						"node_path": {
							"type": "string",
							"description": "Path in the scene tree to the node to be modified. Starting from the scene's root node, separated by '/'.",
						},
						"property_name": {
							"type": "string",
							"description": "Name of the property to be set.",
						},
						"property_value": {
							"type": "string",
							"description": "Value of the property to be set, this string needs to be able to restore the corresponding Variant type value using the str_to_var method",
						}
					},
					"required": ["scene_path", "node_path", "property_name", "property_value"]
				}
			}
		},
		# set_resource_property
		{
			"type": "function",
			"function": {
				"name": "set_resource_property",
				"description": "Write to a resource file and reference it as a certain property of a certain node in a certain scene.",
				"parameters": {
					"type": "object",
					"properties": {
						"scene_path": {
							"type": "string",
							"description": "Scene path to be opened, must be a path starting with res://.",
						},
						"node_path": {
							"type": "string",
							"description": "Path in the scene tree to the node to be modified. Starting from the scene's root node, separated by '/'.",
						},
						"property_path": {
							"type": "string",
							"description": "Path to the property to be set. Note that for properties like shader files that may be nested within other resources, this path should be material/shader, i.e., in the format 'node property/resource property/.../target property'",
						},
						"resource_path": {
							"type": "string",
							"description": "File directory to write, must be an absolute path starting with res://.",
						},
						"content": {
							"type": "string",
							"description": "File content to be written",
						}
					},
					"required": ["scene_path", "node_path", "property_path", "resource_path", "content"]
				}
			}
		},
#endregion
#region Configuration
		# set_singleton
		{
			"type": "function",
			"function": {
				"name": "set_singleton",
				"description": "Set or delete project autoload scripts or scenes",
				"parameters": {
					"type": "object",
					"properties": {
						"name": {
							"type": "string",
							"description": "Autoload name to set, should be named in PascalCase. Generally can be the same name as the script or scene file. **Dependency**: The autoload script or scene file to be set must exist and cannot duplicate an existing autoload name.",
						},
						"path": {
							"type": "string",
							"description": "Script or scene path to be set as autoload, must be an absolute path starting with res://. If empty, the autoload will be deleted. **Dependency**: The autoload script or scene file to be set must exist.",
						},
					},
					"required": ["name"]
				}
			}
		},
#endregion

#region Command Line Tool
		# execute_command
		{
			"type": "function",
			"function": {
				"name": "execute_command",
				"description": "Create a command line tool that runs independently of Godot, which runs in the project directory. Calling this tool requires reminding the user to prevent unforeseen consequences. **Restriction**: Need to know the current system beforehand. Windows uses cmd commands. Linux uses bash commands. Do not use commands that do not exist in the current system.",
				"parameters": {
					"type": "object",
					"properties": {
						"command": {
							"type": "string",
							"description": "Name of the command to execute, no need to specify bash or cmd, you can directly enter the command name.",
						},
						"args": {
							"type": "array",
							"description": "Arguments for the command to be executed, which will be executed in the given order. No need for /c or -Command parameters.",
						}
					},
					"required": ["command", "args"]
				}
			}
		},
#endregion
	]

# Use tool
func use_tool(tool_call: AgentModelUtils.ToolCallsInfo) -> String:
	var result = {}
	match tool_call.function.name:
		"get_project_info":
			result = {
				"engine": {
					# Engine info
					"engine_version": Engine.get_version_info(),
				},
				"system": {
					# System and hardware info
					"cpu_info": OS.get_processor_name(),
					"architecture_name": Engine.get_architecture_name(),
					"memory_info": OS.get_memory_info(),
					"model_name": OS.get_model_name(),
					"platform_name": OS.get_name(),
					"system_version": OS.get_version(),
					"video_adapter_name": RenderingServer.get_video_adapter_name(),
					"video_adapter_driver": OS.get_video_adapter_driver_info(),
					"rendering_method": RenderingServer.get_current_rendering_method(),
					"system_time": Time.get_datetime_string_from_system()
				},
				"project": {
					"project_name": ProjectSettings.get_setting("application/config/name"),
					"project_version": ProjectSettings.get_setting("application/config/version"),
					"project_description": ProjectSettings.get_setting("application/config/description"),
					"main_scene": ProjectSettings.get_setting("application/run/main_scene"),
					"features": ProjectSettings.get_setting("config/features"),
					"project.godot": FileAccess.get_file_as_string("res://project.godot"),
					"window": {
						"viewport_width": ProjectSettings.get_setting("display/window/size/viewport_width"),
						"viewport_height": ProjectSettings.get_setting("display/window/size/viewport_height"),
						"mode": ProjectSettings.get_setting("display/window/size/mode"),
						"borderless": ProjectSettings.get_setting("display/window/size/borderless"),
						"always_on_top": ProjectSettings.get_setting("display/window/size/always_on_top"),
						"transparent": ProjectSettings.get_setting("display/window/size/transparent"),
						"window_width_override": ProjectSettings.get_setting("display/window/size/window_width_override"),
						"window_height_override": ProjectSettings.get_setting("display/window/size/window_height_override"),
						"embed_subwindows": ProjectSettings.get_setting("display/window/subwindows/embed_subwindows"),
						"per_pixel_transparency": ProjectSettings.get_setting("display/window/per_pixel_transparency/allowed"),
						"stretch_mode": ProjectSettings.get_setting("display/window/stretch/mode"),
					},
					"physics": {
						"physics_ticks_per_second": ProjectSettings.get_setting("physics/common/physics_ticks_per_second"),
						"physics_interpolation": ProjectSettings.get_setting("physics/common/physics_interpolation"),
					},
					"rendering": {
						"default_texture_filter": ProjectSettings.get_setting("rendering/textures/canvas_textures/default_texture_filter"),
					}
				}
			}
		"get_editor_info":
			var script_editor := EditorInterface.get_script_editor()
			var editor_file_list: ItemList = script_editor.get_child(0).get_child(1).get_child(0).get_child(0).get_child(1)
			var selected := editor_file_list.get_selected_items()
			var item_count = editor_file_list.item_count
			var select_index = -1
			if selected:
				select_index = selected[0]
				#print(il.get_item_tooltip(index))
			var edit_file_list = []
			var current_opend_script = ""
			for index in item_count:
				var file_path = editor_file_list.get_item_tooltip(index)
				if file_path.begins_with("res://"):
					edit_file_list.push_back(file_path)
					if select_index == index:
						current_opend_script = file_path
			result = {
				"editor": {
					# Current editor info
					"opened_scenes": EditorInterface.get_open_scenes(),
					"current_edited_scene": EditorInterface.get_edited_scene_root().get_scene_file_path(),
					"current_scene_root_node": EditorInterface.get_edited_scene_root(),
					"current_opend_script": current_opend_script,
					"opend_scripts": edit_file_list
				},
			}
		"get_project_file_list":
			var json = JSON.parse_string(tool_call.function.arguments)

			var start_path := json.get("start_path", "res://") as String
			if not start_path.ends_with("/"):
				start_path += "/"

			var interation := int(json.get("interation", -1))

			var ignore_files = [".alpha", ".godot", "*.uid", "addons", "*.import"]
			var queue = [{
				"path": start_path,
				"interation": interation
			}]

			var file_list = []
			while queue.size():
				var current_item = queue.pop_front()
				var current_interation = current_item.interation
				var current_dir = current_item.path
				if current_interation == 0:
					continue
				var dir = DirAccess.open(current_dir)
				if dir:
					dir.list_dir_begin()
					var file_name = dir.get_next()
					while file_name != "":
						var match_result = true
						for reg in ignore_files:
							match_result = match_result and (not file_name.match(reg))
						if match_result:
							if dir.current_is_dir():
								file_list.push_back({
									"path": current_dir + file_name,
									"type": "directory"
								})
								queue.push_back({
									"path": current_dir + file_name + '/',
									"interation": current_interation - 1
								})
							else:
								file_list.push_back({
									"path": current_dir + file_name,
									"uid": ResourceUID.path_to_uid(current_dir + file_name),
									"type": "file"
								})
						file_name = dir.get_next()
				else:
					print("Error occurred while trying to access path.")
			result = {
				"list": file_list
			}
		"read_file":
			var json = JSON.parse_string(tool_call.function.arguments)
			if not json == null and json.has("path") and json.has("start") and json.has("end"):
				var path: String = json.path
				var start: int = json.get("start", 0)
				var end: int = json.get("end", -1)

				var file_string = FileAccess.get_file_as_string(path)
				if file_string == "":
					result = {
						"file_path": path,
						"file_uid": ResourceUID.path_to_uid(path),
						"file_content": "",
						"start": 1,
						"end": 1,
						"total_lines": 1,
						"open_error": error_string(FileAccess.get_open_error())
					}
				else:
					var file_lines = file_string.split("\n")
					var total_lines = file_lines.size()
					var start_line = max(1, start)
					start_line = min(start_line, total_lines)
					if end == -1:
						end = total_lines
					else:
						end = min(total_lines, end)
					end = min(total_lines + 1, end + 1, start_line + 501)

					var file_content = file_lines.slice(max(start_line - 1, 0), end)
					result = {
						"file_path": path,
						"file_uid": ResourceUID.path_to_uid(path),
						"file_content": file_content,
						"start": start_line,
						"end": end,
						"total_lines": total_lines
					}

		"create_folder":
			var json = JSON.parse_string(tool_call.function.arguments)
			if not json == null and json.has("path"): # Execute if path exists
				var path = json.path
				var has_folder = DirAccess.dir_exists_absolute(path)
				if has_folder:
					result = {
						"error":"Folder already exists, no need to create"
					}
				else:
					var error = DirAccess.make_dir_absolute(path)
					if error == OK:
						result = {
							"success":"Folder created successfully"
						}
					else:
						result = {
							"error":"Folder creation failed, %s" % error_string(error)
						}
				EditorInterface.get_resource_filesystem().scan()
		"get_class_doc":
			var json = JSON.parse_string(tool_call.function.arguments)
			if not json == null and json.has("class_name"):
				var cname = json.get("class_name")
				if ClassDB.class_exists(cname):
					if json.has("signals"):
						var signals_array = json.get("signals")
						result = {
							"class_name": cname,
							"signals": signals_array.map(func (sig): return ClassDB.class_get_signal(cname, sig))
						}
					elif json.has("properties"):
						var properties_array = json.get("properties")
						result = {
							"class_name": cname,
							"properties": properties_array.map(func (prop): return {
								"default_value": ClassDB.class_get_property_default_value(cname, prop),
								"setter": ClassDB.class_get_property_setter(cname, prop),
								"getter": ClassDB.class_get_property_getter(cname, prop),
							})
						}
					elif json.has("enums"):
						var enums_array = json.get("enums")
						result = {
							"class_name": cname,
							"enums": enums_array.map(func (enum_name): return {
								"enum": enum_name,
								"values": ClassDB.class_get_enum_constants(cname, enum_name)
							})
						}
					else:
						result = {
							"class_name": cname,
							"api_type": ClassDB.class_get_api_type(cname),
							"properties": ClassDB.class_get_property_list(cname),
							"methods": ClassDB.class_get_method_list(cname),
							"enums": ClassDB.class_get_enum_list(cname),
							"parent_class": ClassDB.get_parent_class(cname),
							"inheriters_class": ClassDB.get_inheriters_from_class(cname),
							"signals": ClassDB.class_get_signal_list(cname),
							"constants": ClassDB.class_get_integer_constant_list(cname)
						}
				else:
					result = {
						"error": "%s class does not exist" % cname
					}
		"add_script_to_scene":
			var json = JSON.parse_string(tool_call.function.arguments)
			if not json == null and json.has("scene_path") and json.has("script_path"):
				var scene_path = json.scene_path
				var script_path = json.script_path
				var has_scene_file = FileAccess.file_exists(scene_path)
				var has_script_file = FileAccess.file_exists(script_path)
				if has_scene_file and has_script_file:
					#var scene_file = FileAccess.open(scene_path, FileAccess.READ)
					#var script_file = FileAccess.open(script_path, FileAccess.READ)
					#var scene_node =
					var scene_file = ResourceLoader.load(scene_path)
					var root_node = scene_file.instantiate()
					var has_script = root_node.get_script()
					var script_file = ResourceLoader.load(script_path)
					var script = script_file.new()
					if has_script == null:
						if root_node is PackedScene and script is GDScript:
							scene_file.set_script(script_file)
							var scene_class = scene_file.get_class()
							var script_class = script_file.get_instance_base_type()
							var is_same_class:bool = false
							result = {
								"scene_class":scene_class,
								"script_class":script_class,
							}
							if scene_class == script_class:
								is_same_class = true
								result["success"] = "Script loaded successfully"
							else:
								result["error"] = "Scene node type does not match script inheritance type"
						else:
							result["error"] = "File is not a relationship between scene node and script"
					else:
						result = {
							"error":"This scene node already has a script attached"
						}
				else:
					if not has_scene_file:
						result = {
							"error":"Scene file does not exist, ask if a new scene should be created"
						}
					if not has_script_file:
						result = {
							"error":"Script file does not exist, ask if a new script should be created"
						}
				EditorInterface.get_resource_filesystem().scan()
		"sep_script_to_scene":
			var json = JSON.parse_string(tool_call.function.arguments)
			if not json == null and json.has("scene_path"):
				var scene_path = json.scene_path
				var has_scene_file = FileAccess.file_exists(scene_path)
				if has_scene_file:
					var scene_file = ResourceLoader.load(scene_path)
					var root_node = scene_file.instantiate()
					var has_script = root_node.get_script()
					if has_script != null and root_node is PackedScene:
						scene_file.set_script(null)
					else:
						result = {
							"error":"Scene file does not have a script attached"
						}
				else:
					if not has_scene_file:
						result = {
							"error":"Scene file does not exist, ask if a new scene should be created"
						}

				EditorInterface.get_resource_filesystem().scan()
		"write_file":
			var json = JSON.parse_string(tool_call.function.arguments)
			if not json == null and json.has("path") and json.has("content"):
				var path: String = json.path
				var content = json.content
				# var is_new_file = not FileAccess.file_exists(path)
				#var file = FileAccess.open(path, FileAccess.WRITE)
				if write_file(path, content):

					if path.get_file().get_extension() == "tscn":
						EditorInterface.reload_scene_from_path(path)

					result = {
						"file_path": path,
						"file_uid": ResourceUID.path_to_uid(path),
						"file_content": FileAccess.get_file_as_string(path),
						"open_error": error_string(FileAccess.get_open_error())
					}
				else:
					result = {
						"open_error": error_string(FileAccess.get_open_error())
					}
		"get_image_info":
			var json = JSON.parse_string(tool_call.function.arguments)
			if not json == null and json.has("image_path"):
				var image_path := json.image_path as String
				var texture := load(image_path) as Texture2D
				var image = texture.get_image() as Image
				result = {
					"uid": ResourceUID.path_to_uid(image_path),
					"image_path": image_path,
					"image_file_type": image_path.get_extension(),
					"image_width": image.get_width(),
					"image_height": image.get_height(),
					"image_format": image.get_format(),
					"image_format_name": image.data.format,
					"data_size": image.get_data_size()
				}
		"get_tileset_info":
			var json = JSON.parse_string(tool_call.function.arguments)
			if not json == null and json.has("scene_path") and json.has("tile_map_path"):
				var node = get_target_node(json.scene_path, json.tile_map_path)
				if node:
					result = get_tileset_info(node.tile_set)
				else:
					result = {
						"error": "No corresponding TileMapLayer node found"
					}

		"set_singleton":
			var json = JSON.parse_string(tool_call.function.arguments)
			if not json == null and json.has("name"):
				var singleton_name = json.name
				var singleton_path = json.get("path", "")
				if singleton_path:
					var singleton = AlphaAgentSingleton.get_instance()
					singleton.add_autoload_singleton(singleton_name, singleton_path)
					result = {
						"name": singleton_name,
						"path": singleton_path,
						"success": "Autoload added successfully"
					}
				else:
					var singleton = AlphaAgentSingleton.get_instance()
					singleton.remove_autoload_singleton(singleton_name)
					result = {
						"name": singleton_name,
						"success": "Autoload deleted successfully"
					}
		"check_script_error":
			var json = JSON.parse_string(tool_call.function.arguments)
			if not json == null and json.has("path"):
				var log_file_path = AlphaAgentPlugin.project_alpha_dir + "check_script.temp"
				var path = json.path
				if FileAccess.file_exists(log_file_path):
					DirAccess.remove_absolute(log_file_path)

				var instance_pid = OS.create_instance(["--head-less", "--script", path, "--check-only", "--log-file", log_file_path])

				await get_tree().create_timer(3.0).timeout
				OS.kill(instance_pid)

				var script_check_result = FileAccess.get_file_as_string(log_file_path)

				DirAccess.remove_absolute(log_file_path)
				result = {
					"script_path": path,
					"script_check_result": script_check_result
				}
		"open_resource":
			var json = JSON.parse_string(tool_call.function.arguments)
			if not json == null and json.has("path") and json.has("type"):
				var path = json.path
				var type = json.type
				match type:
					"scene":
						EditorInterface.open_scene_from_path(path)
						result = {
							"success": "Opened successfully"
						}
					"script":
						var resource = load(path)
						var line = json.get('line', -1)
						var column = json.get('column', 0)
						EditorInterface.edit_script(resource, line, column)
						result = {
							"success": "Opened successfully"
						}
					_:
						result = {
							"error": "Invalid type"
						}
		"update_script_file_content":
			var json = JSON.parse_string(tool_call.function.arguments)

			if not json == null and json.has("script_path") and json.has("content") and json.has("line") and json.has("delete_line_count"):
				var script_path = json.script_path
				var content := json.content as String
				var line := json.line as int
				var delete_line_count = json.delete_line_count
				var resource: Script = load(script_path)

				EditorInterface.set_main_screen_editor("Script")
				EditorInterface.edit_script(resource)

				var editor: CodeEdit = EditorInterface.get_script_editor().get_current_editor().get_base_editor()
				for i in delete_line_count:
					editor.remove_line_at(max(line - 1, 0))
				editor.insert_line_at(max(line - 1, 0), content)

				await get_tree().process_frame
				var save_input_key := InputEventKey.new()
				save_input_key.pressed = true
				save_input_key.keycode = KEY_S
				save_input_key.alt_pressed = true
				save_input_key.command_or_control_autoremap = true

				EditorInterface.get_base_control().get_viewport().push_input(save_input_key)

				result = {
					#"file_content": editor.text,
					"success": "Updated successfully, use read_file tool to view results."
				}
		"update_scene_node_property":
			var json = JSON.parse_string(tool_call.function.arguments)

			if not json == null and json.has("scene_path") and json.has("node_path") and json.has("property_name") and json.has("property_value"):
				if update_scene_node_property(json.scene_path, json.node_path, json.property_name, json.property_value):
					result = {
					"success": "Property updated successfully"
					}
				else:
					result = {
					"error":"Operation failed"
					}
		"set_resource_property":
			var json = JSON.parse_string(tool_call.function.arguments)

			if not json == null and json.has("scene_path") and json.has("node_path") and json.has("property_path") and json.has("resource_path") and json.has("content"):
				if write_file(json.resource_path, json.content):
					if set_resource_property(json.resource_path, json.scene_path, json.node_path, json.property_path):
						result = {
						"success": "Updated successfully"
						}
					else:
						result = {
						"error": "Resource attachment failed"
						}
				else:
					result = {
					"error": "Resource writing failed"
					}

		"execute_command":
			var json = JSON.parse_string(tool_call.function.arguments)

			if not json == null and json.has("command") and json.has("args"):
				var is_timeout: bool = false
				thread = Thread.new()
				thread.start(execute_command.bind(json.command, json.args))
				while not thread.is_started():
					# Wait for thread to start
					await get_tree().process_frame

				get_tree().create_timer(30.0).timeout.connect(func():
					#print("Timer finished")
					#print(thread)
					if thread and thread.is_alive():
						is_timeout = true
						thread = Thread.new()
					)
				while thread.is_alive():
					# Wait for thread to end
					#print("thread alive")
					await get_tree().process_frame
				#print(is_timeout)
				if is_timeout or !thread.is_started():
					result = {
							"error": "Command execution stopped due to timeout"
						}
					#thread.free()
					thread = null
				else:
					# Get result and release thread
					var command_result = thread.wait_to_finish()
					# Clear data to prevent memory leaks
					thread = null
					# print("command_result: ", command_result)

					result = command_result

		# This tool currently has great uncertainty and is not provided for calling for now
		"editor_script_feature":
			var json = JSON.parse_string(tool_call.function.arguments)

			if not json == null and json.has("path") and json.has("content"):
				if write_file(json.path, json.content):
					if run_editor_script(json.path):
						result = {
							"success": "EditorScript running: " + json.path
						}
					else:
						result = {
							"error": "Failed to run EditorScript: " + json.path
						}
				else:
					result = {
							"error": "Failed to create script: " + json.path
						}

		"update_plan_list":
			var json = JSON.parse_string(tool_call.function.arguments)
			if not json == null and json.has("tasks"):
				var tasks = json.get("tasks")
				var list: Array[AlphaAgentSingleton.PlanItem] = []
				var active_index = -1
				var all_finished = true
				var all_plan = true
				for index in tasks.size():
					var task: Dictionary = tasks[index]
					var task_name = task.get("name", "")
					var task_state = task.get("state", "plan")
					var plan_state: AlphaAgentSingleton.PlanState
					match task_state:
						"plan":
							plan_state = AlphaAgentSingleton.PlanState.Plan
							all_finished = false
						"active":
							plan_state = AlphaAgentSingleton.PlanState.Active
							all_finished = false
							active_index = index
							all_plan = false
						"finish":
							plan_state = AlphaAgentSingleton.PlanState.Finish
							all_plan = false
					list.push_back(AlphaAgentSingleton.PlanItem.new(task_name, plan_state))
				var singleton = AlphaAgentSingleton.get_instance()
				singleton.update_plan_list.emit(list)
				if active_index == 0:
					result = {
						"success": "Task list updated successfully. Starting execution of the current task."
					}
				elif all_finished:
					result = {
						"success": "Task list updated successfully. All tasks are completed, replying to the user."
					}
				elif all_plan:
					result = {
						"success": "Task list updated successfully. Starting execution of the first task."
					}
				else:
					result = {
						"success": "Task list updated successfully. Stopping output, waiting for user confirmation."
					}
		_:
			result = {
				"error": "Invalid function.name"
			}
	if result == {}:
		result = {
			"error": "Call failed. Please check if the parameters are correct."
		}
	return JSON.stringify(result)

# Write to file
func write_file(path: String, content: String) -> bool:
	DirAccess.make_dir_recursive_absolute(path)
	var file = FileAccess.open(path, FileAccess.WRITE)
	if not file == null:
		file.store_string(content)
		file.close()

		EditorInterface.get_resource_filesystem().update_file(path)

		EditorInterface.get_script_editor().notification(Node.NOTIFICATION_APPLICATION_FOCUS_IN)
		return true
	else:
		return false

# Set a certain property of a certain node in a certain scene to a certain value
func update_scene_node_property(scene_path: String, node_path: String, property_name: String, property_value: String) -> bool:
	var target_node = get_target_node(scene_path, node_path)
	if not target_node:
		printerr("Error, could not find target node " + node_path + " in " + scene_path)
		return false

	print("Setting property '", property_name, "' to '", property_value, "'...")

	# Check if property exists
	if not property_name in target_node:
		printerr("Error: Node '", target_node.name, "' does not have a property named '", property_name, "'.")
		return false

	target_node.set(property_name, str_to_var(property_value))

	# Notify the editor that the property has changed to update the UI (e.g., inspector)
	EditorInterface.edit_node(target_node)

	return true

# Set a property of a node that requires a resource (including those nested within resources)
func set_resource_property(resource_path: String, scene_path: String, node_path: String, property_name: String) -> bool:
	# Load resource file
	var resource = load(resource_path)
	if resource == null:
		print("Error: Could not load resource file: ", resource_path)
		return false

	# Load scene
	var opened_scene = ResourceLoader.load(scene_path, "PackedScene") as PackedScene
	if not opened_scene:
		printerr("Error: Could not open scene '", scene_path, "'. Please check if the path is correct.")
		return false # If scene open fails, terminate script
	else:
		EditorInterface.open_scene_from_path(scene_path)

	# Get the root node of the scene
	var scene_root = EditorInterface.get_edited_scene_root()
	if scene_root == null:
		print("Error: Could not get root node after opening scene.")
		return false

	# Get target node
	var target_node = scene_root.get_node(node_path)
	if target_node == null:
		print("Error: Could not find node path in scene: ", node_path)
		return false

	EditorInterface.get_selection().clear()
	EditorInterface.get_selection().add_node(target_node)

	var array := property_name.split("/")
	if set_res(target_node, array, resource):
		# Refresh editor to show changes
		EditorInterface.edit_node(target_node)

		print("Successfully attached resource to node property in the editor")
		return true
	else:
		return false

# Try to find property and set it recursively
func set_res(target: Object, property_target: Array[String], res: Resource):
	if property_target.size() > 1:
		var property = property_target.pop_front()
		if property in target:
			return set_res(target.get(property), property_target, res)
		else:
			printerr("There is a problem with the path")
			return false
	else:
		if property_target[0] in target:
			target.set(property_target[0], res)
			return true
		else:
			printerr("Property not found", property_target[0])
			return false

# Command line call tool
func execute_command(command: String, args: Array = []) -> Dictionary:
	var result = {
		"success": false,
		"output": []
	}

	# Get project directory
	var working_dir = ProjectSettings.globalize_path("res://")

	# Use bash on Linux/Mac, cmd on Windows
	var shell = "bash" if OS.get_name() != "Windows" else "cmd"
	var shell_args = []

	if OS.get_name() != "Windows":
		 # Use bash, switch directory first, then execute command
		var full_command = "cd '" + working_dir + "' && " + command + " " + " ".join(args)
		shell_args = ["-c", full_command]
	else:
		# Use cmd, switch directory first, then execute command
		var full_command = "cd /d \"" + working_dir + "\" && " + command + " " + " ".join(args)
		shell_args = ["/c", full_command]

	# Execute command
	var error_code = OS.execute(shell, shell_args, result.output, true, false)

	if error_code == -1:
		result.error = "Command execution failed"
		return result
	else:
		result.output = result.output
		result.success = true

		return result

# Run EditorScript
func run_editor_script(script_path: String) -> bool:
	# Load script resource
	var script = load(script_path) as Script
	# Check if script is successfully loaded
	if not script:
		push_error("Could not load script: " + script_path)
		return false
	# Create script instance
	var script_instance = script.new()

	# Check if instance is successfully created
	if not script_instance:
		push_error("Could not create script instance: " + script_path)
		return false

	# Check if it is EditorScript
	if not script_instance is EditorScript:
		printerr("Script is not EditorScript: " + script_path)
		return false

	# If script has _run method, call it
	if script_instance.has_method("_run"):
		script_instance._run()
		return true
	else:
		push_error("Script does not have _run method: " + script_path)
		return false

# Get TileSet data tool
func get_tileset_info(tileset: TileSet) -> Dictionary:

	var tileset_data = {}
	for source_index in tileset.get_source_count():
		var source = tileset.get_source(tileset.get_source_id(source_index))
		if source is TileSetAtlasSource:
			var atlas_data = {}
			for tile_index in source.get_tiles_count():
				var tile_data = source.get_tile_data(source.get_tile_id(tile_index), 0)
				atlas_data[source.get_tile_id(tile_index)] = tile_data_to_dict(tile_data, tileset)

			tileset_data[tileset.get_source_id(source_index)] = atlas_data
		tileset_data["texture/" + str(tileset.get_source_id(source_index))] = source.texture.resource_path
	return tileset_data

# Core function to convert TileData to dictionary
func tile_data_to_dict(tile_data: TileData, tileset: TileSet, source_texture: Texture2D = null) -> Dictionary:
	var dict := {}
	var physics_layers_count = tileset.get_physics_layers_count()
	var navigation_layers_count = tileset.get_navigation_layers_count()
	var custom_data_layers_count = tileset.get_custom_data_layers_count()
	var occlusion_layers_count = tileset.get_occlusion_layers_count()

	# 1. Basic properties
	dict["flip_h"] = tile_data.flip_h
	dict["flip_v"] = tile_data.flip_v
	dict["transpose"] = tile_data.transpose
	dict["z_index"] = tile_data.get_z_index()
	dict["y_sort_origin"] = tile_data.get_y_sort_origin()
	dict["material"] = str(tile_data.material.resource_path) if tile_data.material else ""

	# 2. Texture related
	dict["texture_origin"] = tile_data.texture_origin

	# 3. Color
	dict["modulate"] = var_to_str(tile_data.get_modulate())

	# 4. Physics layer (collision shapes)
	var physics_layers := []
	for layer_index in physics_layers_count:
		var physic_layer := {}
		physic_layer["constant_angular_velocity"] = tile_data.get_constant_angular_velocity(layer_index)
		physic_layer["constant_linear_velocity"] = tile_data.get_constant_linear_velocity(layer_index)
		var polygons_count = tile_data.get_collision_polygons_count(layer_index)
		for polygons_index in polygons_count:
			var polygons_info := {}
			polygons_info["collision_polygon_points"] = tile_data.get_collision_polygon_points(layer_index, polygons_index)
			polygons_info["collision_polygon_one_way"] = tile_data.is_collision_polygon_one_way(layer_index, polygons_index)
			polygons_info["collision_polygon_one_way_margin"] = tile_data.get_collision_polygon_one_way_margin(layer_index, polygons_index)
			physic_layer["polygons:"+str(polygons_index)] = polygons_info
		physics_layers.append(physic_layer)
	dict["physics_layers"] = physics_layers

	# 5. Navigation layer
	var navigation_layers := []
	for layer_index in navigation_layers_count:
		navigation_layers.append(tile_data.get_navigation_polygon(layer_index))
	dict["navigation_layers"] = navigation_layers

	# 6. Custom data layer
	var custom_data := {}
	for layer_index in custom_data_layers_count:
		var layer_name = tileset.get_custom_data_layer_name(layer_index)
		custom_data[layer_name] = tile_data.get_custom_data(layer_name)
	dict["custom_data"] = custom_data

	# 7. Terrain and flip
	dict["terrain_set"] = tile_data.terrain_set
	dict["terrain"] = tile_data.terrain
	dict["probability"] = tile_data.probability

	# 8. Alternative properties (alternative textures)
	dict["alternative_tile"] = tile_data.alternative_tile if "alternative_tile" in tile_data else -1

	# 9. Light occlusion
	var occlusion_layers := []
	for layer_index in occlusion_layers_count:
		var occlusion_layer := {}
		var occlusion_count = tile_data.get_occluder_polygons_count(layer_index)
		for occlusion_index in occlusion_count:
			var occlusion_info := {}
			occlusion_info["occlusion_polygon_points"] = tile_data.get_occluder_polygon(layer_index, occlusion_index)
			occlusion_layer["occlusion:"+str(occlusion_index)] = occlusion_info
		occlusion_layers.append(occlusion_layer)
	dict["occlusion_layers"] = occlusion_layers

	return dict

# Get target node
func get_target_node(scene_path: String, node_path: String) -> Node:
	if not ResourceLoader.exists(scene_path):
		return null

	var opened_scene = ResourceLoader.load(scene_path, "PackedScene") as PackedScene
	if not opened_scene:
		printerr("Error: Could not open scene '", scene_path, "'. Please check if the path is correct.")
		return null # If scene open fails, terminate script
	else:
		EditorInterface.open_scene_from_path(scene_path)

	var instance = opened_scene.instantiate()
	if instance is Node2D:
		print("This is a 2D scene")
		EditorInterface.set_main_screen_editor("2D")
	elif instance is Node3D:
		print("This is a 3D scene")
		EditorInterface.set_main_screen_editor("3D")
	else:
		print("This scene is neither 2D nor 3D")
		EditorInterface.set_main_screen_editor("2D")
	instance.call_deferred("queue_free")

	var scene_root = EditorInterface.get_edited_scene_root()
	if not scene_root:
		printerr("Error: Could not get root node after opening scene.")
		return null

	# 3. Find and select target node based on node path
	var target_node = scene_root.get_node(node_path)
	if not target_node:
		printerr("Error: Could not find node with path '", node_path, "' in scene '", scene_root.name, "'. Please check if the node path is correct.")
		return null

	print("Successfully found node: ", target_node)

	# Select node, this will automatically show it in the inspector
	EditorInterface.get_selection().clear()
	EditorInterface.get_selection().add_node(target_node)

	return target_node

func _exit_tree():
	if thread != null:
		thread.wait_to_finish()
		thread = null
