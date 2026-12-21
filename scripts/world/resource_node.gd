extends StaticBody3D

@export var resource_type := "wood"
@export var amount := 12
var depleted := false

func harvest(player: Node) -> void:
    if depleted: return
    var gathered := mini(3, amount)
    amount -= gathered
    player.add_resource(resource_type, gathered)
    if amount <= 0:
        depleted = true
        queue_free()
