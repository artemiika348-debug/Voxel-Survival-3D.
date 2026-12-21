extends CanvasLayer

var player: Node
var stats: Label
var inventory_label: Label
var message: Label
var move_origin := Vector2.ZERO
var look_last := Vector2.ZERO
var move_touch := -1
var move_anchor := Vector2.ZERO
var moving := false

func _ready() -> void:
    var root := Control.new(); root.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT); add_child(root)
    stats = Label.new(); stats.position=Vector2(24,20); stats.add_theme_font_size_override("font_size",20); root.add_child(stats)
    inventory_label = Label.new(); inventory_label.position=Vector2(24,92); inventory_label.add_theme_font_size_override("font_size",16); root.add_child(inventory_label)
    message = Label.new(); message.position=Vector2(24,150); message.add_theme_color_override("font_color",Color(1,0.85,0.45)); root.add_child(message)
    _button(root,"USE",Vector2(-150,-150),Vector2(110,60),_interact)
    _button(root,"JUMP",Vector2(-150,-75),Vector2(110,60),_jump)
    _button(root,"CROUCH",Vector2(-280,-75),Vector2(110,60),_crouch)
    _button(root,"CAMPFIRE",Vector2(-150,-225),Vector2(110,60),_craft)
    _button(root,"WALL",Vector2(-280,-225),Vector2(110,60),_craft_wall)
    _button(root,"AXE",Vector2(-410,-225),Vector2(110,60),_craft_axe)
    _button(root,"BUILD",Vector2(-410,-150),Vector2(110,60),_build)
    _button(root,"SAVE",Vector2(24,-80),Vector2(100,50),_save)
    _button(root,"BAG",Vector2(24,-140),Vector2(100,50),_inventory)

func bind_player(p: Node) -> void: player = p

func _process(_delta: float) -> void:
    if not player: return
    stats.text = "HP %d   FOOD %d   WATER %d   STAMINA %d" % [player.health,player.hunger,player.thirst,player.stamina]
    inventory_label.text = "WOOD %d   STONE %d   METAL %d   BERRIES %d" % [player.inventory.wood,player.inventory.stone,player.inventory.metal,player.inventory.berries]

func _button(parent: Control, title: String, offset: Vector2, size: Vector2, action: Callable) -> void:
    var b := Button.new(); b.text=title; b.size=size; b.anchor_left=1; b.anchor_top=1; b.anchor_right=1; b.anchor_bottom=1; b.position=offset; b.add_theme_font_size_override("font_size",17); b.pressed.connect(action); parent.add_child(b)

func _interact() -> void: player.interact()
func _jump() -> void: Input.action_press("jump"); await get_tree().create_timer(0.12).timeout; Input.action_release("jump")
func _crouch() -> void: player.is_crouching = not player.is_crouching
func _craft() -> void:
    var ok: bool = player.craft("campfire")
    message.text = "Campfire crafted" if ok else "Need 8 wood + 4 stone"
func _craft_wall() -> void:
    var ok: bool = player.craft("wall")
    message.text = "Wall crafted" if ok else "Need 10 wood"
func _craft_axe() -> void:
    var ok: bool = player.craft("stone_axe")
    message.text = "Stone axe crafted" if ok else "Need 5 wood + 8 stone"
func _build() -> void:
    player.place_building("wall")
    message.text = "Wall placed" if player.inventory.wall < 1 else "Need crafted wall (10 wood)"
func _save() -> void:
    get_tree().current_scene.save_game(); message.text="Progress saved"
func _inventory() -> void: message.text = str(player.inventory)

func _input(event: InputEvent) -> void:
    if not player: return
    if event is InputEventScreenTouch:
        if event.pressed:
            if event.position.x < get_viewport().size.x * 0.42 and move_touch == -1:
                move_touch = event.index
                move_anchor = event.position
                player.joystick = Vector2.ZERO
            else:
                look_last = event.position
        elif event.index == move_touch:
            move_touch = -1
            player.joystick = Vector2.ZERO
    elif event is InputEventScreenDrag:
        if event.index == move_touch:
            var drag_delta: Vector2 = (event.position - move_anchor) / 75.0
            player.joystick = Vector2(clampf(drag_delta.x,-1,1), clampf(drag_delta.y,-1,1))
        elif event.position.x > get_viewport().size.x * 0.42:
            player.touch_look += event.relative
