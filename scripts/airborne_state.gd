extends PlayerState


func _on_airborne_state_physics_processing(delta: float) -> void:
	
	#if Input.is_action_pressed("jump"):
	
	if player_controller.can_ledge_climb() and Input.is_action_pressed("jump"):
		# Sending the onLedgeClimb event tells the State Chart to switch to the LedgeClimb state
		player_controller.state_chart.send_event("onLedgeClimb")
	
	if Input.is_action_just_pressed("jump"):
		if player_controller.can_jump():
			player_controller.jump()
		# If coyote time does not apply, perform a simple air jump instead
		elif  player_controller.air_jumps_available > 0:
			player_controller.air_jump()
			player_controller.air_jumps_available -= 1
		# No jump is possible right now, so remember the press for a potential buffered jump
		else:
			player_controller.handleJumpBufferTime()
	
	# Check wether the jump button is not pressed, the player's velocity is positive (they are moving up)
	# and whether the minimum jump time has elapsed
	if(not Input.is_action_pressed("jump") and player_controller.velocity.y > 0 
	and player_controller.can_cut_jump()):
		player_controller.decreaseJump()
	
	if( not Input.is_action_pressed("sprint")):
		player_controller.walk()

	
	
	if player_controller.is_on_floor():
		player_controller.air_jumps_available = player_controller.air_jumps
		if player_controller.check_fall_speed():
			player_controller.camera_effects.add_fall_kick(2.0)
		if not Input.is_action_pressed("sprint"):
			player_controller.state_chart.send_event("onGrounded")
		else:
			player_controller.state_chart.send_event("onSprinting")
	player_controller.current_fall_velocity = player_controller.velocity.y
