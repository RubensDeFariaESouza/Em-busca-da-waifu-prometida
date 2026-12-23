extends CharacterBody2D

@export var speed: float = 240.0

func _ready() -> void:
    var character_sprite := Sprite2D.new()
    var image_path := OS.get_executable_path().get_base_dir().path_join("modules/assets/personagem.png")
    var character_image := Image.new()
    var image_error := character_image.load(image_path)
    if image_error == OK:
        character_sprite.texture = ImageTexture.create_from_image(character_image)
    else:
        push_error("Destiny Bond: não foi possível carregar a imagem externa do personagem: " + image_path)
    character_sprite.scale = Vector2(0.14, 0.14)
    character_sprite.position = Vector2(0, -58)
    character_sprite.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
    character_sprite.z_index = 5
    add_child(character_sprite)

    var body_shape := CollisionShape2D.new()
    var capsule := CapsuleShape2D.new()
    capsule.radius = 13.0
    capsule.height = 34.0
    body_shape.shape = capsule
    body_shape.position = Vector2(0, -2)
    add_child(body_shape)

    var camera := Camera2D.new()
    camera.position_smoothing_enabled = false
    camera.limit_left = 0
    camera.limit_top = 0
    camera.limit_right = 1536
    camera.limit_bottom = 1536
    camera.limit_smoothed = false
    add_child(camera)
    camera.make_current()

func _physics_process(_delta: float) -> void:
    var direction := Vector2.ZERO

    if Input.is_key_pressed(KEY_A) or Input.is_key_pressed(KEY_LEFT):
        direction.x -= 1.0
    if Input.is_key_pressed(KEY_D) or Input.is_key_pressed(KEY_RIGHT):
        direction.x += 1.0
    if Input.is_key_pressed(KEY_W) or Input.is_key_pressed(KEY_UP):
        direction.y -= 1.0
    if Input.is_key_pressed(KEY_S) or Input.is_key_pressed(KEY_DOWN):
        direction.y += 1.0

    velocity = direction.normalized() * speed
    move_and_slide()
