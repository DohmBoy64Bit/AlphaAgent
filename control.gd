@tool
extends Control
class_name VOptionButton

@onready var menu_button: Button = $MenuButton

# Use text property directly, no hidden variable needed
@export_multiline var text: String = "":
	set(value):
		text = value  # Set text directly
		_update_button_text()
	get:
		return text

func _ready() -> void:
	_update_button_text()

# Helper function to update button text
func _update_button_text():
	# Ensure menu_button is ready
	if menu_button == null:
		menu_button = get_node_or_null("MenuButton")
	
	if is_instance_valid(menu_button):
		menu_button.text = text



# Ensure correct property display in editor
#func _get_property_list():
	#var properties = []
	#properties.append({
		#"name": "text",
		#"type": TYPE_STRING,
		#"usage": PROPERTY_USAGE_DEFAULT | PROPERTY_USAGE_EDITOR,
		#"hint": PROPERTY_HINT_MULTILINE_TEXT,
		#"hint_string": ""
	#})
	#return properties
