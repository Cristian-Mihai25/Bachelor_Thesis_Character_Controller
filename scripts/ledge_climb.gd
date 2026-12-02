extends PlayerState


func _on_ledge_climb_state_processing(delta: float) -> void:
	if player_controller.is_on_floor():
		player_controller.air_jumps_available = player_controller.air_jumps
		player_controller.isLedgeClimbing = false
		player_controller.state_chart.send_event("onGrounded")
	#player_controller.current_fall_velocity = player_controller.velocity.y # Replace with function body.


func _on_ledge_climb_state_entered() -> void:
	player_controller.ledgeClimb()
	player_controller.isLedgeClimbing = true # Replace with function body.
