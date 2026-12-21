extends Node3D

const ResourceNode = preload("res://scripts/world/resource_node.gd")
var rng := RandomNumberGenerator.new()

func build() -> void:
    rng.randomize()
    _create_ground()
    _create_water()
    _create_forest()
    _create_rocks()
    _create_ruins()

func _material(color: Color, roughness: float = 0.9) -> StandardMaterial3D:
    var material := StandardMaterial3D.new()
    material.albedo_color = color
    material.roughness = roughness
    return material

func _create_ground() -> void:
    var ground := StaticBody3D.new()
    ground.name = "Ground"
    add_child(ground)
    var mesh_instance := MeshInstance3D.new()
    var plane := PlaneMesh.new()
    plane.size = Vector2(220.0, 220.0)
    plane.subdivide_width = 32
    plane.subdivide_depth = 32
    mesh_instance.mesh = plane
    mesh_instance.material_override = _material(Color(0.20, 0.29, 0.17))
    ground.add_child(mesh_instance)
    var collision := CollisionShape3D.new()
    var shape := BoxShape3D.new()
    shape.size = Vector3(220.0, 0.5, 220.0)
    collision.shape = shape
    collision.position.y = -0.25
    ground.add_child(collision)

func _create_water() -> void:
    var water := MeshInstance3D.new()
    var plane := PlaneMesh.new()
    plane.size = Vector2(34.0, 22.0)
    water.mesh = plane
    water.position = Vector3(48.0, 0.04, 22.0)
    var material := StandardMaterial3D.new()
    material.albedo_color = Color(0.035, 0.19, 0.25, 0.78)
    material.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
    material.metallic = 0.25
    material.roughness = 0.18
    water.material_override = material
    add_child(water)

func _create_forest() -> void:
    for index in range(72):
        var x := rng.randf_range(-92.0, 92.0)
        var z := rng.randf_range(-92.0, 92.0)
        if Vector2(x, z).length() < 11.0 or Vector2(x - 48.0, z - 22.0).length() < 20.0:
            continue
        _create_tree(Vector3(x, 0.0, z))

func _create_tree(position_3d: Vector3) -> void:
    var tree := ResourceNode.new()
    tree.resource_type = "wood"
    tree.amount = 18
    tree.position = position_3d
    add_child(tree)

    var trunk := MeshInstance3D.new()
    var trunk_mesh := CylinderMesh.new()
    trunk_mesh.top_radius = 0.18
    trunk_mesh.bottom_radius = 0.3
    trunk_mesh.height = 2.8
    trunk.mesh = trunk_mesh
    trunk.position.y = 1.4
    trunk.material_override = _material(Color(0.25, 0.15, 0.08))
    tree.add_child(trunk)

    var crown := MeshInstance3D.new()
    var crown_mesh := SphereMesh.new()
    crown_mesh.radius = 1.35
    crown_mesh.height = 2.6
    crown.mesh = crown_mesh
    crown.position.y = 3.35
    crown.material_override = _material(Color(0.12, 0.25, 0.11))
    tree.add_child(crown)

    var collision := CollisionShape3D.new()
    var sphere := SphereShape3D.new()
    sphere.radius = 1.15
    collision.shape = sphere
    collision.position.y = 1.6
    tree.add_child(collision)

func _create_rocks() -> void:
    for index in range(38):
        var x := rng.randf_range(-95.0, 95.0)
        var z := rng.randf_range(-95.0, 95.0)
        if Vector2(x, z).length() < 9.0:
            continue
        var rock_node := ResourceNode.new()
        rock_node.resource_type = "stone"
        rock_node.amount = 14
        rock_node.position = Vector3(x, 0.0, z)
        add_child(rock_node)

        var rock := MeshInstance3D.new()
        var rock_mesh := SphereMesh.new()
        rock_mesh.radius = rng.randf_range(0.65, 1.05)
        rock_mesh.height = 1.35
        rock.mesh = rock_mesh
        rock.scale = Vector3(1.3, 0.8, 1.0)
        rock.position.y = 0.58
        rock.material_override = _material(Color(0.34, 0.36, 0.37))
        rock_node.add_child(rock)

        var collision := CollisionShape3D.new()
        var shape := SphereShape3D.new()
        shape.radius = 1.0
        collision.shape = shape
        collision.position.y = 0.65
        rock_node.add_child(collision)

func _create_ruins() -> void:
    _ruin(Vector3(24.0, 0.0, -18.0))
    _ruin(Vector3(-32.0, 0.0, 36.0))

func _ruin(origin: Vector3) -> void:
    var ruins := Node3D.new()
    ruins.position = origin
    add_child(ruins)
    for index in range(4):
        var wall := MeshInstance3D.new()
        var box := BoxMesh.new()
        box.size = Vector3(5.0, 2.6, 0.3)
        wall.mesh = box
        wall.position = Vector3((index % 2) * 2.5 - 1.25, 1.3, (index / 2) * 2.5 - 1.25)
        wall.material_override = _material(Color(0.31, 0.32, 0.29))
        ruins.add_child(wall)
