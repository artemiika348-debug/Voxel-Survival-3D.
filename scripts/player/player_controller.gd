extends CharacterBody3D

const WALK_SPEED := 5.2
const RUN_SPEED := 7.6
const JUMP_VELOCITY := 5.0
const LOOK_SENSITIVITY := 0.004

var health := 100.0
var hunger := 100.0
var thirst := 100.0
var stamina := 100.0
var inventory: Dictionary = {
    "wood": 0, "stone": 0, "metal": 0, "berries": 0,
    "campfire": 0, "wall": 0, "stone_axe": 0
}
var joystick := Vector2.ZERO
var look_delta := Vector2.ZERO
var crouching := false
var running := false
var yaw := 0.0
var pitch := -0.18
var camera: Camera3D
var camera_pivot: Node3D
var attack_cooldown := 0.0
var survival_tick := 0.0

func _ready() -> void:
    _build_character()
    _build_camera()
    _add_collision()

func _build_character() -> void:
    var body_mesh := MeshInstance3D.new()
    var capsule := CapsuleMesh.new()
    capsule.radius = 0.36
    capsule.height = 1.65
    body_mesh.mesh = capsule
    body_mesh.position.y = 0.83
    var body_material := StandardMaterial3D.new()
    body_material.albedo_color = Color(0.19, 0.29, 0.25)
    body_material.roughness = 0.88
    body_mesh.material_override = body_material
    add_child(body_mesh)

    var head := MeshInstance3D.new()
    var head_mesh := SphereMesh.new()
    head_mesh.radius = 0.22
    head_mesh.height = 0.44
    head.mesh = head_mesh
    head.position = Vector3(0, 1.72, 0)
    head.material_override = body_material
    add_child(head)

func _build_camera() -> void:
    camera_pivot = Node3D.new()
    camera_pivot.position = Vector3(0, 1.45, 0)
    add_child(camera_pivot)
    var spring := SpringArm3D.new()
    spring.spring_length = 4.2
    spring.margin = 0.2
    camera_pivot.add_child(spring)
    camera = Camera3D.new()
    camera.position = Vector3(0, 0, 0)
    camera.fov = 72.0
    spring.add_child(camera)
    camera.current = true

func _add_collision() -> void:
    var collision := CollisionShape3D.new()
    var shape := CapsuleShape3D.new()
    shape.radius = 0.36
    shape.height = 1.8
    collision.shape = shape
    collision.position.y = 0.9
    add_child(collision)

func _physics_process(delta: float) -> void:
    if not is_on_floor():
        velocity.y -= 9.8 * delta
    else:
        velocity.y = maxf(velocity.y, 0.0)

    yaw -= look_delta.x * LOOK_SENSITIVITY
    pitch = clampf(pitch - look_delta.y * LOOK_SENSITIVITY, -0.9, 0.55)
    look_delta = Vector2.ZERO
    rotation.y = yaw
    camera_pivot.rotation.x = pitch

    var input_vector := joystick
    if input_vector.length() < 0.05:
        input_vector = Input.get_vector("move_left", "move_right", "move_forward", "move_back")
    var camera_basis := camera_pivot.global_transform.basis
    var forward := -camera_basis.z
    var right := camera_basis.x
    var direction := (right * input_vector.x + forward * -input_vector.y)
    direction.y = 0.0
    direction = direction.normalized()

    var can_run := running and stamina > 1.0 and not crouching
    var speed := RUN_SPEED if can_run else WALK_SPEED
    if crouching:
        speed *= 0.55
    if direction.length() > 0.01:
        velocity.x = direction.x * speed
        velocity.z = direction.z * speed
    else:
        velocity.x = move_toward(velocity.x, 0.0, WALK_SPEED * 5.0 * delta)
        velocity.z = move_toward(velocity.z, 0.0, WALK_SPEED * 5.0 * delta)

    if Input.is_action_just_pressed("jump") and is_on_floor():
        velocity.y = JUMP_VELOCITY
    move_and_slide()

    if can_run and direction.length() > 0.1:
        stamina = maxf(0.0, stamina - delta * 13.0)
    else:
        stamina = minf(100.0, stamina + delta * 8.0)
    survival_tick += delta
    if survival_tick >= 1.0:
        survival_tick = 0.0
        hunger = maxf(0.0, hunger - 0.12)
        thirst = maxf(0.0, thirst - 0.19)
        if hunger <= 0.0 or thirst <= 0.0:
            health = maxf(0.0, health - 1.0)
    attack_cooldown = maxf(0.0, attack_cooldown - delta)

func add_resource(kind: String, amount: int) -> void:
    inventory[kind] = int(inventory.get(kind, 0)) + amount

func interact() -> String:
    var origin := camera.global_position
    var target := origin + (-camera.global_transform.basis.z * 4.5)
    var query := PhysicsRayQueryParameters3D.create(origin, target)
    query.exclude = [get_rid()]
    var hit := get_world_3d().direct_space_state.intersect_ray(query)
    if hit.is_empty():
        return "Nothing in reach"
    var collider: Object = hit.get("collider")
    if collider != null and collider.has_method("harvest"):
        collider.harvest(self)
        return "Resource collected"
    return "Nothing to collect"

func craft(item: String) -> bool:
    match item:
        "campfire":
            if int(inventory.wood) >= 8 and int(inventory.stone) >= 4:
                inventory.wood -= 8
                inventory.stone -= 4
                inventory.campfire += 1
                return true
        "wall":
            if int(inventory.wood) >= 10:
                inventory.wood -= 10
                inventory.wall += 1
                return true
        "stone_axe":
            if int(inventory.wood) >= 5 and int(inventory.stone) >= 8:
                inventory.wood -= 5
                inventory.stone -= 8
                inventory.stone_axe += 1
                return true
    return false

func eat_berries() -> bool:
    if int(inventory.berries) <= 0:
        return false
    inventory.berries -= 1
    hunger = minf(100.0, hunger + 22.0)
    return true

func drink_water() -> void:
    thirst = minf(100.0, thirst + 18.0)

func place_building(kind: String) -> bool:
    if kind != "wall" or int(inventory.get("wall", 0)) <= 0:
        return false
    var wall_body := StaticBody3D.new()
    var wall_mesh := MeshInstance3D.new()
    var box := BoxMesh.new()
    box.size = Vector3(3.0, 2.4, 0.22)
    wall_mesh.mesh = box
    var material := StandardMaterial3D.new()
    material.albedo_color = Color(0.35, 0.24, 0.15)
    material.roughness = 0.95
    wall_mesh.material_override = material
    wall_body.add_child(wall_mesh)
    var collision := CollisionShape3D.new()
    var shape := BoxShape3D.new()
    shape.size = box.size
    collision.shape = shape
    wall_body.add_child(collision)
    get_parent().add_child(wall_body)
    wall_body.global_position = global_position - global_transform.basis.z * 3.0
    wall_body.global_position.y = 1.2
    wall_body.rotation.y = rotation.y
    inventory.wall -= 1
    return true
