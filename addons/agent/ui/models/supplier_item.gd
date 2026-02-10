@tool
class_name AgentSupplierItem
extends PanelContainer

@onready var supplier_show: VBoxContainer = %SupplierShow
@onready var expend_model_button: TextureButton = %ExpendModelButton
@onready var setting_model_list: VBoxContainer = %SettingModelList
@onready var supplier_edit: VBoxContainer = %SupplierEdit
@onready var save_button: Button = %SaveButton
@onready var supplier_title: Label = %SupplierTitle
@onready var add_model_button: Button = %AddModelButton
@onready var check_model_button: Button = %CheckModelButton
@onready var remove_supplier_button: Button = %RemoveSupplierButton
@onready var check_supplier_request: HTTPRequest = $CheckSupplierRequest

# Editing related
@onready var supplier_name: LineEdit = %SupplierName
@onready var supplier_api_type: OptionButton = %SupplierAPIType
@onready var supplier_base_url: LineEdit = %SupplierBaseURL
@onready var supplier_secret_key: LineEdit = %SupplierSecretKey
@onready var supplier_api_type_tips: RichTextLabel = %SupplierAPITypeTips

const SETTING_MODEL_ITEM = preload("uid://t8tpl55g2wg0")

var model_manager_window: Window = null

const MODEL_MANAGER = preload("uid://dr7g6mrkb8u3e")

signal save
signal remove

const ProviderConfig = [
	{
		"name": "OpenAI",
		"provider": "openai"
	},
	{
		"name": "DeepSeek",
		"provider": "deepseek"
	},
	{
		"name": "Ollama",
		"provider": "ollama"
	}
]

enum MoreActionType {
	Edit = 0,
	Remove = 1
}
var supplier_info: ModelConfig.SupplierInfo = null


func _ready() -> void:
	supplier_info = ModelConfig.SupplierInfo.new()
	expend_model_button.toggled.connect(on_toggle_expend_model_button)
	save_button.pressed.connect(on_click_save_button)
	supplier_api_type.item_selected.connect(_on_provider_changed)
	remove_supplier_button.pressed.connect(_on_remove_supplier)
	add_model_button.pressed.connect(on_add_model_button_click)
	supplier_api_type_tips.visible = supplier_api_type.get_item_index(supplier_api_type.get_selected_id()) == 0
	check_model_button.pressed.connect(on_check_model_button_click)

func on_toggle_expend_model_button(toggle_on: bool):
	expend_model_button.flip_v = toggle_on
	setting_model_list.visible = toggle_on


func _on_remove_supplier():
	if AlphaAgentPlugin.global_setting.model_manager.get_supplier_by_id(supplier_info.id) != null:
		AlphaAgentPlugin.global_setting.model_manager.remove_supplier(supplier_info)
		remove.emit()

func on_click_save_button():
	refresh_setting_model_list()
	supplier_title.text = supplier_name.text
	supplier_info.name = supplier_name.text
	supplier_info.base_url = supplier_base_url.text
	supplier_info.api_key = supplier_secret_key.text
	supplier_info.provider = ProviderConfig[supplier_api_type.get_selected_id()]["provider"]
	if AlphaAgentPlugin.global_setting.model_manager.get_supplier_by_id(supplier_info.id) == null:
		AlphaAgentPlugin.global_setting.model_manager.add_supplier(supplier_info)
		alert("Creation Successful", "Creation successful, please return to the chat page to use it")
	else:
		AlphaAgentPlugin.global_setting.model_manager.update_supplier(supplier_info.id, supplier_info)
		var singleton = AlphaAgentSingleton.get_instance()
		singleton.models_changed.emit()

		save.emit()
		alert("Save Successful", "Save successful, please return to the chat page to use it")


func refresh_setting_model_list():
	var model_count = setting_model_list.get_child_count()
	if model_count > 0:
		for i in range(model_count):
			setting_model_list.get_child(model_count - 1 - i).queue_free()

	for model in supplier_info.models:
		var new_model := SETTING_MODEL_ITEM.instantiate() as AgentSettingModelItem
		setting_model_list.add_child(new_model)
		new_model.set_setting_model_info(model)
		new_model.edit.connect(handle_edit_model)
		new_model.remove.connect(handle_remove_model.bind(new_model))

func set_supplier_info(supplier: ModelConfig.SupplierInfo):
	supplier_info = supplier
	supplier_title.text = supplier_info.name

	refresh_setting_model_list()
	init_edit_fields()

func handle_edit_model(model: ModelConfig.ModelInfo):
	on_click_edit_model_button(model)

func handle_remove_model(new_model: AgentSettingModelItem):
	new_model.queue_free()

func init_edit_fields():
	if supplier_info == null:
		return
	supplier_name.text = supplier_info.name
	supplier_base_url.text = supplier_info.base_url
	supplier_secret_key.text = supplier_info.api_key
	var idx = -1
	for i in range(ProviderConfig.size()):
		if ProviderConfig[i].provider == supplier_info.provider:
			idx = i
			break
	supplier_api_type.select(idx)
	supplier_api_type_tips.visible = supplier_api_type.get_item_index(supplier_api_type.get_selected_id()) == 0


# Open model management window
func on_click_edit_model_button(model_info: ModelConfig.ModelInfo = null):
	model_manager_window = MODEL_MANAGER.instantiate()
	get_tree().root.add_child(model_manager_window)
	model_manager_window.set_supplier_info(supplier_info)
	model_manager_window.set_edit_model(model_info)

	# Bind signals, trigger global model change signal after modifying the model
	var singleton = AlphaAgentSingleton.get_instance()
	model_manager_window.models_changed.connect(singleton.models_changed.emit)
	model_manager_window.create_model.connect(on_create_model)
	model_manager_window.popup_centered(Vector2i(600, 500))
	# Destroy when the window is closed
	model_manager_window.close_requested.connect(func():
		model_manager_window.queue_free()
	)

func _on_provider_changed(index: int):
	_update_default_api_base(index)
	supplier_api_type_tips.visible = supplier_api_type.get_item_index(supplier_api_type.get_selected_id()) == 0

func _update_default_api_base(provider_index: int):
	match provider_index:
		0: # OpenAI
			supplier_base_url.text = "https://api.openai.com"
			supplier_secret_key.placeholder_text = "sk-..."
		1: # DeepSeek
			supplier_base_url.text = "https://api.deepseek.com"
			supplier_secret_key.placeholder_text = "sk-..."
		2: # Ollama
			supplier_base_url.text = "http://localhost:11434"
			supplier_secret_key.text = ""
			supplier_secret_key.placeholder_text = "Ollama does not require an API Key"

func update_current_model():
	if supplier_info.id == AlphaAgentPlugin.global_setting.model_manager.current_supplier_id:
		expend_model_button.flip_v = true
		setting_model_list.visible = true
		expend_model_button.button_pressed = true
	for model_item in setting_model_list.get_children():
		model_item.update_current_model()

func on_add_model_button_click():
	on_click_edit_model_button()

func on_create_model():
	refresh_setting_model_list()

func on_check_model_button_click():
	check_model_button.disabled = true

	check_supplier_request.request_completed.connect(self._http_request_completed, CONNECT_ONE_SHOT)

	var headers = [
		"Accept: application/json",
		"Authorization: Bearer %s" % supplier_secret_key.text,
		"Content-Type: application/json"
	]

	# Execute a GET request. The following URL will return the result as JSON.
	var error = check_supplier_request.request(supplier_base_url.text + "/v1/models", headers)
	if error != OK:
		alert("Verification Failed", "An error occurred during the HTTP request.")
		check_model_button.disabled = false


# Called when the HTTP request is completed.
func _http_request_completed(result, response_code, headers, body):
	check_model_button.disabled = false
	var json = JSON.new()
	json.parse(body.get_string_from_utf8())
	var response = json.get_data()
	if response == null:
		alert("Verification Failed", "Failed to retrieve any model list. Please check the configuration.")
	else:
		alert("Verification Successful", "The supplier has been verified successfully and can be used normally")

func alert(title, text):
	var dialog = AcceptDialog.new()
	dialog.close_requested.connect(dialog.queue_free)
	dialog.confirmed.connect(dialog.queue_free)
	dialog.title = title
	dialog.dialog_text = text
	dialog.transient = true
	add_child(dialog)
	dialog.popup_centered()
