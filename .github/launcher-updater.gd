extends Control

const DISCORD_URL := "https://discord.gg/7Yf58AMXe"
const GAME_EXE_RELATIVE_PATH := "Jogo/MeuJogo.exe"
const GAME_VERSION_RELATIVE_PATH := "Jogo/versao.txt"
const FONT_PATH := "res://assets/VCR_OSD_MONO_1.001.ttf"
const LAUNCHER_MANIFEST_URL := "https://raw.githubusercontent.com/RubensDeFariaESouza/Em-busca-da-waifu-prometida/main/atualizacao/launcher-manifest.json"
const LAUNCHER_DOWNLOAD_URL := "https://raw.githubusercontent.com/RubensDeFariaESouza/Em-busca-da-waifu-prometida/main/atualizacao/launcher/MeuJogoLauncher.exe"
const MANIFEST_URL := "https://raw.githubusercontent.com/RubensDeFariaESouza/Em-busca-da-waifu-prometida/main/atualizacao/manifest.json"
const MANIFEST_FALLBACK_URL := "https://api.github.com/repos/RubensDeFariaESouza/Em-busca-da-waifu-prometida/contents/atualizacao/manifest.json?ref=main"
const UPDATE_BASE_URL := "https://raw.githubusercontent.com/RubensDeFariaESouza/Em-busca-da-waifu-prometida/main/atualizacao/"
const STAGING_DIR_NAME := ".destiny_bond_update"

var _manifest: Dictionary = {}
var _manifest_fallback_attempted := false
var _manifest_primary_network_error := false
var _manifest_primary_error_message := ""
var _pending_downloads: Array = []
var _download_index := 0
var _updating := false
var _start_button: TextureButton
var _status_label: Label

func _ready() -> void:
    _apply_font()
    _build_interface()
    _check_launcher_updates()

func _apply_font() -> void:
    var custom_font: Font = load(FONT_PATH)
    if custom_font:
        var custom_theme := Theme.new()
        custom_theme.default_font = custom_font
        custom_theme.default_font_size = 30
        theme = custom_theme

func _build_interface() -> void:
    var background := ColorRect.new()
    background.color = Color.WHITE
    background.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
    background.mouse_filter = Control.MOUSE_FILTER_IGNORE
    add_child(background)

    var drag_area := Control.new()
    drag_area.position = Vector2.ZERO
    drag_area.size = Vector2(1390, 78)
    drag_area.mouse_filter = Control.MOUSE_FILTER_STOP
    drag_area.gui_input.connect(_on_drag_area_input)
    add_child(drag_area)

    var separator := ColorRect.new()
    separator.color = Color.BLACK
    separator.position = Vector2(0, 85)
    separator.size = Vector2(1536, 4)
    separator.mouse_filter = Control.MOUSE_FILTER_IGNORE
    add_child(separator)

    _add_image_button("minimizar.png", Rect2(1414, 16, 42, 28), _minimize_window)
    _add_image_button("fechar.png", Rect2(1474, 14, 42, 44), _close_window)
    _add_image_button("discord.png", Rect2(1405, 145, 92, 70), _open_discord)

    _start_button = TextureButton.new()
    _start_button.texture_normal = load("res://assets/botao_iniciar.png")
    _start_button.texture_hover = load("res://assets/botao_iniciar.png")
    _start_button.texture_pressed = load("res://assets/botao_iniciar.png")
    _start_button.ignore_texture_size = true
    _start_button.stretch_mode = TextureButton.STRETCH_SCALE
    _start_button.position = Vector2(992, 580)
    _start_button.size = Vector2(334, 141)
    _start_button.disabled = true
    _start_button.pressed.connect(_start_game)
    add_child(_start_button)

    var start_label := Label.new()
    start_label.text = "Iniciar"
    start_label.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
    start_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
    start_label.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
    start_label.add_theme_font_size_override("font_size", 42)
    start_label.add_theme_color_override("font_color", Color("#080808"))
    start_label.mouse_filter = Control.MOUSE_FILTER_IGNORE
    _start_button.add_child(start_label)

    var login_icon := TextureRect.new()
    login_icon.texture = load("res://assets/login.png")
    login_icon.position = Vector2(1270, 570)
    login_icon.size = Vector2(150, 150)
    login_icon.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
    login_icon.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
    login_icon.mouse_filter = Control.MOUSE_FILTER_IGNORE
    add_child(login_icon)

    var login_label := Label.new()
    login_label.text = "Login"
    login_label.position = Vector2(1255, 728)
    login_label.size = Vector2(180, 66)
    login_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
    login_label.vertical_alignment = VERTICAL_ALIGNMENT_TOP
    login_label.add_theme_font_size_override("font_size", 42)
    login_label.add_theme_color_override("font_color", Color.BLACK)
    login_label.mouse_filter = Control.MOUSE_FILTER_IGNORE
    add_child(login_label)

    _status_label = Label.new()
    _status_label.text = "Verificando atualizações..."
    _status_label.position = Vector2(28, 810)
    _status_label.size = Vector2(900, 30)
    _status_label.add_theme_font_size_override("font_size", 17)
    _status_label.add_theme_color_override("font_color", Color("#555555"))
    _status_label.mouse_filter = Control.MOUSE_FILTER_IGNORE
    add_child(_status_label)

func _add_image_button(file_name: String, rect: Rect2, callback: Callable) -> void:
    var button := TextureButton.new()
    var texture: Texture2D = load("res://assets/" + file_name)
    button.texture_normal = texture
    button.texture_hover = texture
    button.texture_pressed = texture
    button.ignore_texture_size = true
    button.stretch_mode = TextureButton.STRETCH_SCALE
    button.position = rect.position
    button.size = rect.size
    button.pressed.connect(callback)
    add_child(button)

func _on_drag_area_input(event: InputEvent) -> void:
    if event is InputEventMouseButton and event.button_index == MOUSE_BUTTON_LEFT and event.pressed:
        DisplayServer.window_start_drag()

func _minimize_window() -> void:
    DisplayServer.window_set_mode(DisplayServer.WINDOW_MODE_MINIMIZED)

func _close_window() -> void:
    get_tree().quit()

func _open_discord() -> void:
    OS.shell_open(DISCORD_URL)

func _check_launcher_updates() -> void:
    _set_status("Verificando atualizações do launcher...")
    var request := HTTPRequest.new()
    request.timeout = 30.0
    request.body_size_limit = 1024 * 1024
    add_child(request)
    request.request_completed.connect(_on_launcher_manifest_received.bind(request), CONNECT_ONE_SHOT)
    var err := request.request(LAUNCHER_MANIFEST_URL + "?nocache=" + str(Time.get_unix_time_from_system()), PackedStringArray(["Cache-Control: no-cache", "Pragma: no-cache"]))
    if err != OK:
        request.queue_free()
        _set_status("Não foi possível consultar o launcher; verificando o jogo...")
        _check_for_updates()

func _on_launcher_manifest_received(result: int, response_code: int, _headers: PackedStringArray, body: PackedByteArray, request: HTTPRequest) -> void:
    request.queue_free()
    if result != HTTPRequest.RESULT_SUCCESS or response_code != 200:
        _set_status("Atualização do launcher indisponível; verificando o jogo...")
        _check_for_updates()
        return
    var parsed = JSON.parse_string(body.get_string_from_utf8())
    if typeof(parsed) != TYPE_DICTIONARY or not parsed.has("files") or typeof(parsed.files) != TYPE_ARRAY:
        _set_status("Manifesto do launcher inválido; verificando o jogo...")
        _check_for_updates()
        return
    var launcher_entry: Dictionary = {}
    for entry in parsed.files:
        if typeof(entry) == TYPE_DICTIONARY and str(entry.get("path", "")) == "MeuJogoLauncher.exe":
            launcher_entry = entry
            break
    if launcher_entry.is_empty():
        _set_status("Manifesto sem executável do launcher; verificando o jogo...")
        _check_for_updates()
        return
    var executable_path := OS.get_executable_path()
    var expected_hash := str(launcher_entry.get("sha256", "")).to_lower()
    if expected_hash.length() != 64:
        _set_status("Hash do launcher inválido; verificando o jogo...")
        _check_for_updates()
        return
    if FileAccess.file_exists(executable_path) and FileAccess.get_sha256(executable_path).to_lower() == expected_hash:
        _check_for_updates()
        return
    _download_launcher_update(launcher_entry)

func _download_launcher_update(entry: Dictionary) -> void:
    _set_status("Baixando atualização do launcher...")
    var request := HTTPRequest.new()
    request.timeout = 180.0
    request.body_size_limit = 0
    add_child(request)
    request.request_completed.connect(_on_launcher_binary_received.bind(request, entry), CONNECT_ONE_SHOT)
    var err := request.request(LAUNCHER_DOWNLOAD_URL + "?sha256=" + str(entry.get("sha256", "")).uri_encode(), PackedStringArray(["Cache-Control: no-cache", "Pragma: no-cache"]))
    if err != OK:
        request.queue_free()
        _set_status("Falha ao iniciar download do launcher; verificando o jogo...")
        _check_for_updates()

func _on_launcher_binary_received(result: int, response_code: int, _headers: PackedStringArray, body: PackedByteArray, request: HTTPRequest, entry: Dictionary) -> void:
    request.queue_free()
    if result != HTTPRequest.RESULT_SUCCESS or response_code != 200 or body.is_empty():
        _set_status("Falha ao baixar launcher; verificando o jogo...")
        _check_for_updates()
        return
    var hashing := HashingContext.new()
    hashing.start(HashingContext.HASH_SHA256)
    hashing.update(body)
    var actual_hash := hashing.finish().hex_encode().to_lower()
    var expected_hash := str(entry.get("sha256", "")).to_lower()
    var expected_size := int(entry.get("size", -1))
    if actual_hash != expected_hash or (expected_size >= 0 and body.size() != expected_size):
        _show_message("Atualização do launcher inválida", "A verificação SHA-256 ou o tamanho do novo launcher não corresponde ao manifesto. A versão atual será mantida.")
        _check_for_updates()
        return
    var launcher_path := OS.get_executable_path()
    var launcher_dir := launcher_path.get_base_dir()
    var staged_path := launcher_dir.path_join(".destiny_bond_launcher_update.exe")
    var staged_file := FileAccess.open(staged_path, FileAccess.WRITE)
    if staged_file == null:
        _show_message("Atualização do launcher", "Não foi possível salvar o novo executável. A versão atual será mantida.")
        _check_for_updates()
        return
    staged_file.store_buffer(body)
    staged_file.close()
    if not _schedule_launcher_replacement(launcher_path, staged_path):
        DirAccess.remove_absolute(staged_path)
        _show_message("Atualização do launcher", "Não foi possível preparar a substituição automática. A versão atual será mantida.")
        _check_for_updates()

func _schedule_launcher_replacement(launcher_path: String, staged_path: String) -> bool:
    var backup_path := launcher_path + ".bak"
    var script_path := launcher_path.get_base_dir().path_join(".destiny_bond_launcher_update.cmd")
    var pid := OS.get_process_id()
    var script := "@echo off\r\nsetlocal\r\n"
    script += "set \"TARGET=" + launcher_path.replace("%", "%%") + "\"\r\n"
    script += "set \"STAGED=" + staged_path.replace("%", "%%") + "\"\r\n"
    script += "set \"BACKUP=" + backup_path.replace("%", "%%") + "\"\r\n"
    script += "set \"PID=" + str(pid) + "\"\r\n"
    script += ":wait_for_launcher\r\n"
    script += "tasklist /FI \"PID eq %PID%\" 2>NUL | find \"%PID%\" >NUL\r\n"
    script += "if not errorlevel 1 (timeout /t 1 /nobreak >NUL & goto wait_for_launcher)\r\n"
    script += "if exist \"%TARGET%\" copy /Y \"%TARGET%\" \"%BACKUP%\" >NUL\r\n"
    script += "set /a RETRIES=0\r\n"
    script += ":copy_new_launcher\r\n"
    script += "copy /Y \"%STAGED%\" \"%TARGET%\" >NUL\r\n"
    script += "if not errorlevel 1 goto launch_new_launcher\r\n"
    script += "set /a RETRIES+=1\r\n"
    script += "if %RETRIES% LSS 10 (timeout /t 1 /nobreak >NUL & goto copy_new_launcher)\r\n"
    script += "if exist \"%BACKUP%\" copy /Y \"%BACKUP%\" \"%TARGET%\" >NUL\r\n"
    script += "start \"\" \"%TARGET%\"\r\n"
    script += "exit /b 1\r\n"
    script += ":launch_new_launcher\r\n"
    script += "start \"\" \"%TARGET%\"\r\n"
    script += "timeout /t 2 /nobreak >NUL\r\n"
    script += "del /Q \"%BACKUP%\" 2>NUL\r\n"
    script += "del /Q \"%STAGED%\" 2>NUL\r\n"
    script += "(goto) 2>NUL & del \"%~f0\"\r\n"
    var file := FileAccess.open(script_path, FileAccess.WRITE)
    if file == null:
        return false
    file.store_string(script)
    file.close()
    var process_id := OS.create_process("cmd.exe", ["/C", script_path])
    if process_id == -1:
        DirAccess.remove_absolute(script_path)
        return false
    _set_status("Launcher atualizado. Reiniciando para concluir...")
    get_tree().quit()
    return true

func _check_for_updates() -> void:
    _updating = true
    _manifest_fallback_attempted = false
    _manifest_primary_network_error = false
    _manifest_primary_error_message = ""
    _set_status("Verificando atualizações...")
    _request_manifest(MANIFEST_URL, false)

func _request_manifest(url: String, is_fallback: bool) -> void:
    var request := HTTPRequest.new()
    request.timeout = 30.0
    request.body_size_limit = 0
    add_child(request)
    request.request_completed.connect(_on_manifest_received.bind(request, is_fallback), CONNECT_ONE_SHOT)
    var headers := PackedStringArray([
        "Accept: application/vnd.github+json",
        "User-Agent: DestinyBondLauncher"
    ])
    var request_error := request.request(url, headers)
    if request_error != OK:
        request.queue_free()
        _handle_manifest_attempt_failure("não foi possível iniciar a consulta (" + str(request_error) + ")", is_fallback, true)

func _on_manifest_received(result: int, response_code: int, _headers: PackedStringArray, body: PackedByteArray, request: HTTPRequest, is_fallback: bool) -> void:
    request.queue_free()
    if result != HTTPRequest.RESULT_SUCCESS:
        _handle_manifest_attempt_failure("falha de conexão (" + str(result) + ")", is_fallback, true)
        return
    if response_code != 200:
        _handle_manifest_attempt_failure("GitHub respondeu com HTTP " + str(response_code), is_fallback, false)
        return

    var parsed := _decode_manifest_response(body, is_fallback)
    if parsed.is_empty():
        _handle_manifest_attempt_failure("o GitHub retornou um manifesto inválido", is_fallback, false)
        return

    _process_manifest(parsed)

func _decode_manifest_response(body: PackedByteArray, is_fallback: bool) -> Dictionary:
    var response = JSON.parse_string(body.get_string_from_utf8())
    if typeof(response) != TYPE_DICTIONARY:
        return {}

    if not is_fallback:
        if response.has("version") and response.has("files"):
            return response
        return {}

    # Algumas camadas/proxies entregam diretamente o JSON do manifesto;
    # a API Contents oficial normalmente o envolve em content Base64.
    if response.has("version") and response.has("files"):
        return response

    if not response.has("content") or str(response.get("encoding", "")) != "base64":
        return {}
    var encoded := str(response.get("content", "")).replace("\n", "").replace("\r", "")
    var decoded := Marshalls.base64_to_raw(encoded)
    var manifest = JSON.parse_string(decoded.get_string_from_utf8())
    if typeof(manifest) != TYPE_DICTIONARY:
        return {}
    if not manifest.has("version") or not manifest.has("files"):
        return {}
    return manifest

func _handle_manifest_attempt_failure(details: String, is_fallback: bool, is_network_error: bool) -> void:
    if not is_fallback:
        _manifest_primary_network_error = is_network_error
        _manifest_primary_error_message = details
        _manifest_fallback_attempted = true
        _set_status("Primeira consulta indisponível. Tentando outra rota do GitHub...")
        _request_manifest(MANIFEST_FALLBACK_URL, true)
        return

    if is_network_error and _manifest_primary_network_error:
        _finish_with_connection_error("Não foi possível conectar ao GitHub. Verifique sua internet ou tente novamente mais tarde. (" + _manifest_primary_error_message + "; rota alternativa: " + details + ")")
    else:
        _finish_with_connection_error("O GitHub foi alcançado, mas não foi possível obter um manifesto válido. Tente novamente mais tarde. (" + _manifest_primary_error_message + "; rota alternativa: " + details + ")")

func _process_manifest(parsed: Dictionary) -> void:
    _manifest = parsed
    var launcher_dir := OS.get_executable_path().get_base_dir()
    var local_version_path := launcher_dir.path_join(GAME_VERSION_RELATIVE_PATH)
    var local_version := ""
    if FileAccess.file_exists(local_version_path):
        var version_file := FileAccess.open(local_version_path, FileAccess.READ)
        if version_file:
            local_version = version_file.get_as_text().strip_edges()

    var remote_version := str(_manifest.get("version", "")).strip_edges()
    if remote_version.is_empty():
        _finish_with_connection_error("A versão publicada está inválida.")
        return

    if local_version == remote_version and _all_local_files_match(launcher_dir):
        _updating = false
        _start_button.disabled = false
        _set_status("Destiny Bond " + remote_version + " — atualizado.")
        return

    var update_files: Array = _manifest.get("files", [])
    update_files.sort_custom(func(a, b): return str(a.get("path", "")) != "versao.txt" and str(b.get("path", "")) == "versao.txt")
    _pending_downloads.clear()
    for entry in update_files:
        if typeof(entry) != TYPE_DICTIONARY:
            continue
        var relative_path := str(entry.get("path", ""))
        var expected_hash := str(entry.get("sha256", ""))
        if not _is_safe_relative_path(relative_path) or expected_hash.is_empty():
            continue
        var destination := launcher_dir.path_join("Jogo").path_join(relative_path)
        var local_hash := ""
        if FileAccess.file_exists(destination):
            local_hash = FileAccess.get_sha256(destination)
        if local_hash != expected_hash:
            _pending_downloads.append(entry)

    if _pending_downloads.is_empty():
        _updating = false
        _start_button.disabled = false
        _set_status("Destiny Bond " + remote_version + " — atualizado.")
        return

    _download_index = 0
    _set_status("Baixando atualização " + remote_version + "...")
    _download_next_file()

func _all_local_files_match(launcher_dir: String) -> bool:
    for entry in _manifest.get("files", []):
        if typeof(entry) != TYPE_DICTIONARY:
            return false
        var relative_path := str(entry.get("path", ""))
        if not _is_safe_relative_path(relative_path):
            return false
        var destination := launcher_dir.path_join("Jogo").path_join(relative_path)
        if not FileAccess.file_exists(destination):
            return false
        if FileAccess.get_sha256(destination) != str(entry.get("sha256", "")):
            return false
    return true

func _download_next_file() -> void:
    if _download_index >= _pending_downloads.size():
        _apply_staged_files()
        return

    var entry: Dictionary = _pending_downloads[_download_index]
    var relative_path := str(entry.get("path", ""))
    var url := UPDATE_BASE_URL + relative_path.uri_encode()
    _set_status("Atualizando arquivo " + str(_download_index + 1) + "/" + str(_pending_downloads.size()) + "...")

    var request := HTTPRequest.new()
    request.timeout = 90.0
    request.body_size_limit = 0
    add_child(request)
    request.request_completed.connect(_on_update_file_received.bind(request, entry), CONNECT_ONE_SHOT)
    var request_error := request.request(url)
    if request_error != OK:
        request.queue_free()
        _update_failed("Não foi possível iniciar o download de " + relative_path + ".")

func _on_update_file_received(result: int, response_code: int, _headers: PackedStringArray, body: PackedByteArray, request: HTTPRequest, entry: Dictionary) -> void:
    request.queue_free()
    var relative_path := str(entry.get("path", ""))
    if result != HTTPRequest.RESULT_SUCCESS or response_code != 200:
        _update_failed("Falha ao baixar " + relative_path + ".")
        return

    var expected_hash := str(entry.get("sha256", ""))
    var hashing := HashingContext.new()
    hashing.start(HashingContext.HASH_SHA256)
    hashing.update(body)
    var actual_hash := hashing.finish().hex_encode()
    if actual_hash.to_lower() != expected_hash.to_lower():
        _update_failed("A verificação de segurança falhou para " + relative_path + ".")
        return

    var launcher_dir := OS.get_executable_path().get_base_dir()
    var staged_path := launcher_dir.path_join(STAGING_DIR_NAME).path_join(relative_path)
    var make_dir_error := DirAccess.make_dir_recursive_absolute(staged_path.get_base_dir())
    if make_dir_error != OK and make_dir_error != ERR_ALREADY_EXISTS:
        _update_failed("Não foi possível preparar os arquivos da atualização.")
        return

    var file := FileAccess.open(staged_path, FileAccess.WRITE)
    if file == null:
        _update_failed("Não foi possível salvar o arquivo temporário " + relative_path + ".")
        return
    file.store_buffer(body)
    file.close()

    _download_index += 1
    _download_next_file()

func _apply_staged_files() -> void:
    var launcher_dir := OS.get_executable_path().get_base_dir()
    for entry in _pending_downloads:
        var relative_path := str(entry.get("path", ""))
        var staged_path := launcher_dir.path_join(STAGING_DIR_NAME).path_join(relative_path)
        var destination := launcher_dir.path_join("Jogo").path_join(relative_path)
        var make_dir_error := DirAccess.make_dir_recursive_absolute(destination.get_base_dir())
        if make_dir_error != OK and make_dir_error != ERR_ALREADY_EXISTS:
            _update_failed("Não foi possível criar a pasta de destino.")
            return

        if FileAccess.file_exists(destination):
            var remove_error := DirAccess.remove_absolute(destination)
            if remove_error != OK:
                _update_failed("Não foi possível substituir " + relative_path + ". Feche o jogo e tente novamente.")
                return

        var rename_error := DirAccess.rename_absolute(staged_path, destination)
        if rename_error != OK:
            _update_failed("Não foi possível instalar " + relative_path + ".")
            return

    var stage_root := launcher_dir.path_join(STAGING_DIR_NAME)
    if DirAccess.dir_exists_absolute(stage_root):
        _remove_directory_contents(stage_root)
        DirAccess.remove_absolute(stage_root)
    _updating = false
    _start_button.disabled = false
    _set_status("Destiny Bond " + str(_manifest.get("version", "")) + " — atualização concluída.")

func _is_safe_relative_path(path: String) -> bool:
    if path.is_empty() or path.begins_with("/") or path.contains("\\"):
        return false
    for part in path.split("/"):
        if part == ".." or part == "." or part.is_empty():
            return false
    return true

func _update_failed(message: String) -> void:
    var launcher_dir := OS.get_executable_path().get_base_dir()
    var stage_root := launcher_dir.path_join(STAGING_DIR_NAME)
    if DirAccess.dir_exists_absolute(stage_root):
        _remove_directory_contents(stage_root)
        DirAccess.remove_absolute(stage_root)
    _updating = false
    _set_status(message)
    var game_path := launcher_dir.path_join(GAME_EXE_RELATIVE_PATH)
    _start_button.disabled = not FileAccess.file_exists(game_path)
    if _start_button.disabled:
        _show_message("Atualização necessária", message + "\nO jogo ainda não está instalado. Conecte-se à internet para baixar os arquivos.")

func _remove_directory_contents(path: String) -> void:
    var directory := DirAccess.open(path)
    if directory == null:
        return
    directory.list_dir_begin()
    var item := directory.get_next()
    while not item.is_empty():
        if item != "." and item != "..":
            var full_path := path.path_join(item)
            if directory.current_is_dir():
                _remove_directory_contents(full_path)
                DirAccess.remove_absolute(full_path)
            else:
                DirAccess.remove_absolute(full_path)
        item = directory.get_next()
    directory.list_dir_end()

func _finish_with_connection_error(message: String) -> void:
    _updating = false
    _set_status(message)
    var launcher_dir := OS.get_executable_path().get_base_dir()
    var game_path := launcher_dir.path_join(GAME_EXE_RELATIVE_PATH)
    _start_button.disabled = not FileAccess.file_exists(game_path)
    if _start_button.disabled:
        _show_message("Não foi possível iniciar", message + "\nO jogo não está instalado neste computador.")

func _start_game() -> void:
    if _updating:
        return
    var launcher_dir := OS.get_executable_path().get_base_dir()
    var game_path := launcher_dir.path_join(GAME_EXE_RELATIVE_PATH)
    if not FileAccess.file_exists(game_path):
        _show_message("Jogo não encontrado", "O arquivo Jogo/MeuJogo.exe não foi encontrado. Verifique a conexão para instalar o jogo.")
        return
    var process_id := OS.create_process(game_path, [])
    if process_id == -1:
        _show_message("Erro ao iniciar", "Não foi possível iniciar o executável do jogo.")

func _set_status(message: String) -> void:
    if _status_label:
        _status_label.text = message

func _show_message(title_text: String, message: String) -> void:
    var dialog := AcceptDialog.new()
    dialog.title = title_text
    dialog.dialog_text = message
    add_child(dialog)
    dialog.popup_centered()
