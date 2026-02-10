# Full SDD workflow

## Configuration
- **Artifacts Path**: .zenflow/tasks/translate-3dc8

---

## Workflow Steps

### [x] Step: Requirements
<!-- chat-id: 0cd866d4-de33-4cfb-9ab0-3c49bf851f9e -->

Create a Product Requirements Document (PRD) based on the feature description.

1. Review existing codebase to understand current architecture and patterns
2. Analyze the feature definition and identify unclear aspects
3. Ask the user for clarifications on aspects that significantly impact scope or user experience
4. Make reasonable decisions for minor details based on context and conventions
5. If user can't clarify, make a decision, state the assumption, and continue

Save the PRD to `.zenflow/tasks/translate-3dc8/requirements.md`.

### [x] Step: Technical Specification
<!-- chat-id: ba785096-09d1-4163-8336-62b1addcf6b9 -->

Create a technical specification based on the PRD in `.zenflow/tasks/translate-3dc8/requirements.md`.

1. Review existing codebase architecture and identify reusable components
2. Define the implementation approach

Save to `.zenflow/tasks/translate-3dc8/spec.md` with:
- Technical context (language, dependencies)
- Implementation approach referencing existing code patterns
- Source code structure changes
- Data model / API / interface changes
- Delivery phases (incremental, testable milestones)
- Verification approach using project lint/test commands

### [x] Step: Planning

Create a detailed implementation plan based on `.zenflow/tasks/translate-3dc8/spec.md`.

1. Break down the work into concrete tasks
2. Each task should reference relevant contracts and include verification steps
3. Replace the Implementation step below with the planned tasks

### [x] Phase 1: Documentation and Prompts
<!-- chat-id: 6481df14-5dee-4f06-8606-9f43c8d8111d -->
- [x] Translate `README.md`
- [x] Translate `CHANGELOG.md`
- [x] Translate `TODOLIST.md`
- [x] Translate `docs/tools.md`
- [x] Translate `addons/agent/prompt/system_zh.md`
- [x] Translate `addons/agent/config.tres`

### [x] Phase 2: Core Configuration and Tools
<!-- chat-id: 83e92b8a-4e9a-4a03-9d3a-6959f7c9080d -->
- [x] Translate `addons/agent/plugin.cfg`
- [x] Translate `addons/agent/scripts/role_config.gd`
- [x] Translate `addons/agent/scripts/model_config.gd`
- [x] Translate `addons/agent/tools/tools.gd`

### [x] Phase 3: UI and Scenes
<!-- chat-id: ced14477-60a4-460e-8a77-ece7a6efd63d -->
- [x] Translate `addons/agent/ui/main_panel.tscn` and `addons/agent/ui/main_panel.gd`
- [x] Translate `addons/agent/ui/setting/setting.tscn` and `addons/agent/ui/setting/setting.gd`
- [x] Translate UI components in `addons/agent/ui/models/`, `role/`, `plan/`, `memory/`, `history/`, `chat/`, `help/`, `customdropdown/`
- [x] Translate `addons/agent/agent.gd`, `addons/agent/agent_singleton.gd`, and `control.gd`

### [ ] Phase 4: Verification and Final Report
<!-- chat-id: e86a0901-259f-4c3e-98c7-f17beba4f3b3 -->
- [ ] Verify no Chinese characters remain
- [ ] Ensure all GDScript files have valid syntax
- [ ] Create translation report
