extends Node3D

const PlayerController = preload("res://scripts/player/player_controller.gd")
const WorldBuilder = preload("res://scripts/world/world_builder.gd")
const HUD = preload("res://scripts/ui/hud.gd")

var player: CharacterBody3D
var hud: CanvasLayer
var day_time := 0.28
var autosave_elapsed := 0.0

func _ready() -> void:
    _create_environment()
    var world := WorldBuilder.new()
    world.name = "World"
    add_child(world)
    world.build()
    player = PlayerController.new()
    player.name = "Player"
    add_child(player)
    player.global_position = Vector3(0, 2.5, 0)
    hud = HUD.new()
    add_child(hud)
    hud.bind_player(player)
    _load_game()

func _process(delta: float) -> void:
    day_time = fposmod(day_time + delta / 900.0, 1.0)
    var sun := get_node_or_null("Sun") as DirectionalLight3D
    if sun:
        var daylight := maxf(0.0, sin(day_time * TAU))
        sun.rotation_degrees.x = lerpf(-12.0, 195.0, day_time)
        sun.light_energy = lerpf(0.08, 1.15, daylight)
    autosave_elapsed += delta
    if autosave_elapsed >= 60.0:
        autosave_elapsed = 0.0
        save_game()

func _notification(what: int) -> void:
    if what == NOTIFICATION_WM_CLOSE_REQUEST:
        save_game()

func _create_environment() -> void:
    var world_environment := WorldEnvironment.new()
    var environment := Environment.new()
    environment.background_mode = Environment.BG_SKY
    var sky := Sky.new()
    var sky_material := ProceduralSkyMaterial.new()
    sky_material.sky_top_color = Color(0.12, 0.25, 0.43)
    sky_material.sky_horizon_color = Color(0.62, 0.72, 0.78)
    sky_material.ground_bottom_color = Color(0.12, 0.16, 0.13)
    sky_material.ground_horizon_color = Color(0.42, 0.48, 0.43)
    sky.sky_material = sky_material
    environment.sky = sky
    environment.tonemap_mode = Environment.TONE_MAPPER_FILMIC
    environment.ambient_light_source = Environment.AMBIENT_SOURCE_COLOR
    environment.ambient_light_color = Color(0.62, 0.68, 0.76)
    environment.ambient_light_energy = 0.7
    world_environment.environment = environment
    add_child(world_environment)

    var sun := DirectionalLight3D.new()
    sun.name = "Sun"
    sun.rotation_degrees = Vector3(-35, -25, 0)
    sun.light_energy = 1.1
    sun.shadow_enabled = true
    sun.directional_shadow_max_distance = 90.0
    add_child(sun)

func save_game() -> void:
    if player == null:
        return
    var data := {
        "version": 1,
        "position": [player.global_position.x, player.global_position.y, player.global_position.z],
        "health": player.health,
        "hunger": player.hunger,
        "thirst": player.thirst,
        "stamina": player.stamina,
        "inventory": player.inventory
    }
    var file := FileAccess.open("user://survival_save.json", FileAccess.WRITE)
    if file:
        file.store_string(JSON.stringify(data))

func _load_game() -> void:
    if not FileAccess.file_exists("user://survival_save.json"):
        return
    var file := FileAccess.open("user://survival_save.json", FileAccess.READ)
    if file == null:
        return
    var data: Variant = JSON.parse_string(file.get_as_text())
    if not data is Dictionary:
        return
    var position_data: Array = data.get("position", [0.0, 2.5, 0.0])
    if position_data.size() == 3:
        player.global_position = Vector3(float(position_data[0]), float(position_data[1]), float(position_data[2]))
    player.health = clampf(float(data.get("health", 100.0)), 0.0, 100.0)
    player.hunger = clampf(float(data.get("hunger", 100.0)), 0.0, 100.0)
    player.thirst = clampf(float(data.get("thirst", 100.0)), 0.0, 100.0)
    player.stamina = clampf(float(data.get("stamina", 100.0)), 0.0, 100.0)
    var saved_inventory: Variant = data.get("inventory", {})
    if saved_inventory is Dictionary:
        for key in saved_inventory:
            player.inventory[key] = int(saved_inventory[key])
