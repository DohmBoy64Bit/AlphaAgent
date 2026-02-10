@tool
class_name OllamaChat
extends Node

## Ollama non-streaming chat client (used for scenarios like title generation)

## API Base URL (default local Ollama)
@export var api_base: String = "http://localhost:11434"
## Model Name
@export var model_name: String = "llama3:8b"
## Temperature, higher values result in more random output, default is 0.8
@export_range(0.0, 2.0, 0.1) var temperature: float = 0.8
## Maximum output length
@export var max_tokens: int = 4096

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
		"Content-Type: application/json"
	]

	# Prepare request body - Ollama format
	var request_data = {
		"model": model_name,
		"messages": messages,
		"stream": false,
		"options": {
			"temperature": temperature,
			"num_predict": max_tokens
		}
	}

	var request_body = JSON.stringify(request_data)

	if not http_request.request_completed.is_connected(_http_request_completed):
		http_request.request_completed.connect(_http_request_completed)

	# Construct full URL - Ollama uses /api/chat endpoint
	var url = api_base
	if url.ends_with("/"):
		url = url.substr(0, url.length() - 1)

	# Check if api_base already contains /api path
	if url.ends_with("/api"):
		url += "/chat"
	else:
		url += "/api/chat"

	# Send POST request
	var err = http_request.request(url, headers, HTTPClient.METHOD_POST, request_body)
	generatting = true
	if err != OK:
		push_error("Ollama request failed: " + str(err))
		return

func _http_request_completed(_result, response_code, _headers, body: PackedByteArray):
	generatting = false

	if response_code != 200:
		push_error("Ollama HTTP Error: " + str(response_code))
		push_error(body.get_string_from_utf8())
		return

	var json = JSON.new()
	var err = json.parse(body.get_string_from_utf8())
	if err != OK:
		push_error("Ollama JSON parse error: " + json.get_error_message())
		push_error(body.get_string_from_utf8())
		return

	var data = json.get_data()

	# Ollama response format:
	# {
	#   "model": "llama3:8b",
	#   "created_at": "2023-12-12T14:13:43.416799Z",
	#   "message": {
	#     "role": "assistant",
	#     "content": "Hello! How are you today?"
	#   },
	#   "done": true,
	#   "done_reason": "stop"
	# }

	if data and data.has("message"):
		var message_data = data["message"]
		var content = message_data.get("content", "")
		var thinking = message_data.get("thinking", "")
		generate_finish.emit(content, thinking)
	elif data and data.has("error"):
		push_error("Ollama API Error: " + str(data["error"]))
	else:
		push_error("Ollama invalid response structure")
		print("Response data: ", JSON.stringify(data))

## Close/Cancel request
func close():
	if http_request:
		http_request.cancel_request()
		generatting = false
