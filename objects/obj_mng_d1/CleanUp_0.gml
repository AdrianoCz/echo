// obj_minigame_anotacoes - Evento CLEAN UP
if (surface_exists(surf)) surface_free(surf);
display_set_gui_size(gui_w_orig, gui_h_orig);
if (usar_filtro_audio) audio_bus_main.effects[0] = undefined;   // [AUDIO] o som volta ao normal
// audio_stop_sound(zumbido);                                   // zumbido opcional
io_clear();    // limpa mouse/teclado: um clique ainda pressionado não reabre o minigame
obj_player.is_paused = false
global.can_pause = true;