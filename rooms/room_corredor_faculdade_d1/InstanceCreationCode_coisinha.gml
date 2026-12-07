can_talk_validation = function(){
	if(array_length(get_interaction_result("evento_caderno")) > 0){
		if(get_interaction_result("evento_caderno")[0][2] == 0){
		self.interaction_text[2][1] = "valeu!"
	} else if (get_interaction_result("evento_caderno")[0][2] == 1){
		self.interaction_text[2][1] = "beleza, não esquece de me passar em!"
	}
	}
}