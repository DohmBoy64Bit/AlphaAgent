# Requirements - AlphaAgent Project Translation

## Project Overview
AlphaAgent is a Godot 4 AI Agent plugin. The goal is to translate the entire repository from Chinese (Simplified) to English.

## Scope of Work
The translation covers:
- **Documentation**: All Markdown files in the root and `docs/` folder.
- **In-code comments**: All comments in GDScript (`.gd`) files.
- **UI Text**: 
    - Hardcoded strings in GDScript files.
    - Text properties (Label, Button, Tooltip, etc.) in Godot Scene files (`.tscn`).
- **Configuration & Prompts**: 
    - System prompts in Markdown files.
    - Default configuration and role prompts in script files.
- **Tool Metadata**: Descriptions, group names, and parameter descriptions for the AI tools.

## Implementation Details

### 1. Documentation
- `README.md`
- `CHANGELOG.md`
- `TODOLIST.md`
- `docs/tools.md`
- `addons/agent/prompt/system_zh.md` (should probably be renamed to `system_en.md` or just updated).

### 2. GDScript Files (`.gd`)
- `addons/agent/agent.gd`
- `addons/agent/agent_singleton.gd`
- `addons/agent/ui/main_panel.gd`
- `addons/agent/ui/customdropdown/old/custom_dropdown.gd`
- `addons/agent/scripts/role_config.gd`
- `addons/agent/tools/tools.gd`
- `control.gd`

### 3. Godot Scene Files (`.tscn`)
- `addons/agent/ui/main_panel.tscn`
- `addons/agent/ui/setting/setting.tscn`
- `addons/agent/ui/role/edit_function_item.tscn`
- `addons/agent/ui/plan/plan_list.tscn`
- `addons/agent/ui/role/edit_role_window.tscn`
- `addons/agent/ui/plan/plan_item.tscn`
- `addons/agent/ui/memory/memory_item.tscn`
- `addons/agent/ui/role/setting_role_item.tscn`
- `addons/agent/ui/history/history_message_item.tscn`
- `addons/agent/ui/memory/memory_container.tscn`
- `addons/agent/ui/history/history_and_title.tscn`
- `addons/agent/ui/models/supplier_option_window.tscn`
- `addons/agent/ui/models/setting_model_item.tscn`
- `addons/agent/ui/models/model_manager_window.tscn`
- `addons/agent/ui/models/supplier_item.tscn`

## Guidelines
- **Technical Accuracy**: Ensure Godot-specific terms (e.g., "AutoLoad", "Scene Tree", "Forward+") are translated correctly.
- **Consistency**: Use consistent terminology across documentation, UI, and tool descriptions.
- **Preserve Behavior**: Do not modify logic, variable names (unless they are part of a localized dictionary that doesn't affect internal logic), or file structures.
- **Regex Verification**: Use grep/ripgrep to ensure no Chinese characters remain in the codebase after translation.

## Verification
- Run a grep search for `[\u4e00-\u9fa5]` to confirm complete translation.
- Ensure the Godot project still opens and the plugin functions (if a Godot environment were available, but here we focus on text replacement).
