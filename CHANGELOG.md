# Changelog

All notable changes to this project will be documented in this file.

## [0.3.0-bugfix-20260208] - 2026-02-08
### 🐛 Bug Fixes
- Remove "Novice Village" related content

## [0.3.0] - 2025-01-09

### ✨ New Features
- **UI**:
  - Refactor the styles of all Agent components and functional pages.
  - When the send key is Enter, Ctrl+Enter should create a new line.
  - Optimize various button styles.
- **Model Management**:
  - Add supplier configuration functionality, allowing calls to various OpenAI-style suppliers and Ollama. ([#1](https://github.com/925236118/AlphaAgent/pull/1))
  - Add multiple default suppliers and their models, optimize supplier management.
  - Add model management interface, add functionality to check if a supplier is available.
  - Add click-to-fetch model list functionality.
  - Refactor model calling nodes to be created on-demand, reducing the risk of secret_key leakage.
- **Role Functionality**:
  - Develop role prompt functionality. Add three default roles with related prompts and tool configurations.
- **Chat Functionality**:
  - Add stop and error display functionality.
  - Add completion hints and re-send functionality.
  - Add copy button.
  - Remove Ask and Agent modes.
- **Task Planning**:
  - Add task planning functionality and related UI.
  - Optimize task planning UI, clear task list when starting a new conversation.
- **Tools**:
  - Add TileSet information tool, encapsulate node retrieval functions.
  - Add command-line execution tool, defaulting to the project directory.
  - Add update_scene_node_property tool.
  - Add tool to attach resource files to specified properties (supports nested resources).
  - Add tool to assign resource references to specified properties of specified nodes.
- **History**:
  - Optimize history functionality.
  - Change history save location.
  - Change history and title buttons to Window popups.
- **Memory Functionality**
  - Optimize memory functionality page.

### 🐛 Bug Fixes
- Fix issue where clicking history multiple times creates multiple entries.
- Fix incorrect placeholder text in input box.
- Fix dropdown menu blocking input.
- Fix incorrect support tags displayed in model management.
- Remove security keys existing in the project.
- Fix tooltip text for all buttons ([#2](https://github.com/925236118/AlphaAgent/issues/2))

### 🔧 Improvements
- Remove history files and adjust settings path initialization logic.
- Improve plugin startup singleton pattern.
- Abstract AgentModelUtils class as a general utility set for all models.
- Update some tool descriptions and parameter limits.
- Streamline prompts.
- Modify help content.
- Add version number to global settings file to prevent cross-version interference.
- Add sponsorship link (iSponsorship).

## [0.2.0] - 2025-12-04

### ✨ New Features
- **Settings**:
  - Add settings interface and global Setting configuration system.
  - Add configuration option for using the reasoning/thinking feature.
  - Add option for whether to automatically expand reasoning content.
  - Add custom secret key option.
- **AI Assistant**:
  - Add feature to send message by pressing Enter in the input box.
  - Agent tool calls now support reasoning mode.
  - Can display request and response content for tool calls.
- **Tools**:
  - Optimize directory information query, allowing viewing of specific directories to reduce performance overhead and freezing in large projects.
  - Add image information retrieval tool.
  - Add auto-load setting tool (supports adding or removing).
  - Add editor file modification tool.
  - Add tool to call editor to open resources.
  - Add script syntax error check tool.

### 🐛 Bug Fixes
- Fix issue where a new conversation was needed after adding memory.
- Fix issue where tool call results were not restored when resuming history.
- Fix blocking issue when calling get_image_info.

### 🔧 Improvements
- Add minimum width for Agent panel.
- Update tools and error handling mechanism.
- Update prompts.
- Delete irrelevant files and optimize project structure.

## [0.1.0] - 2025-12-01

### ✨ New Features
- **AI Assistant**:
  - Add chat functionality and Ask/Agent modes.
  - Added conversation title generation functionality.
  - Completed history functionality (History Container), supporting viewing and management of past conversations.
  - Added memory functionality to enhance context understanding.
  - Introduced a configuration system for managing plugin settings.
- **Tools**:
  - Added script tools to assist development workflow. Added 7 tools.
- **UI**:
  - Added main panel UI and interface.
  - Added help page.
  - Main panel added links to official documentation/pages.
