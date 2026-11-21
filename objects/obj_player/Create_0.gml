global.can_pause = true;
my_velocty = 4;
facing_direction = 1;
current_text = "";
currently_talking = noone;
current_text_index = 0;
current_text_line = 0;
current_portrait = noone;
current_npc_name = "";
last_text_line = 0;
current_choice = 0;
lasting_choices = [];

my_echo = audio_effect_create(AudioEffectType.Delay, {
    time: 0.25,    
    feedback: 0.5,  
    mix: 0.4        
});