if (!is_paused)
{
    var _show = false;

    // Entrance: show if it has no condition, or the condition has been interacted with
    var _ent = instance_place(x, y, obj_entrance);
    if (_ent != noone)
    {
        if (_ent.condition == noone || _ent.condition.has_interacted)
        {
            _show = true;
        }
    }

    // Generic interactable: show only if not interacted with yet
    var _gen = instance_place(x, y, obj_gen_interactable);
    if (_gen != noone && !_gen.has_interacted)
    {
        _show = true;
    }

    // NPC: show only if not interacted with and not blocked
    var _npc = instance_place(x, y, obj_npc);
    if (_npc != noone && !_npc.has_interacted && !_npc.interaction_blocked)
    {
        _show = true;
    }

    if (_show)
    {
        var _cam = view_camera[0];
        var _sx = display_get_gui_width() / camera_get_view_width(_cam);
        var _sy = display_get_gui_height() / camera_get_view_height(_cam);

        var _gx = ((bbox_left + bbox_right) / 2 - camera_get_view_x(_cam)) * _sx;
        var _gy = (bbox_top - 4 - camera_get_view_y(_cam)) * _sy;
		
		draw_set_font(font_npc_name);
        draw_set_halign(fa_center);
        draw_set_valign(fa_bottom);
        draw_set_color(c_yellow);

        draw_text(_gx, _gy, "[E]");

        // reset
        draw_set_halign(fa_left);
        draw_set_valign(fa_top);
        draw_set_color(c_white);
    }
}
if (last_text_line != current_text_line){
	current_text_index = 0;
	last_text_line = current_text_line
}
if (currently_talking != noone){
	var delta_x = 192 
	
	var x1 = 0 + delta_x * 2;
	var y1 = window_get_height() - 224;
	var x2 = window_get_width() - delta_x;
	var y2 = window_get_height() - 64;
	
	rectangles = [
	[x1-1,y1-1,x2+1,y2+1, c_white],
	[x1,y1,x2,y2, c_black],
	[delta_x-1,y1+7,delta_x+151,y2-7, c_white],
	[delta_x,y1+8,delta_x + 150,y2-8, c_black]
	]
	
	for(var i =0; i<4; i++){
	var rect = rectangles[i]
	draw_set_colour(rect[4])
	draw_rectangle(rect[0], rect[1], rect[2], rect[3], false);
	}
	draw_sprite_ext(current_portrait, 0, delta_x + 3.75 , y2 - 7 , 1.5, 1.5 ,0,c_white, 1)

	var text_x = x1 + 32;
	var text_y = y1+48;
	
	draw_set_colour(c_white);

	draw_set_font(font_npc_name);
	
	draw_text( text_x, text_y-32, current_npc_name);
	
	draw_set_font(font_regular_interaction);
	if(current_text[current_text_line][0] == "text" || current_text[current_text_line][0] == "text_amelie"){
	draw_text_ext(text_x, text_y, string_copy(current_text[current_text_line][1],1, current_text_index),16,726);
	
	if(current_text_index <= string_length(current_text[current_text_line][1])){current_text_index += 0.33;
				if (!audio_is_playing(bleep003)){
	audio_play_sound(bleep003, 1, false)}};
	}
	if(current_text[current_text_line][0] == "choice"){
	
	for( var i = 2; i < array_length(current_text[current_text_line]); i++ ){
	draw_text_ext(text_x , text_y + 24 * (i-2), current_text[current_text_line][i],16,726);
	}
	draw_arrow(text_x - 24, text_y + 24 * current_choice + 12, text_x - 12, text_y + 24 * current_choice + 12, 5)
	}
}
