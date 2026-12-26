extends Area3D

@export var player: CharacterBody3D
@export var respawn_point: Marker3D

# Called when the node enters the scene tree for the first time.
func _ready() -> void:
	pass # Replace with function body.


# Called every frame. 'delta' is the elapsed time since the previous frame.
func _process(delta: float) -> void:
	pass


func _on_body_entered(body: Node3D) -> void:
	if body == player:
		player.current_room = self
		player.room_changed.emit(self)


func _on_body_exited(body: Node3D) -> void:
	if body == player and player.current_room == self:
		for room in get_tree().get_nodes_in_group("rooms"):
			if room != self and room.overlaps_body(player):
				player.current_room = room
				player.room_changed.emit(room)
				return
