@tool
class_name OpenAIChatStream
extends Node

## Generic OpenAI-compliant streaming chat client, supports all OpenAI-compatible services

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
@export var max_tokens: int = 4096
## Whether to output debug logs
@export var print_log: bool = false
## Tools available for the model to call
@export var tools: Array = []
## Provider type (for special processing)
@export var provider: String = "openai"

## Normal message signal
signal message(msg: String)
## Thinking content signal (DeepSeek specific)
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
	if print_log: print("Request message list: ", messages)

	# Prepare request headers
	var headers = [
		"Accept: application/json",
		"Authorization: Bearer %s" % secret_key,
		"Content-Type: application/json"
	]

	# Prepare request body
	var request_data = {
		"messages": messages,
		"model": model_name,
		"frequency_penalty": frequency_penalty,
		"max_tokens": max_tokens,
		"presence_penalty": presence_penalty,
		"stream": true,
		"temperature": temperature,
		"top_p": 1,
	}

	if tools.size() > 0:
		request_data["tools"] = tools

	var request_body = JSON.stringify(request_data)

	if print_log: print("Request body: ", request_body)

	# Parse API URL
	var url_parts = api_base.replace("https://", "").replace("http://", "").split("/", false, 1)
	var host = url_parts[0]
	var use_tls = api_base.begins_with("https://")

	var connect_err = http_client.connect_to_host(host, 443 if use_tls else 80,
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

	# Send request
	var path = "/v1/chat/completions"
	if url_parts.size() > 1 and url_parts[1] != "":
		# If API base contains path, concatenate path
		var base_path = "/" + url_parts[1]
		# Remove trailing slash
		if base_path.ends_with("/"):
			base_path = base_path.substr(0, base_path.length() - 1)

		# Check path condition - from specific to general
		if base_path.ends_with("/chat/completions"):
			# Already full path (e.g., Doubao: /api/v3/chat/completions)
			path = base_path
		elif base_path.ends_with("/v3"):
			# Doubao and others use v3, only add /chat/completions
			path = base_path + "/chat/completions"
		elif base_path.ends_with("/v1"):
			# Standard OpenAI, only add /chat/completions
			path = base_path + "/chat/completions"
		else:
			# Default to adding full /v1/chat/completions
			path = base_path + "/v1/chat/completions"

	if print_log:
		print("Request Host: ", host)
		print("Request Path: ", path)
		print("Request Model: ", model_name)

	var err = http_client.request(HTTPClient.METHOD_POST, path, headers, request_body)
	if err != OK:
		error.emit({
			"error_msg": "Request failed",
			"data": err
		})
		return

	generatting = true

	# Wait for response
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

		# Handle [DONE] marker
		if line == "[DONE]" or line == "data: [DONE]":
			continue

		var data_str = ""

		# Check for "data: " prefix (standard OpenAI format)
		if line.begins_with("data: "):
			data_str = line.substr(6).strip_edges()
		# Try parsing without prefix (Doubao and other formats)
		elif line.begins_with("{"):
			data_str = line
		else:
			# Skip empty or invalid lines
			continue

		# Skip empty or incomplete data
		if data_str.is_empty():
			continue

		# Must start with { (ensure complete JSON object)
		if not data_str.begins_with("{"):
			if print_log and data_str.length() > 0:
				print("Skip non-JSON data: ", data_str.substr(0, 50))
			continue

		# Validate JSON completeness (simple bracket balance check)
		if not _is_valid_json_string(data_str):
			if print_log:
				print("Skip incomplete JSON: ", data_str.substr(0, 50))
			continue

		var json = JSON.parse_string(data_str)
		if json != null and json is Dictionary:
			_process_chunk(json)
		elif print_log:
			print("JSON parse failed or format error: ", data_str.substr(0, 100))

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

## Process data chunk
func _process_chunk(data: Dictionary):
	if not data.has("choices"):
		return

	var choices = data["choices"]
	if choices.is_empty():
		return

	var choice = choices[0]
	var delta = choice.get("delta", {})
	var finish_reason = choice.get("finish_reason", null)

	# Handle thinking content (supporting providers like SiliconFlow)
	if delta.has("reasoning_content") and delta["reasoning_content"] != null:
		think.emit(delta["reasoning_content"])

	# Handle normal messages
	if delta.has("content") and delta["content"] != null:
		message.emit(delta["content"])

	# Handle tool calls
	if delta.has("tool_calls"):
		_process_tool_calls(delta["tool_calls"])

	# Handle termination
	if finish_reason != null:
		if finish_reason == "tool_calls":
			use_tool.emit(tool_calls)

		var total_tokens = 0
		if data.has("usage"):
			total_tokens = data["usage"].get("total_tokens", 0)

		generate_finish.emit(finish_reason, total_tokens)

## Handle tool calls
func _process_tool_calls(tool_calls_data: Array):
	response_use_tool.emit()

	for tool_call_data in tool_calls_data:
		var index = tool_call_data.get("index", 0)

		# Ensure enough tool_calls slots
		while tool_calls.size() <= index:
			tool_calls.append(AgentModelUtils.ToolCallsInfo.new())

		var tool_call = tool_calls[index]

		if tool_call_data.has("id"):
			tool_call.id = tool_call_data["id"]

		if tool_call_data.has("type"):
			tool_call.type = tool_call_data["type"]

		if tool_call_data.has("function"):
			var func_data = tool_call_data["function"]
			if func_data.has("name"):
				tool_call.function.name = func_data["name"]
			if func_data.has("arguments"):
				tool_call.function.arguments += func_data["arguments"]

## Close connection
func close():
	if http_client:
		http_client.close()
		generatting = false
