target_room = room_casa_inicio_d1
target_entrance = entrance_house
load_game_function = load_game(2)

on_left_click = function a() {
		if(file_exists("save2.dat") && layer_get_visible("play_menu")){ 
			load_game_function();
			target_room = decision_manager.curr_room;
			target_entrance = decision_manager.target_entrance;
			instance_create_depth(0,0,0,room_transition_manager, {target_room, target_entrance, load_game_function});
		} else if (layer_get_visible("play_menu")) {
		instance_create_depth(0,0,0,room_transition_manager, {target_room, target_entrance});}	
}