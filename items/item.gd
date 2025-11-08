extends Area2D
signal picked_up
func init(type, _position):
	position = _position
	if type == "block":
		$Sprite2D.hide()

func _on_body_entered(body: Node2D) -> void:
	picked_up.emit()
	queue_free()
