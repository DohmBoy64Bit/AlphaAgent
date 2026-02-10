# Technical Specification: Full Project Translation to English

## Technical Context
- **Language**: GDScript (.gd), Godot Scenes (.tscn), Markdown (.md), Godot Configuration (.cfg, .godot, .tres).
- **Engine**: Godot 4.5.1
- **Goal**: Translate all Chinese (Simplified) text to clear, natural English while preserving technical meaning and code behavior.

## Implementation Approach
The translation will be performed across several layers of the project:

### 1. Documentation and Prompts (Markdown and Resources)
- Translate `README.md`, `CHANGELOG.md`, `TODOLIST.md`, and `docs/tools.md`.
- Translate `addons/agent/prompt/system_zh.md`.
- Update `addons/agent/config.tres` with the translated `system_prompt`.
- Translate `WORKFLOW_PROMPT` and default role configurations in `addons/agent/scripts/role_config.gd`.

### 2. Tool Definitions and Metadata (GDScript and Config)
- Translate tool descriptions and group names in `addons/agent/tools/tools.gd`.
- Translate the plugin description in `addons/agent/plugin.cfg`.
- Translate model names and provider names in `addons/agent/scripts/model_config.gd`.

### 3. UI and Scenes (TSCN and UI Scripts)
- Translate static text in all `.tscn` files under `addons/agent/ui/`.
- Translate UI-related strings, labels, tooltips, and error messages in GDScript files under `addons/agent/ui/`.
- Ensure that UI layouts (like minimum widths or separations) are still appropriate for English text, which tends to be longer than Chinese.

### 4. Code Comments
- Translate all Chinese comments in GDScript files to English.

## Source Code Structure Changes
- No structural changes to code logic.
- Filenames will generally be preserved unless specifically requested otherwise (e.g., `system_zh.md` content will be translated, but the filename may stay the same to avoid breaking unknown dynamic references).

## Data Model / API / Interface Changes
- **No changes to function names, variable names (except where they are used as UI labels), or API endpoints.**
- **No changes to JSON keys in configuration files.**

## Delivery Phases
- **Phase 1: Documentation and Prompts**: Translate all `.md` files and `config.tres`.
- **Phase 2: Core Configuration and Tools**: Translate `role_config.gd`, `model_config.gd`, `tools.gd`, and `plugin.cfg`.
- **Phase 3: UI and Scenes**: Translate all `.tscn` files and UI-related `.gd` files.
- **Phase 4: Verification and Final Report**: Conduct a full review of the translated project.

## Verification Approach
- **Manual Review**: Verify that all translated text is natural and technically accurate.
- **Syntax Check**: Ensure that GDScript and TSCN files remain valid and can be loaded by Godot.
- **Visual Consistency**: Check that translated UI strings fit within their respective UI components.
