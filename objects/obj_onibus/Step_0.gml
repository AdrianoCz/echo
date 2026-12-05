if(x<222){
	x += 1
	if(!audio_is_playing(snd_onibus)){
		audio_play_sound(snd_onibus, 1, true)
	}
	
}
if x == 222 {
	image_speed = 0;
	if obj_player.y < 196{
		obj_player.y +=1
		obj_player.sprite_index = spr_walk_down;
	}
	if(obj_player.y > 195){
		x += 1
		obj_player.image_alpha = 0;
		instance_create_depth(0,0,0,room_transition_manager, {target_room, target_entrance});
	}
	audio_stop_sound(snd_onibus)
	}
if x > 222{
	x+=1
		if(!audio_is_playing(snd_onibus)){
		audio_play_sound(snd_onibus, 1, true)
	}
}

