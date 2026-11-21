function stop_player(){
	obj_player.hinput = 0;
	obj_player.xinput = 0;
	audio_stop_sound(snd_passo);
}