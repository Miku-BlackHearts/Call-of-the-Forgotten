extends Area2D

func _ready() -> void:
	connect("body_entered", Callable(self, "_on_body_entered"))

func _on_body_entered(body: Node) -> void:
	var candidate := body
	while candidate:
		if candidate.is_in_group("player") or candidate.has_method("on_spike_hit"):
			candidate.call_deferred("on_spike_hit")
			return
		candidate = candidate.get_parent()
