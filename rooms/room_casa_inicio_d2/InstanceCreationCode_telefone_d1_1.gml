		var _fx = fx_create("_filter_screenshake");
		fx_set_single_layer(_fx, true);
		fx_set_parameter(_fx, "g_Magnitude", 2);
		layer_set_fx("Deco", _fx);

can_talk_validation = function(){
	if (has_interacted){
		layer_clear_fx("Deco");
	}

}
interacts = true;
interaction_text = "7 chamadas perdidas - mãe - 'droga... esqueci de ligar de manhã.'"