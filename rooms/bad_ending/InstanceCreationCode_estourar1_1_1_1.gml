can_talk_validation = function(){
	if(telefone_bagulho.has_interacted){
		interaction_blocked = false
	}
}
on_interaction_effect = function(){
	instance_create_depth(0,0,1, fade_in, {faca: function(){instance_create_depth(0,0, 1, obj_creditos)} })
}