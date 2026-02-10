# Godot AI Agent Tool Documentation

This document describes the list of Function Call tools available for AI models. These tools allow the AI assistant to interact with the Godot editor, enabling project information queries, file operations, class documentation lookups, and more.

## Tool Overview

| # | Tool Name | Category | Brief Description |
|---|-----------|----------|-------------------|
| 1 | `get_project_info` | Query | Get Godot engine, system, and project configuration information |
| 2 | `get_editor_info` | Query | Get current editor state (open scenes and scripts) |
| 3 | `get_project_file_list` | Query | Get a list of all files and their UIDs in the project |
| 4 | `read_file` | File Ops | Read the content of a specified file |
| 5 | `write_file` | File Ops | Write or overwrite file content |
| 6 | `create_folder` | File Ops | Create a folder |
| 7 | `get_class_doc` | Query | Get documentation for native Godot classes |
| 8 | `add_script_to_scene` | Scene Ops | Attach a script to a scene node |
| 9 | `sep_script_to_scene` | Scene Ops | Detach a script from a scene node |
| 10 | `get_image_info` | Query | Get image file information |
| 11 | `set_singleton` | Config | Set or remove project autoload scripts or scenes |
| 12 | `check_script_error` | Debug | Check for syntax errors in a script |
| 13 | `open_resource` | Editor Ops | Open a resource file in the editor |

---

## Detailed Documentation

### 1. get_project_info

**Description**: Gets current Godot engine info and project configuration.

**Parameters**

| Name | Type | Required | Description |
|------|------|----------|-------------|
| - | - | - | No parameters required |

**Return Value**

| Field | Sub-field | Description |
|-------|-----------|-------------|
| `engine` | `engine_version` | Godot version information |
| `system` | `cpu_info` | CPU model |
| | `architecture_name` | CPU architecture |
| | `memory_info` | Memory information |
| | `model_name` | Device model name |
| | `platform_name` | Platform name |
| | `system_version` | System version |
| | `video_adapter_name` | GPU name |
| | `video_adapter_driver` | GPU driver info |
| | `rendering_method` | Rendering method |
| | `system_time` | Current system time |
| `project` | `project_name` | Project name |
| | `project_version` | Project version |
| | `project_description` | Project description |
| | `main_scene` | Main scene path |
| | `features` | List of project features |
| | `project.godot` | Content of project.godot file |
| | `window` | Window configuration (resolution, mode, etc.) |
| | `physics` | Physics settings (framerate, interpolation) |
| | `rendering` | Rendering settings |

**Use Cases**
- Understanding development environment and hardware config
- Getting basic project info and settings
- Debugging system compatibility issues

---

### 2. get_editor_info

**Description**: Gets current editor state, including open scenes and scripts.

**Parameters**

| Name | Type | Required | Description |
|------|------|----------|-------------|
| - | - | - | No parameters required |

**Return Value**

| Field | Description |
|-------|-------------|
| `editor.opened_scenes` | List of all currently open scenes (Array) |
| `editor.current_edited_scene` | File path of the currently edited scene |
| `editor.current_scene_root_node` | Root node object of the current scene |
| `editor.current_opend_script` | File path of the currently selected script |
| `editor.opend_scripts` | List of all open script files (Array) |

**Use Cases**
- Understanding current work context
- Identifying files that need modification
- Getting scene structure information
- Automating operations on currently edited files

---

### 3. get_project_file_list

**Description**: Gets a list of all files and their UIDs in the current project.

**Parameters**

| Name | Type | Required | Description |
|------|------|----------|-------------|
| `start_path` | string | ❌ | Target directory to read, must be an absolute path starting with `res://`. Returns only files/folders under this path. |
| `interation` | number | ❌ | Iteration depth (only applies if `start_path` is set). If 1, only queries one level. Default is -1 (recursive query). |

**Return Value**

| Field | Description |
|-------|-------------|
| `list` | Array of file information |
| `list[].path` | File path |
| `list[].uid` | File's Unique Identifier (UID) |
| `list[].type` | File type ("file" or "directory") |

**Filtering Rules**

| Type | Description |
|------|-------------|
| Ignored Folders | `.godot`, `addons` |
| Ignored Files | `*.uid` |

**Use Cases**
- Browsing project structure
- Finding specific files
- Preparation for batch file operations
- Getting file UIDs for referencing

**Example Call**

```json
{
  "start_path": "res://addons",
  "interation": -1
}
```

---

### 4. read_file

**Description**: Reads the content of a specified file.

**Parameters**

| Name | Type | Required | Description |
|------|------|----------|-------------|
| `path` | string | ✅ | File path, must be an absolute path starting with `res://` |

**Return Value**

| Field | Description |
|-------|-------------|
| `file_path` | File path |
| `file_uid` | File UID |
| `file_content` | File content (string format) |
| `open_error` | Error code (returned only if reading fails) |

**Use Cases**
- Reading script content for analysis
- Reading configuration files
- Inspecting file contents
- Backing up file content

**Example Call**

```json
{
  "path": "res://player.gd"
}
```

---

### 5. write_file

**Description**: Fully replaces/writes file content.

**Parameters**

| Name | Type | Required | Description |
|------|------|----------|-------------|
| `path` | string | ✅ | File path, must be an absolute path starting with `res://` |
| `content` | string | ✅ | The file content to write |

**Supported Formats**

| Extension | Type |
|-----------|------|
| `.tres` | Resource file |
| `.gd` | GDScript file |
| `.gdshader` | Godot shader |
| `.tscn` | Scene file |
| `.txt`, `.md` | Text file |
| `.csv` | CSV file |

**Return Value**

| Field | Description |
|-------|-------------|
| `file_path` | File path |
| `file_uid` | File UID |
| `file_content` | Content after writing |
| `open_error` | Error code (returned only if writing fails) |

**Special Behaviors**

| Behavior | Description |
|----------|-------------|
| Auto Update | Automatically updates the editor's filesystem after writing |
| Editor Refresh | Refreshes the script editor after writing |
| Scene Reload | If it's a scene file (.tscn), it reloads automatically |

**Use Cases**
- Creating new scripts
- Modifying existing code
- Generating configuration files
- Batch updating files

**Example Call**

```json
{
  "path": "res://enemy.gd",
  "content": "extends CharacterBody2D\n\nfunc _ready():\n\tprint('Enemy spawned')\n"
}
```

---

### 6. create_folder

**Description**: Creates a folder at the specified location.

**Parameters**

| Name | Type | Required | Description |
|------|------|----------|-------------|
| `path` | string | ✅ | Folder path, must be an absolute path starting with `res://` |

**Return Value**

| Scenario | Return Value |
|----------|--------------|
| Success | `{"success": "Folder created successfully"}` |
| Already Exists | `{"error": "Folder already exists, no need to create"}` |
| Failure | `{"error": "Folder creation failed, [reason]"}` |

**Notes**

| Item | Description |
|------|-------------|
| Duplicate Creation | Does not error if folder exists; returns a notice instead |
| Auto Scan | Automatically scans and updates editor filesystem after creation |
| Parent Directory | Parent directory must exist; recursive creation is not supported |

**Use Cases**
- Organizing project structure
- Creating new module directories
- Preparing file storage locations
- Categorizing files by function

**Example Call**

```json
{
  "path": "res://scripts/enemies"
}
```

---

### 7. get_class_doc

**Description**: Gets documentation for native Godot classes, including properties, methods, parameters, return values, signals, enum constants, parent classes, derived classes, etc.

**Parameters**

| Name | Type | Required | Description |
|------|------|----------|-------------|
| `class_name` | string | ✅ | Class name to query (e.g., "Node", "CharacterBody2D") |
| `signals` | array | ❌ | List of signal names to query |
| `properties` | array | ❌ | List of property names to query |
| `enums` | array | ❌ | List of enum names to query |

**Return Value (Full Query)**

| Field | Description |
|-------|-------------|
| `class_name` | Class name |
| `api_type` | API type |
| `properties` | List of all properties (Array) |
| `methods` | List of all methods (Array) |
| `enums` | List of all enums (Array) |
| `parent_class` | Parent class name |
| `inheriters_class` | List of derived classes (Array) |
| `signals` | List of all signals (Array) |
| `constants` | List of all integer constants (Array) |

**Return Value (Specific Signals)**

| Field | Description |
|-------|-------------|
| `class_name` | Class name |
| `signals` | Detailed info for specified signals (Array) |

**Return Value (Specific Properties)**

| Field | Description |
|-------|-------------|
| `class_name` | Class name |
| `properties[].default_value` | Default value |
| `properties[].setter` | Setter method name |
| `properties[].getter` | Getter method name |

**Return Value (Specific Enums)**

| Field | Description |
|-------|-------------|
| `class_name` | Class name |
| `enums[].enum` | Enum name |
| `enums[].values` | List of enum values (Array) |

**Use Cases**
- Learning Godot API
- Finding class methods and properties
- Understanding class inheritance
- Looking up enum values and constants

**Example 1 - Full Query**

```json
{
  "class_name": "Node"
}
```

**Example 2 - Specific Enum Query**

```json
{
  "class_name": "Node",
  "enums": ["ProcessMode", "ProcessThreadMessages"]
}
```

**Example 3 - Specific Property Query**

```json
{
  "class_name": "CharacterBody2D",
  "properties": ["velocity", "motion_mode"]
}
```

---

### 8. add_script_to_scene

**Description**: Loads a script onto a scene node. This tool should be prioritized when attaching scripts to nodes.

**Parameters**

| Name | Type | Required | Description |
|------|------|----------|-------------|
| `scene_path` | string | ✅ | Scene file path, must be an absolute path starting with `res://` |
| `script_path` | string | ✅ | Script file path, must be an absolute path starting with `res://` |

**Return Value**

| Field | Description |
|-------|-------------|
| `scene_class` | Class name of the scene file |
| `script_class` | Base class type of the script instance |
| `success` | Returns "Script loaded successfully" on success |
| `error` | Error message on failure (e.g., "Type mismatch between scene node and script inheritance", "File relationship invalid", "Node already has a script attached") |

**Use Cases**
- Attaching scripts to scene nodes
- Automating script-scene binding
- Replacing scripts on scene nodes

**Example Call**

```json
{
  "scene_path": "res://scenes/player.tscn",
  "script_path": "res://scripts/player.gd"
}
```

---

### 9. sep_script_to_scene

**Description**: Detaches a script from a node. This tool should be prioritized when detaching scripts.

**Parameters**

| Name | Type | Required | Description |
|------|------|----------|-------------|
| `scene_path` | string | ✅ | Scene file path, must be an absolute path starting with `res://` |

**Return Value**

| Field | Description |
|-------|-------------|
| `success` | Returns "Script detached successfully" on success |
| `error` | Error message on failure |

**Use Cases**
- Removing scripts from scene nodes
- Automating script removal

**Example Call**

```json
{
  "scene_path": "res://scenes/player.tscn"
}
```

---

### 10. get_image_info

**Description**: Gets information about an image file.

**Parameters**

| Name | Type | Required | Description |
|------|------|----------|-------------|
| `path` | string | ✅ | Image file path, must be an absolute path starting with `res://` |

**Return Value**

| Field | Description |
|-------|-------------|
| `width` | Image width |
| `height` | Image height |
| `format` | Image format |
| `mipmaps` | Mipmap count |
| `path` | Image file path |

**Use Cases**
- Checking image dimensions
- Verifying image assets

---

### 11. set_singleton

**Description**: Sets or removes a project Autoload (singleton).

**Parameters**

| Name | Type | Required | Description |
|------|------|----------|-------------|
| `name` | string | ✅ | Singleton name |
| `path` | string | ❌ | File path to load. If empty, the singleton with the given name will be removed. |

**Return Value**

| Field | Description |
|-------|-------------|
| `success` | Returns "Singleton [name] set successfully" or "Singleton [name] removed successfully" |
| `error` | Error message on failure |

**Use Cases**
- Managing global singletons
- Registering/unregistering autoload scripts/scenes

---

### 12. check_script_error

**Description**: Checks for syntax errors in a GDScript.

**Parameters**

| Name | Type | Required | Description |
|------|------|----------|-------------|
| `path` | string | ✅ | Script file path, must be an absolute path starting with `res://` |

**Return Value**

| Field | Description |
|-------|-------------|
| `errors` | List of error messages (Array). Empty if no errors. |

**Use Cases**
- Validating generated or modified scripts
- Automated syntax checking

---

### 13. open_resource

**Description**: Opens a resource file in the Godot editor.

**Parameters**

| Name | Type | Required | Description |
|------|------|----------|-------------|
| `path` | string | ✅ | Resource file path, must be an absolute path starting with `res://` |

**Return Value**

| Field | Description |
|-------|-------------|
| `success` | Returns "Resource opened successfully" on success |
| `error` | Error message on failure |

**Use Cases**
- Focusing the editor on a specific file
- Improving workflow by opening relevant assets
