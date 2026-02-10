@tool
class_name OllamaChatStream
extends Node

## Ollama streaming chat client

## API Base URL (default local Ollama)
@export var api_base: String = "http://localhost:11434"
## Model Name
@export var model_name: String = "llama3:8b"
## Whether to use thinking mode (supported by reasoning models like deepseek-r1)
@export var use_thinking: bool = false
## Temperature, higher values result in more random output, default is 0.8
@export_range(0.0, 2.0, 0.1) var temperature: float = 0.8
## Maximum output length
@export var max_tokens: int = 4096
## Whether to output debug logs
@export var print_log: bool = false
## Tools available for the model to call
@export var tools: Array = []

## Normal message signal
signal message(msg: String)
## Thinking content signal
signal think(msg: String)
## Generation finish signal
signal generate_finish(finish_reason: String, total_tokens: float)
## Use tool signal
signal use_tool(tool_calls: Array[AgentModelUtils.ToolCallsInfo])
## Returning tool use request signal
signal response_use_tool
## Error signal
signal error(error_info: Dictionary)

var tool_calls: Array[AgentModelUtils.ToolCallsInfo] = []

## HTTPClient for sending requests
@onready var http_client: HTTPClient = HTTPClient.new()

var generatting: bool = false

## Send request
func post_message(messages: Array[Dictionary]):
	tool_calls = []
	if print_log: print("Ollama request message list: ", messages)

	# Prepare request headers
	var headers = [
		"Accept: application/json",
		"Content-Type: application/json"
	]

	# Prepare request body - Ollama format
	var request_data = {
		"model": model_name,
		"messages": messages,
		"stream": true,
		"options": {
			"temperature": temperature,
			"num_predict": max_tokens
		}
	}

	# Add thinking mode support
	if use_thinking:
		request_data["think"] = true

	# Add tool support
	if tools.size() > 0:
		request_data["tools"] = tools

	var request_body = JSON.stringify(request_data)

	if print_log: print("Ollama request body: ", request_body)

	# Parse API URL
	var url_parts = api_base.replace("https://", "").replace("http://", "").split("/", false, 1)
	var host_and_port = url_parts[0]
	var use_tls = api_base.begins_with("https://")

	# Parse host and port
	var host = host_and_port
	var port = 443 if use_tls else 11434
	if ":" in host_and_port:
		var parts = host_and_port.split(":", false, 2)
		host = parts[0]
		if parts.size() > 1:
			port = int(parts[1])

	if print_log:
		print("Ollama Connect Host: ", host)
		print("Ollama Connect Port: ", port)

	var connect_err = http_client.connect_to_host(host, port,
												  TLSOptions.client() if use_tls else null)
	if connect_err != OK:
		error.emit({
			"error_msg": "Connection failed",
			"data": connect_err
		})
		return

	# Wait for connection
	while http_client.get_status() == HTTPClient.STATUS_CONNECTING or \
		  http_client.get_status() == HTTPClient.STATUS_RESOLVING:
		http_client.poll()
		await get_tree().process_frame

	if http_client.get_status() != HTTPClient.STATUS_CONNECTED:
		error.emit({
			"error_msg": "Connection failed",
			"data": http_client.get_status()
		})
		return

	# Send request - Ollama uses /api/chat endpoint
	var path = "/api/chat"

	# If api_base contains path part, it needs to be handled
	if url_parts.size() > 1 and url_parts[1] != "":
		var base_path = "/" + url_parts[1]
		if base_path.ends_with("/"):
			base_path = base_path.substr(0, base_path.length() - 1)

		# If base_path already contains /api, only add /chat
		if base_path.ends_with("/api"):
			path = base_path + "/chat"
		elif base_path == "/api/chat":
			# Already full path
			path = base_path
		else:
			# Otherwise add full /api/chat
			path = base_path + "/api/chat"

	if print_log:
		print("Ollama Request Host: ", host)
		print("Ollama Request Path: ", path)
		print("Ollama Request Model: ", model_name)

	var err = http_client.request(HTTPClient.METHOD_POST, path, headers, request_body)
	if err != OK:
		error.emit({
			"error_msg": "Request failed",
			"data": err
		})
		return

	generatting = true

	# Wait for response headers
	while http_client.get_status() == HTTPClient.STATUS_REQUESTING:
		http_client.poll()
		await get_tree().process_frame

	if http_client.get_status() != HTTPClient.STATUS_BODY and \
	   http_client.get_status() != HTTPClient.STATUS_CONNECTED:
		error.emit({
			"error_msg": "Response failed",
			"data": http_client.get_status()
		})
		generatting = false
		return

	# Check response code
	if http_client.get_response_code() != 200:
		var body_chunks = PackedByteArray()
		while http_client.get_status() == HTTPClient.STATUS_BODY:
			http_client.poll()
			var chunk = http_client.read_response_body_chunk()
			if chunk.size() > 0:
				body_chunks.append_array(chunk)
			await get_tree().process_frame

		var error_body = body_chunks.get_string_from_utf8()
		error.emit({
			"error_msg": "HTTP Error: " + str(http_client.get_response_code()),
			"data": error_body
		})
		generatting = false
		return

	# Read streaming response
	var buffer = PackedByteArray()
	while http_client.get_status() == HTTPClient.STATUS_BODY:
		http_client.poll()
		var chunk = http_client.read_response_body_chunk()
		if chunk.size() > 0:
			buffer.append_array(chunk)
			_process_buffer(buffer)
		await get_tree().process_frame

	generatting = false

## Process streaming response buffer
func _process_buffer(buffer: PackedByteArray):
	var text = buffer.get_string_from_utf8()
	var lines = text.split("\n")

	for i in range(lines.size() - 1):
		var line = lines[i].strip_edges()

		# Ollama returns JSON directly, no "data: " prefix needed
		if line.is_empty() or not line.begins_with("{"):
			continue

		# Validate JSON completeness
		if not _is_valid_json_string(line):
			if print_log:
				print("Ollama skip incomplete JSON: ", line.substr(0, 50))
			continue

		var json = JSON.parse_string(line)
		if json != null and json is Dictionary:
			_process_chunk(json)
		elif print_log:
			print("Ollama JSON parse failed: ", line.substr(0, 100))

	# Retain the last line (might be incomplete)
	if lines.size() > 0:
		buffer.clear()
		buffer.append_array(lines[-1].to_utf8_buffer())

## Simple JSON string validation
func _is_valid_json_string(json_str: String) -> bool:
	if json_str.is_empty():
		return false

	var brace_count = 0
	var bracket_count = 0
	var in_string = false
	var escape_next = false

	for i in range(json_str.length()):
		var c = json_str[i]

		if escape_next:
			escape_next = false
			continue

		if c == "\\":
			escape_next = true
			continue

		if c == '"':
			in_string = !in_string
			continue

		if in_string:
			continue

		if c == "{":
			brace_count += 1
		elif c == "}":
			brace_count -= 1
		elif c == "[":
			bracket_count += 1
		elif c == "]":
			bracket_count -= 1

	return brace_count == 0 and bracket_count == 0 and not in_string

## Process Ollama format data chunk
func _process_chunk(data: Dictionary):
	# Ollama response format:
	# {
	#   "model": "llama3:8b",
	#   "created_at": "2023-12-12T14:13:43.416799Z",
	#   "message": {
	#     "role": "assistant",
	#     "content": "Hello! How are you today?",
	#     "tool_calls": [...]  // Optional: Tool calls
	#   },
	#   "done": false
	# }

	if data.has("error"):
		error.emit({
			"error_msg": "Ollama error",
			"data": data["error"]
		})
		return

	if data.has("message"):
		var msg = data["message"]

		# Handle thinking content (reasoning models like deepseek-r1)
		if msg.has("thinking") and msg["thinking"] != null and msg["thinking"] != "":
			think.emit(msg["thinking"])

		# Handle content
		if msg.has("content") and msg["content"] != null and msg["content"] != "":
			message.emit(msg["content"])

		# Handle tool calls
		if msg.has("tool_calls"):
			_process_tool_calls(msg["tool_calls"])

	# Check if finished
	if data.get("done", false):
		# Emit signal if there are tool calls
		if tool_calls.size() > 0:
			use_tool.emit(tool_calls)

		var total_tokens = 0.0
		if data.has("prompt_eval_count"):
			total_tokens += float(data["prompt_eval_count"])
		if data.has("eval_count"):
			total_tokens += float(data["eval_count"])

		if print_log:
			print("Ollama generation finished, total tokens: ", total_tokens)

		generate_finish.emit("stop", total_tokens)

## Handle tool calls
func _process_tool_calls(tool_calls_data: Array):
	if tool_calls_data.is_empty():
		return

	response_use_tool.emit()

	for tool_call_data in tool_calls_data:
		if not tool_call_data is Dictionary:
			continue

		var tool_call = AgentModelUtils.ToolCallsInfo.new()

		if tool_call_data.has("id"):
			tool_call.id = tool_call_data["id"]

		if tool_call_data.has("type"):
			tool_call.type = tool_call_data["type"]

		if tool_call_data.has("function"):
			var func_data = tool_call_data["function"]
			if func_data.has("name"):
				tool_call.function.name = func_data["name"]
			if func_data.has("arguments"):
				# Ollama might return string or dictionary
				if func_data["arguments"] is String:
					tool_call.function.arguments = func_data["arguments"]
				else:
					tool_call.function.arguments = JSON.stringify(func_data["arguments"])

		tool_calls.append(tool_call)

## Close connection
func close():
	if http_client:
		http_client.close()
		generatting = false
