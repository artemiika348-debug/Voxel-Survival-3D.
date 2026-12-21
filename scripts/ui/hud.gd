extends CanvasLayer

var player: Node
var stats_label: Label
var inventory_label: Label
var message_label: Label
var move_touch_index := -1
var move_anchor := Vector2.ZERO
var look_touch_index := -1
var last_look_position := Vector2.ZERO

func _ready() -> void:
    var root := Control.new()
    root.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
    root.mouse_filter = Control.MOUSE_FILTER_PASS
    add_child(root)

    stats_label = _label(root, Vector2(22, 18), 19)
    inventory_label = _label(root, Vector2(22, 52), 15)
    message_label = _label(root, Vector2(22, 82), 16)
    message_label.add_theme_color_override("font_color", Color(1.0, 0.82, 0.42))

    _make_button(root, "USE", Vector2(-122, -142), Vector2(104, 54), _interact)
    _make_button(root, "JUMP", Vector2(-122, -82), Vector2(104, 54), _jump)
    _make_button(root, "RUN", Vector2(-238, -82), Vector2(104, 54), _toggle_run)
    _make_button(root, "CROUCH", Vector2(-238, -142), Vector2(104, 54), _toggle_crouch)
    _make_button(root, "FIRE", Vector2(-122, -202), Vector2(104, 54), _craft_fire)
    _make_button(root, "WALL", Vector2(-238, -202), Vector2(104, 54), _craft_wall)
    _make_button(root, "BUILD", Vector2(-354, -142), Vector2(104, 54), _build_wall)
    _make_button(root, "EAT", Vector2(-354, -202), Vector2(104, 54), _eat)
    _make_button(root, "SAVE", Vector2(18, -70), Vector2(92, 44), _save)

func bind_player(value: Node) -> void:
    player = value

func _process(_delta: float) -> void:
    if player == null:
        return
    stats_label.text = "HP %d   FOOD %d   WATER %d   STAMINA %d" % [
        roundi(player.health), roundi(player.hunger), roundi(player.thirst), roundi(player.stamina)
    ]
    inventory_label.text = "WOOD %d   STONE %d   METAL %d   BERRIES %d" % [
        player.inventory.wood, player.inventory.stone, player.inventory.metal, player.inventory.berries
    ]

func _label(parent: Control, position_2d: Vector2, font_size: int) -> Label:
    var label := Label.new()
    label.position = position_2d
    label.add_theme_font_size_override("font_size", font_size)
    label.add_theme_color_override("font_shadow_color", Color(0, 0, 0, 0.9))
    label.add_theme_constant_override("shadow_offset_x", 2)
    label.add_theme_constant_override("shadow_offset_y", 2)
    parent.add_child(label)
    return label

func _make_button(parent: Control, caption: String, offset: Vector2, button_size: Vector2, action: Callable) -> void:
    var button := Button.new()
    button.text = caption
    button.size = button_size
    button.anchor_left = 1.0
    button.anchor_top = 1.0
    button.anchor_right = 1.0
    button.anchor_bottom = 1.0
    button.position = offset
    button.add_theme_font_size_override("font_size", 15)
    button.modulate = Color(0.9, 0.95, 0.92, 0.92)
    button.pressed.connect(action)
    parent.add_child(button)

func _input(event: InputEvent) -> void:
    if player == null:
        return
    var viewport_size := get_viewport().get_visible_rect().size
    if event is InputEventScreenTouch:
        if event.pressed:
            if event.position.x < viewport_size.x * 0.43 and move_touch_index == -1:
                move_touch_index = event.index
                move_anchor = event.position
                player.joystick = Vector2.ZERO
            elif event.position.x > viewport_size.x * 0.43:
                look_touch_index = event.index
                last_look_position = event.position
        else:
            if event.index == move_touch_index:
                move_touch_index = -1
                player.joystick = Vector2.ZERO
            if event.index == look_touch_index:
                look_touch_index = -1
    elif event is InputEventScreenDrag:
        if event.index == move_touch_index:
            var offset := (event.position - move_anchor) / 72.0
            player.joystick = Vector2(clampf(offset.x, -1.0, 1.0), clampf(offset.y, -1.0, 1.0))
        elif event.index == look_touch_index:
            player.look_delta += event.relative
            last_look_position = event.position

func _interact() -> void:
    message_label.text = player.interact()

func _jump() -> void:
    Input.action_press("jump")
    await get_tree().create_timer(0.12).timeout
    Input.action_release("jump")

func _toggle_run() -> void:
    player.running = not player.running
    message_label.text = "Run on" if player.running else "Run off"

func _toggle_crouch() -> void:
    player.crouching = not player.crouching
    message_label.text = "Crouching" if player.crouching else "Standing"

func _craft_fire() -> void:
    message_label.text = "Campfire crafted" if player.craft("campfire") else "Need 8 wood + 4 stone"

func _craft_wall() -> void:
    message_label.text = "Wall crafted" if player.craft("wall") else "Need 10 wood"

func _build_wall() -> void:
    message_label.text = "Wall placed" if player.place_building("wall") else "Craft a wall first"

func _eat() -> void:
    message_label.text = "You ate berries" if player.eat_berries() else "No berries"

func _save() -> void:
    get_tree().current_scene.save_game()
    message_label.text = "Game saved"
