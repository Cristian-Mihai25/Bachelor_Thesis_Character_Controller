extends PlayerState


@warning_ignore("unused_parameter")
func _on_ledge_climb_state_processing(delta: float) -> void:
	# Switch back to the onGrounded state if we are touching the floor
	if player_controller.is_on_floor():
		player_controller.air_jumps_available = player_controller.air_jumps
		player_controller.isLedgeClimbing = false
		player_controller.state_chart.send_event("onGrounded")

func _on_ledge_climb_state_entered() -> void:
	# Perform the ledge climb when the state is entered
	player_controller.ledgeClimb()
