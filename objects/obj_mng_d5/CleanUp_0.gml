// obj_minigame_enfrentamento - Evento CLEAN UP
if (surface_exists(surf)) surface_free(surf);
display_set_gui_size(gui_w_orig, gui_h_orig);
io_clear();    // limpa mouse/teclado: um clique ou tecla ainda pressionado não reabre o minigame
global.can_pause = true;
obj_player.is_paused = false
