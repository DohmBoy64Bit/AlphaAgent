@tool
class_name OpenAIChat
extends Node

## Generic OpenAI-compliant non-streaming chat client

## API Base URL
@export var api_base: String = "https://api.openai.com"
## API Secret Key
@export var secret_key: String = ''
## Model Name
@export var model_name: String = "gpt-3.5-turbo"
## Whether to use deep thinking (DeepSeek specific)
@export var use_thinking: bool = false
## Temperature, higher values result in more random output, default is 1
@export_range(0.0, 2.0, 0.1) var temperature: float = 1.0
## Positive values reduce the likelihood of the model repeating the same content
@export_range(-2.0, 2.0, 0.1) var frequency_penalty: float = 0
## Positive values increase the likelihood of the model talking about new topics
@export_range(-2.0, 2.0, 0.1) var presence_penalty: float = 0
## Maximum output length
@export var max_tokens: int = 8192
## Response format type
@export_enum("text", "json_object") var response_format: String = "text"
## Provider type
@export var provider: String = "openai"

## Signal emitted when generation is finished
signal generate_finish(msg: String, think_msg: String)

## HTTPRequest node for sending requests
var http_request: HTTPRequest = null
## Whether generation is in progress
var generatting: bool = false

func _ready() -> void:
	var node = HTTPRequest.new()
	add_child(node)
	http_request = node

## Send request
func post_message(messages: Array[Dictionary]):
	# Prepare request headers
	var headers = [
		"Accept: application/json",
		"Authorization: Bearer %s" % secret_key,
		"Content-Type: application/json"
	]

	# Prepare request body
	var model = model_name
	if provider == "deepseek" and use_thinking:
		model = "deepseek-reasoner"
	
	var request_data = {
		"messages": messages,
		"model": model,
		"frequency_penalty": frequency_penalty,
		"max_tokens": max_tokens,
		"presence_penalty": presence_penalty,
		"response_format": {
			"type": response_format
		},
		"stream": false,
		"temperature": temperature,
		"top_p": 1,
		"tools": null,
		"tool_choice": "none",
	}
	
	# Note: enable_thinking parameter is not supported by all providers
	# Reasoning models from providers like Doubao automatically return reasoning_content without extra parameters
	
	var request_body = JSON.stringify(request_data)
	
	if not http_request.request_completed.is_connected(_http_request_completed):
		http_request.request_completed.connect(_http_request_completed)

	# Construct full URL
	var url = api_base
	# Remove trailing slash
	if url.ends_with("/"):
		url = url.substr(0, url.length() - 1)
	
	# Check if full path is already included
	if url.ends_with("/chat/completions"):
		# Already full path, no need to add
		pass
	elif url.ends_with("/v3"):
		# Doubao and others use v3, only add /chat/completions
		url += "/chat/completions"
	elif url.ends_with("/v1"):
		# Standard OpenAI, only add /chat/completions
		url += "/chat/completions"
	else:
		# Default to adding full /v1/chat/completions
		url += "/v1/chat/completions"
	
	# Send POST request
	var err = http_request.request(url, headers, HTTPClient.METHOD_POST, request_body)
	generatting = true
	if err != OK:
		push_error("Request failed: " + str(err))
		return

func _http_request_completed(_result, _response_code, _headers, body: PackedByteArray):
	generatting = false
	var json = JSON.new()
	var err = json.parse(body.get_string_from_utf8())
	if err != OK:
		push_error("JSON parse error: " + json.get_error_message())
		push_error(body.get_string_from_utf8())
		return

	var data = json.get_data()
	if data and data.has("choices"):
		var choices := data["choices"] as Array
		if choices.size() > 0:
			var message_data = choices[0].get("message", {})
			var content = message_data.get("content", "")
			# Support reasoning_content (e.g., SiliconFlow and other providers)
			var think_msg = message_data.get("reasoning_content", "")
			generate_finish.emit(content, think_msg)
	else:
		# Check if it is an error response
		if data.has("error"):
			var error_info = data["error"]
			var error_msg = "API Error"
			if error_info is Dictionary:
				if error_info.has("message"):
					error_msg = error_info["message"]
				if error_info.has("type"):
					error_msg += " (Type: " + str(error_info["type"]) + ")"
			push_error(error_msg)
			print("Full error message: ", JSON.stringify(data))
		else:
			print(data)
			push_error("Invalid response structure")

## Close/Cancel request
func close():
	if http_request:
		http_request.cancel_request()
		generatting = false
