
check_has_interacted(self.id)
	if(has_interacted) {instance_destroy()}
can_talk_validation = function(){

	if(obj_player.current_text_line == 2){
		layer_clear_fx("Deco")
	}
}