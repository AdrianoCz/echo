image_alpha = 0
do_interaction = function (){
	obj_player.is_paused = true;
	stop_player();
	obj_player.sprite_index = spr_idle_down;
	if(!instance_exists(obj_onibus)){
	instance_create_layer(-120, 94, layer_get_id("Deco"), obj_onibus, {target_room: room_corredor_faculdade_d1, target_entrance: entrance_faculdade_d1})
	}
}