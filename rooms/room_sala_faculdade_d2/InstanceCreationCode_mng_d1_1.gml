image_alpha = 0
has_interacted = false;

do_interaction = function (){
	if(!has_interacted){
	if(!instance_exists(obj_mng_d1)){
		instance_create_depth(0,0, 1, obj_mng_d1)
		has_interacted = true
		global.sala_d1_can_enter = false
	}
	}

}