		var _fx = fx_create("_filter_screenshake");
		fx_set_single_layer(_fx, true);
		fx_set_parameter(_fx, "g_Magnitude", 2);
		layer_set_fx("Deco", _fx);

can_talk_validation = function(){
	if (obj_player.currently_talking = self.id){
		
		layer_clear_fx("Deco");
	} 
	
}