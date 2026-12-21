extends Node3D

const ResourceNode = preload("res://scripts/world/resource_node.gd")
var rng := RandomNumberGenerator.new()

func build(root: Node) -> void:
    rng.randomize()
    _ground()
    _water()
    for i in range(90):
        var x := rng.randf_range(-85, 85); var z := rng.randf_range(-85, 85)
        if Vector2(x,z).length() < 8: continue
        _resource(Vector3(x, 0, z), "wood" if i % 3 != 0 else "stone")
    for i in range(24):
        var x := rng.randf_range(-75,75); var z := rng.randf_range(-75,75)
        _tree(Vector3(x,0,z))
    _ruin(Vector3(24,0,-18))
    _ruin(Vector3(-32,0,36))

func _mat(color: Color, rough := 0.9) -> StandardMaterial3D:
    var m := StandardMaterial3D.new(); m.albedo_color = color; m.roughness = rough; return m

func _ground() -> void:
    var body := StaticBody3D.new(); add_child(body)
    var mesh := MeshInstance3D.new(); var plane := PlaneMesh.new(); plane.size = Vector2(220,220); mesh.mesh = plane
    mesh.material_override = _mat(Color(0.19,0.29,0.18)); body.add_child(mesh)
    var col := CollisionShape3D.new(); var shape := BoxShape3D.new(); shape.size = Vector3(220,0.2,220); col.shape = shape; col.position.y = -0.1; body.add_child(col)

func _water() -> void:
    var water := MeshInstance3D.new(); var plane := PlaneMesh.new(); plane.size = Vector2(30,18); water.mesh = plane
    water.position = Vector3(48,0.08,22)
    var m := StandardMaterial3D.new(); m.albedo_color = Color(0.08,0.29,0.38,0.78); m.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA; m.metallic = 0.35; m.roughness = 0.12
    water.material_override = m; add_child(water)

func _resource(pos: Vector3, kind: String) -> void:
    var node := ResourceNode.new(); node.resource_type = kind; node.amount = 18 if kind == "wood" else 12; add_child(node); node.position = pos
    var mesh := MeshInstance3D.new()
    if kind == "wood":
        var cylinder := CylinderMesh.new(); cylinder.top_radius = 0.65; cylinder.bottom_radius = 0.8; cylinder.height = 2.2; mesh.mesh = cylinder; mesh.position.y = 1.1; mesh.material_override = _mat(Color(0.28,0.18,0.1))
    else:
        var rock := SphereMesh.new(); rock.radius = 0.9; rock.height = 1.5; mesh.mesh = rock; mesh.position.y = 0.65; mesh.scale = Vector3(1.2,0.8,1.0); mesh.material_override = _mat(Color(0.34,0.36,0.37))
    node.add_child(mesh)
    var col := CollisionShape3D.new(); var s := SphereShape3D.new(); s.radius = 1.0; col.shape = s; col.position.y = 0.8; node.add_child(col)

func _tree(pos: Vector3) -> void:
    var tree := Node3D.new(); add_child(tree); tree.position = pos
    var trunk := MeshInstance3D.new(); var c := CylinderMesh.new(); c.top_radius=0.16; c.bottom_radius=0.28; c.height=3.0; trunk.mesh=c; trunk.position.y=1.5; trunk.material_override=_mat(Color(0.24,0.14,0.08)); tree.add_child(trunk)
    var crown := MeshInstance3D.new(); var s := SphereMesh.new(); s.radius=1.35; s.height=2.8; crown.mesh=s; crown.position.y=3.6; crown.material_override=_mat(Color(0.12,0.27,0.13)); tree.add_child(crown)

func _ruin(pos: Vector3) -> void:
    for i in range(4):
        var wall := MeshInstance3D.new(); var b := BoxMesh.new(); b.size=Vector3(5,2.5,0.25); wall.mesh=b; wall.position=pos+Vector3((i%2)*2.5-1.25,1.25,(i/2)*2.5-1.25); wall.material_override=_mat(Color(0.31,0.32,0.29)); add_child(wall)
