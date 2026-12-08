do_interaction = function (){
	if(!has_interacted){
	if(!instance_exists(obj_mng_d5)){
		instance_create_depth(0,0, 1, obj_mng_d5)
		has_interacted = true
	}
	}

}