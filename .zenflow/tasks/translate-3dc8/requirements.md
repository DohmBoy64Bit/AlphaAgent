# Requirements - AlphaAgent Project Translation

## Project Overview
AlphaAgent is a Godot 4 AI Agent plugin. The goal is to perform a full, thorough translation of the entire repository from Chinese (Simplified) to English.

## Scope of Work
The translation covers **all Chinese (Simplified) text** in the repository, including:
- **Documentation**: All Markdown (.md) files, READMEs, guides, developer notes, and embedded documentation inside scripts or resources.
- **In-code comments**: All comments (including multi-line) in GDScript (`.gd`) files.
- **UI Text**: Hardcoded strings, labels, tooltips, menu items, plugin names, panel titles, and editor descriptions.
- **Configuration & Prompts**: System prompts and configuration files containing human-readable text.
- **Tool Metadata**: Descriptions, group names, and parameter descriptions for the AI tools.
- **Examples & Tutorials**: Any usage instructions or example code provided in the repo.

## Implementation Details

### 1. Documentation
- `README.md`
- `CHANGELOG.md`
- `TODOLIST.md`
- `docs/tools.md`
- `addons/agent/prompt/system_zh.md` (Update/Translate content)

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
- **Technical Accuracy**: Prioritize developer intent over literal translation. Use standard Godot terminology (e.g., "Node", "Scene", "Signal", "Inspector", "AutoLoad").
- **Consistency**: Maintain uniform terminology across all files.
- **Preserve Behavior**: Do NOT modify code logic or variable names unless absolutely necessary for English UI compatibility.
- **Formatting & Encoding**: Keep existing formatting, indentation, file structure, encoding, and line endings unchanged.
- **Ambiguity**: Choose the most likely technical interpretation and mark any uncertainties for the translation report.
- **Regex Verification**: Use `[\u4e00-\u9fa5]` to ensure no Chinese characters remain.

## Work Process
- **Incremental approach**: Work file-by-file, grouping changes logically by folder (e.g., `/addons/`, `/docs/`, root).
- **Progress tracking**: Provide a brief summary after completing each major section.

## Verification & Output
- **Full translation**: Return files in their original locations and formats.
- **Final Translation Report**:
    - List of all files translated.
    - Summary of major terminology choices.
    - Any ambiguities or assumptions made.
    - Any text that could not be translated confidently and why.
- **Technical Check**: Ensure the plugin remains functional and matches existing coding styles.
