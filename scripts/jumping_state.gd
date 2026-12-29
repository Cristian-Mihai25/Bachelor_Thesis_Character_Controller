extends PlayerState




func _on_jumping_state_processing(delta: float) -> void:
	if(player_controller.velocity.y <0):
		player_controller.state_chart.send_event("onFalling") # Replace with function body.
	
	
