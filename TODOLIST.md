# TODOLIST

## Introduction
This list includes existing features and those planned for future development.


## Tools
### Completed
| #   | Tool Name                     | Category       | Brief Description                            |
| --- | ---------------------------- | ---------- | ----------------------------------- |
| 1   | `get_project_info`           | Query       | Get Godot engine, system, and project configuration information |
| 2   | `get_editor_info`            | Query       | Get current open scenes and script states in the editor |
| 3   | `get_project_file_list`      | Query       | Get a list of all files and their UIDs in the project |
| 4   | `read_file`                  | File Ops   | Read the content of a specified file |
| 5   | `write_file`                 | File Ops   | Write or overwrite file content |
| 6   | `create_folder`              | File Ops   | Create a folder                          |
| 7   | `get_class_doc`              | Query       | Get documentation for native Godot classes |
| 8   | `add_script_to_scene`        | Scene Ops   | Load a script onto a scene node              |
| 9   | `sep_script_to_scene`        | Scene Ops   | Detach a script from a scene node              |
| 10  | `get_image_info`             | Query       | Get image file information                    |
| 11  | `set_singleton`              | Config       | Set or remove project autoload scripts or scenes    |
| 12  | `check_script_error`         | Debug       | Check for syntax errors in a script                |
| 13  | `open_resource`              | Editor Ops | Use the editor to open a resource file              |
| 14  | `update_script_file_content` | Editor Ops | Use the editor to edit script content |
| 15  | `update_scene_node_property` | Editor Ops | Set a specific property of a specific node in a scene to a specific value |
| 16  | `set_resource_property`      | Editor Ops | Attach a resource to a property of a scene, supports nested resources |
| 17  | `execute_command`            | CLI Ops | Allow the agent to call command-line tools directly in the project directory |
| 18  | `editor_script_feature`      | Editor Ops | Write scripts that can be run directly (not yet available for agent calls) |


### To Do
- Manipulate animation resources in AnimationPlayer
    - After loading animation resources, add animations and tracks based on AI results. AI results should be a JSON array to allow multi-step setup in one pass.
- Manipulate data in TileSet
    - Set tile data based on JSON array data returned by AI
- Retrieve data from TileSet
    - Filterable atlases
    - Include tile info from atlases: coordinates, size, physics, rendering, lighting, navigation, etc.



## Interaction

### Completed
- Add reasoning mode
- Change settings to global configuration
- Add setting items
    - Clear input after sending
    - Secret key
    - Whether to automatically expand reasoning
    - Do not automatically fill file names after adding references


### To Do
- Add memory management panel
- Add setting items
    None at the moment
- Optimize Ask mode to allow tool calls but forbid file writing
- Use shortcuts to add code snippets when referencing, sending both position and file path to AI.
- Add shortcuts in the input field for quick sending
- Messages should not be sent if there is no user input
- Add todo list functionality to conversations, allowing for task planning before sequential execution
- Add summary functionality to conversations, allowing for a new conversation with a fresh system prompt after summarizing
- After adding a reference, a file name string should be inserted at the cursor to avoid manual input. Use TextEdit.insert_text_at_caret(text: String, caret_index: int = -1)
- Add error information display for DeepSeek errors
    - Complete error signal
    - Needs feedback integration
- Add functionality to interrupt AI requests
- Fix issue where hovering over history items and moving the mouse down causes the button to stay visible
- Add link to author's page
- Add functionality to restart from a specific point
- Add modified file list and undo functionality
