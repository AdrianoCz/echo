function save_game(index){
	save_notification_show();
    var buffer = buffer_create(1024, buffer_grow, 1);
    
	var _de_mg_save = {
		choices: decision_manager.lasting_choices,
		interacted: decision_manager.has_interacted_list,
		applied_effect: decision_manager.applied_effect_list,
		curr_sanity: decision_manager.sanity,
		curr_room: room,
		target_entrance: {x: obj_player.x, y: obj_player.y},
		global_save : global
	}
	
    buffer_write(buffer, buffer_string, json_stringify(_de_mg_save));

        
    buffer_save(buffer, "save" + string(index) + ".dat");
    buffer_delete(buffer); 
}