image_alpha = 0

do_interaction = function (){
	if(!has_interacted && agatha.has_interacted){
	if(!instance_exists(4)){
		instance_create_depth(0,0, 1, obj_mng_d4)
		has_interacted = true
	}
	}

}