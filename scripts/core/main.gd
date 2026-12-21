extends Node3D

const PlayerController = preload("res://scripts/player/player_controller.gd")
const WorldBuilder = preload("res://scripts/world/world_builder.gd")
const HUD = preload("res://scripts/ui/hud.gd")

var player: CharacterBody3D
var world: Node3D
var hud: CanvasLayer
var day_clock := 0.28

func _ready() -> void:
    _setup_environment()
    world = WorldBuilder.new()
    add_child(world)
    world.build(self)
    player = PlayerController.new()
    player.name = "Player"
    add_child(player)
    player.global_position = Vector3(0, 3, 0)
    hud = HUD.new()
    add_child(hud)
    hud.bind_player(player)
    _load_game()

func _process(delta: float) -> void:
    day_clock = fposmod(day_clock + delta / 900.0, 1.0)
    var sun := get_node_or_null("Sun") as DirectionalLight3D
    if sun:
        sun.rotation.x = lerp(-1.2, 1.2, day_clock)
        sun.light_energy = 0.18 + 1.2 * maxf(0.0, sin(day_clock * PI))

func _setup_environment() -> void:
    var env := WorldEnvironment.new()
    var resource := Environment.new()
    resource.background_mode = Environment.BG_SKY
    var sky := Sky.new()
    sky.sky_material = ProceduralSkyMaterial.new()
    resource.sky = sky
    resource.tonemap_mode = Environment.TONE_MAPPER_FILMIC
    resource.ambient_light_source = Environment.AMBIENT_SOURCE_COLOR
    resource.ambient_light_color = Color(0.55, 0.62, 0.72)
    resource.ambient_light_energy = 0.65
    resource.ssao_enabled = true
    resource.glow_enabled = true
    env.environment = resource
    add_child(env)
    var sun := DirectionalLight3D.new()
    sun.name = "Sun"
    sun.rotation_degrees = Vector3(-35, -25, 0)
    sun.shadow_enabled = true
    add_child(sun)

func save_game() -> void:
    var data := {"position": [player.global_position.x, player.global_position.y, player.global_position.z], "health": player.health, "hunger": player.hunger, "thirst": player.thirst, "inventory": player.inventory}
    var f := FileAccess.open("user://survival_save.json", FileAccess.WRITE)
    if f: f.store_string(JSON.stringify(data))

func _load_game() -> void:
    if not FileAccess.file_exists("user://survival_save.json"): return
    var f := FileAccess.open("user://survival_save.json", FileAccess.READ)
    var parsed = JSON.parse_string(f.get_as_text()) if f else null
    if parsed is Dictionary:
        var pos: Array = parsed.get("position", [0,3,0])
        player.global_position = Vector3(pos[0], pos[1], pos[2])
        player.health = float(parsed.get("health", 100))
        player.hunger = float(parsed.get("hunger", 100))
        player.thirst = float(parsed.get("thirst", 100))
        player.inventory = parsed.get("inventory", {"wood":0,"stone":0,"metal":0})
