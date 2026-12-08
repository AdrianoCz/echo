// obj_minigame_enfrentamento - Evento STEP
global.can_pause = false
obj_player.is_paused = true;

var _dt = min(delta_time / 1000000, 0.1);
var _mx = device_mouse_x_to_gui(0);
var _my = device_mouse_y_to_gui(0);

tempo_total += _dt;

// distorção suavizada rumo ao alvo (cada ligação correta desfaz uma camada)
distorcao_vis += (distorcao_alvo - distorcao_vis) * (1 - power(0.1, _dt));
bump       = max(0, bump - 0.6 * _dt);
flash      = max(0, flash - 2.5 * _dt);
destaque_t = max(0, destaque_t - _dt);
legenda_chars += 60 * _dt;                       // efeito de digitação

// posição desenhada dos nós: tremem conforme a distorção
var _dist = clamp(distorcao_vis + bump, 0, 1) * intensidade_efeito;
for (var i = 0; i < array_length(nos); i++) {
    var _n = nos[i];
    _n.px = _n.x + dsin(tempo_total * 70 + _n.fase) * _dist * 6;
    _n.py = _n.y + dcos(tempo_total * 55 + _n.fase) * _dist * 6;
}

// linhas vermelhas de erro somem sozinhas
for (var e = array_length(linhas_erradas) - 1; e >= 0; e--) {
    linhas_erradas[e].t -= _dt;
    if (linhas_erradas[e].t <= 0) array_delete(linhas_erradas, e, 1);
}

if (estado == "jogando") {

    hover = procura_no_em(_mx, _my);

    // começar a arrastar a partir de um nó
    if (mouse_check_button_pressed(mb_left) && hover != -1) origem = hover;

    // soltar: tenta ligar com o nó sob o mouse
    if (origem != -1 && !mouse_check_button(mb_left)) {
        if (hover != -1 && hover != origem) tentativa(origem, hover);
        origem = -1;
    }

    if (keyboard_check_pressed(ord("H"))) usa_dica();

    // sem nada para ligar: encerra direto
    if (total == 0 && estado == "jogando") comeca_linhas(dados.final_linhas, "revelacao");

} else if (estado == "linhas") {

    linha_t     += _dt;
    linha_chars += 50 * _dt;
    var _len = string_length(linhas[linha_i]);

    var _avanca = mouse_check_button_pressed(mb_left) || keyboard_check_pressed(vk_space) || keyboard_check_pressed(vk_enter);
    if (_avanca) {
        if (linha_chars < _len) linha_chars = _len;   // primeiro clique completa o texto
        else proxima_linha();
    }

} else if (estado == "fim") {

    fim_timer -= _dt;
    fade_alpha = clamp(fim_timer / fade_duracao, 0, 1);
	if(decision_manager.sanity >=50){
		target_room = good_ending;
		target_entrance = entrance_good_ending;
		instance_create_depth(0,0,0,room_transition_manager, {target_room, target_entrance});
	} else if (decision_manager.sanity <50){
		target_room = bad_ending;
		target_entrance = entrance_bad_ending;
		instance_create_depth(0,0,0,room_transition_manager, {target_room, target_entrance});
	}
    if (fim_timer <= 0) {
        estado  = "fechado";     // garante que nada mais é desenhado
        visible = false;
        instance_destroy();
    }
}
