extends PlayerState


func _on_airborne_state_physics_processing(delta: float) -> void:
	
	if player_controller.can_ledge_climb() and Input.is_action_pressed("jump"):
		# Sending the onLedgeClimb event tells the State Chart to switch to the LedgeClimb state
		player_controller.state_chart.send_event("onLedgeClimb")
	
	elif Input.is_action_just_pressed("jump") and player_controller.air_jumps_available > 0:
		player_controller.air_jump()
		player_controller.air_jumps_available -= 1
	
	if(Input.is_action_just_released("jump") and player_controller.velocity.y > 0):
		player_controller.decreaseJump()
	
	
	
	if player_controller.is_on_floor():
		player_controller.air_jumps_available = player_controller.air_jumps
		if player_controller.check_fall_speed():
			player_controller.camera_effects.add_fall_kick(2.0)
		player_controller.state_chart.send_event("onGrounded")
	player_controller.current_fall_velocity = player_controller.velocity.y
