// Pular créditos a qualquer momento com ESC
if (keyboard_check_pressed(vk_escape)) {
    if (audio_exists(musica_creditos) && audio_is_playing(musica_creditos)) {
        audio_stop_sound(musica_creditos);
    }
    // room_goto(rm_menu);
    game_restart();
    exit;
}

// Avança manualmente o timer do slide atual se apertar Espaço ou clicar (opcional)
if (estado == "EXIBINDO" && (keyboard_check_pressed(vk_space) || mouse_check_button_pressed(mb_left))) {
    timer = 0;
}

timer--;

switch (estado) {
    case "ESPERA_INICIAL":
        if (timer <= 0) {
            
            indice_slide = 0;
            estado = "EXIBINDO";
            timer = obter_duracao_slide(slides[indice_slide].tipo);
        }
        break;
        
    case "EXIBINDO":
        if (timer <= 0) {
            // Se ainda há próximo slide, vai para a pausa vazia antes dele
            if (indice_slide < array_length(slides) - 1) {
                estado = "PAUSA_VAZIA";
                timer = tempo_pausa_vazia;
            } else {
                estado = "CONCLUIDO";
                // Aqui você pode ir para o menu após o fim:
                // room_goto(rm_menu);
            }
        }
        break;
        
    case "PAUSA_VAZIA":
        if (timer <= 0) {
            indice_slide++;
            estado = "EXIBINDO";
            timer = obter_duracao_slide(slides[indice_slide].tipo);
        }
        break;
}