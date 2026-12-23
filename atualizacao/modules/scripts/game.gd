extends Node2D

const MAP_SIZE := Vector2(1536, 1536)
const MAP_COLOR := Color(110.0 / 255.0, 184.0 / 255.0, 93.0 / 255.0)
const BLOCK_COLOR := Color(186.0 / 255.0, 73.0 / 255.0, 86.0 / 255.0)

func _ready() -> void:
    # Desenha o mapa como um retângulo sólido. A imagem enviada para o
    # mapa é inteiramente verde, então isto reproduz exatamente sua cor
    # sem depender da importação/renderização da textura.
    var ground := Polygon2D.new()
    ground.name = "MapaVerde"
    ground.polygon = PackedVector2Array([
        Vector2.ZERO,
        Vector2(MAP_SIZE.x, 0),
        MAP_SIZE,
        Vector2(0, MAP_SIZE.y)
    ])
    ground.color = MAP_COLOR
    ground.z_index = -20
    add_child(ground)

    # O bloco fica visível como um quadrado vermelho e tem colisão real.
    var obstacle := StaticBody2D.new()
    obstacle.name = "BlocoDeColisao"
    obstacle.position = Vector2(1050, 768)
    add_child(obstacle)

    var block_visual := Polygon2D.new()
    block_visual.polygon = PackedVector2Array([
        Vector2(-92, -92), Vector2(92, -92),
        Vector2(92, 92), Vector2(-92, 92)
    ])
    block_visual.color = BLOCK_COLOR
    block_visual.z_index = 2
    obstacle.add_child(block_visual)

    var obstacle_shape := CollisionShape2D.new()
    var rectangle := RectangleShape2D.new()
    rectangle.size = Vector2(184, 184)
    obstacle_shape.shape = rectangle
    obstacle.add_child(obstacle_shape)

    # Limites físicos nas quatro bordas do mapa, para não sair do cenário.
    _add_wall(Vector2(MAP_SIZE.x / 2.0, -24), Vector2(MAP_SIZE.x, 48))
    _add_wall(Vector2(MAP_SIZE.x / 2.0, MAP_SIZE.y + 24), Vector2(MAP_SIZE.x, 48))
    _add_wall(Vector2(-24, MAP_SIZE.y / 2.0), Vector2(48, MAP_SIZE.y))
    _add_wall(Vector2(MAP_SIZE.x + 24, MAP_SIZE.y / 2.0), Vector2(48, MAP_SIZE.y))

    # O personagem começa no centro do mapa, longe do bloco.
    var player := CharacterBody2D.new()
    player.name = "Jogador"
    var player_script := _load_external_script("scripts/player.gd")
    if player_script == null:
        push_error("Destiny Bond: não foi possível carregar modules/scripts/player.gd")
        var error_label := Label.new()
        error_label.text = "Falha ao carregar o módulo do personagem.\nConfira Jogo/modules/scripts/player.gd."
        error_label.position = Vector2(24, 24)
        error_label.add_theme_color_override("font_color", Color.WHITE)
        error_label.add_theme_color_override("font_shadow_color", Color.BLACK)
        error_label.add_theme_constant_override("shadow_offset_x", 2)
        error_label.add_theme_constant_override("shadow_offset_y", 2)
        add_child(error_label)
        return
    player.set_script(player_script)
    player.position = Vector2(768, 768)
    add_child(player)

func _add_wall(wall_position: Vector2, wall_size: Vector2) -> void:
    var wall := StaticBody2D.new()
    wall.position = wall_position
    add_child(wall)

    var shape_node := CollisionShape2D.new()
    var shape := RectangleShape2D.new()
    shape.size = wall_size
    shape_node.shape = shape
    wall.add_child(shape_node)

func _load_external_script(relative_path: String) -> GDScript:
    var path := OS.get_executable_path().get_base_dir().path_join("modules").path_join(relative_path)
    if not FileAccess.file_exists(path):
        return null
    var external_script := GDScript.new()
    external_script.source_code = FileAccess.get_file_as_string(path)
    if external_script.reload() != OK:
        return null
    return external_script
