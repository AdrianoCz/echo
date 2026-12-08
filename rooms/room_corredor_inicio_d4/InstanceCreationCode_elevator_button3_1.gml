has_pressed = false;
do_interaction = function a() {
if(keyboard_check(ord("E")) && has_pressed = false){
	image_index = 1
	obj_elevator.sprite_index = elevador_abrindo;
	instance_destroy(apague_d4)
	audio_play_sound(elevator_button_press, 1, false)
	has_pressed = true;
}
}