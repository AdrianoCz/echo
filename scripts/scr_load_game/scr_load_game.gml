function load_game(index){
	    var _context = {
        saved_index: index
    };
    return method(_context, function a(){ 
        target_room = room_casa_inicio_d1;
        target_entrance = entrance_house;
        
		
        var buffer = buffer_load("save" + string(saved_index) + ".dat");
        buffer_seek(buffer, buffer_seek_start, 0);
        
		var things = json_parse(buffer_read(buffer, buffer_string))
        decision_manager.lasting_choices = things.choices
        decision_manager.has_interacted_list = things.interacted
		decision_manager.applied_effect_list = things.applied_effect
		decision_manager.sanity = things.curr_sanity
		decision_manager.curr_room = things.curr_room;
		decision_manager.target_entrance = things.target_entrance

		if (variable_struct_exists(things, "global_save") && is_struct(things.global_save)) {
			var _names = variable_struct_get_names(things.global_save);
			for (var i = 0; i < array_length(_names); i++) {
				var _key = _names[i];
				if (!string_starts_with(_key, "__")) {
					variable_global_set(_key, variable_struct_get(things.global_save, _key));
				}
			}
		}
		
        buffer_delete(buffer);
    }); 	
}