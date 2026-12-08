image_alpha = 0

do_interaction = function (){
	if(!has_interacted){
	if(!instance_exists(obj_mng_d2)){
		instance_create_depth(0,0, 1, obj_mng_d2)
		has_interacted = true
	}
	}

}