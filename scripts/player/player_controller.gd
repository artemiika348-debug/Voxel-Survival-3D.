extends CharacterBody3D

const SPEED := 6.0
const JUMP_VELOCITY := 5.2
var health := 100.0
var hunger := 100.0
var thirst := 100.0
var stamina := 100.0
var inventory := {"wood": 0, "stone": 0, "metal": 0, "berries": 0, "campfire": 0, "wall": 0}
var yaw := 0.0
var pitch := -0.15
var joystick := Vector2.ZERO
var touch_look := Vector2.ZERO
var is_crouching := false
var camera: Camera3D
var interactables: Array[Node3D] = []
var attack_cooldown := 0.0

func _ready() -> void:
    _make_body()
    camera = Camera3D.new()
    camera.position = Vector3(0, 1.55, 0)
    camera.rotation.x = pitch
    add_child(camera)
    camera.current = true
    var col := CollisionShape3D.new()
    var capsule := CapsuleShape3D.new()
    capsule.radius = 0.38
    capsule.height = 1.8
    col.shape = capsule
    col.position.y = 0.9
    add_child(col)

func _make_body() -> void:
    var mesh := MeshInstance3D.new()
    var capsule := CapsuleMesh.new()
    capsule.radius = 0.36
    capsule.height = 1.7
    mesh.mesh = capsule
    mesh.position.y = 0.85
    var mat := StandardMaterial3D.new()
    mat.albedo_color = Color(0.22, 0.31, 0.27)
    mat.roughness = 0.82
    mesh.material_override = mat
    add_child(mesh)

func _physics_process(delta: float) -> void:
    if not is_on_floor(): velocity.y -= 9.8 * delta
    var input := joystick
    if input.length() < 0.05:
        input = Input.get_vector("move_left", "move_right", "move_forward", "move_back")
    yaw -= touch_look.x * 0.003
    pitch = clampf(pitch - touch_look.y * 0.003, -1.25, 1.15)
    touch_look = Vector2.ZERO
    rotation.y = yaw
    camera.rotation.x = pitch
    var dir := (transform.basis * Vector3(input.x, 0, input.y)).normalized()
    var speed := SPEED * (0.55 if is_crouching else 1.0)
    if dir:
        velocity.x = dir.x * speed
        velocity.z = dir.z * speed
    else:
        velocity.x = move_toward(velocity.x, 0, speed)
        velocity.z = move_toward(velocity.z, 0, speed)
    if Input.is_action_just_pressed("jump") and is_on_floor(): velocity.y = JUMP_VELOCITY
    move_and_slide()
    hunger = maxf(0, hunger - delta * 0.16)
    thirst = maxf(0, thirst - delta * 0.24)
    if hunger <= 0 or thirst <= 0: health = maxf(0, health - delta * 1.8)
    attack_cooldown = maxf(0, attack_cooldown - delta)

func add_resource(kind: String, amount: int) -> void:
    inventory[kind] = int(inventory.get(kind, 0)) + amount

func interact() -> void:
    var from := camera.global_position
    var query := PhysicsRayQueryParameters3D.create(from, from + -camera.global_transform.basis.z * 4.0)
    query.collide_with_areas = true
    var hit := get_world_3d().direct_space_state.intersect_ray(query)
    if hit and hit.collider.has_method("harvest"):
        hit.collider.harvest(self)

func craft(item: String) -> bool:
    match item:
        "campfire":
            if int(inventory.wood) >= 8 and int(inventory.stone) >= 4:
                inventory.wood -= 8; inventory.stone -= 4; inventory.campfire += 1; return true
        "wall":
            if int(inventory.wood) >= 10:
                inventory.wood -= 10; inventory.wall += 1; return true
        "stone_axe":
            if int(inventory.wood) >= 5 and int(inventory.stone) >= 8:
                inventory.wood -= 5; inventory.stone -= 8; inventory["stone_axe"] = int(inventory.get("stone_axe", 0)) + 1; return true
    return false

func place_building(kind: String) -> void:
    if kind == "wall" and int(inventory.get("wall", 0)) > 0:
        inventory.wall -= 1
        var wall := StaticBody3D.new()
        var mesh := MeshInstance3D.new()
        var box := BoxMesh.new(); box.size = Vector3(3, 2.4, 0.25)
        mesh.mesh = box
        var mat := StandardMaterial3D.new(); mat.albedo_color = Color(0.38,0.27,0.17); mat.roughness = 0.95
        mesh.material_override = mat
        wall.add_child(mesh)
        var shape := CollisionShape3D.new(); var b := BoxShape3D.new(); b.size = box.size; shape.shape = b; wall.add_child(shape)
        get_parent().add_child(wall)
        wall.global_position = global_position + -global_transform.basis.z * 3.0
