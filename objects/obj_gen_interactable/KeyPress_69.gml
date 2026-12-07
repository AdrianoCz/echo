if (do_interaction != "") {
	if(place_meeting(x,y, obj_player)){
	do_interaction();
	}
	}
if (interacts){
	if(place_meeting(x,y, obj_player)){
	if(!instance_exists(obj_inspecao)){
	instance_create_depth(0,0, 1, obj_inspecao, {text: interaction_text})
	has_interacted = true;
	}
	}
}