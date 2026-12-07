check_has_interacted(self.id);
check_has_applied_effect(self.id)

if (has_interacted == false){
can_talk_validation = function a (){
	if(array_length(get_interaction_result("evento_caderno")) > 0){
			if(get_interaction_result("evento_caderno")[0][2] == 0){
		self.interaction_text[2][1] = "Valeu!"
	} else if (get_interaction_result("evento_caderno")[0][2] == 1){
		self.interaction_text[2][1] = "Beleza, não esquece de me passar em!"
	}
	}
	if(x  + 10 != obj_player.x && has_interacted = false){
		x += 1
	} else if (has_interacted== false) {
		keyboard_key_press(ord("E"));
	}
	if(has_interacted){
	x += 1
	keyboard_key_release(ord("E"))
	} 
	if(x >= room_width){
		image_alpha = 0
	}
}} else {
	can_talk_validation = function(){image_alpha = 0}
}