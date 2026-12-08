can_talk_validation = function(){
	if(!bugou.has_interacted){
		interaction_blocked = true
		image_alpha = 0
	} else {
		interaction_blocked = false
		image_alpha = 1
	}
	if(obj_player.current_text_line = 4){
		layer_set_visible("combo", true)
	}
	if(has_interacted){
		bugou.image_alpha = 0
		image_alpha = 0;
	}
}