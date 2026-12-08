// obj_minigame_corredor - Evento STEP
global.can_pause = false
obj_player.is_paused = true
var _dt = min(delta_time / 1000000, 0.1);

frame += 0.1;
if frame == 6 frame = 0

tempo_total += _dt;
shake     = min(24, max(0, shake - 40 * _dt));
flash     = max(0, flash - 2 * _dt);
transicao = max(0, transicao - 2.5 * _dt);

// rolagem do piso: sempre à deriva, e acelera a cada porta
scroll_alvo += 40 * _dt;
scroll_v    += (scroll_alvo - scroll_v) * (1 - power(0.05, _dt));

// textos flutuantes
for (var f = array_length(feedbacks) - 1; f >= 0; f--) {
    var _fb = feedbacks[f];
    _fb.t -= _dt;
    _fb.y -= 25 * _dt;
    if (_fb.t <= 0) array_delete(feedbacks, f, 1);
}

if (estado == "corredor") {

    tempo        -= _dt;
    tempo_rodada -= _dt;
    ruido = erros * 0.6;

    // --- Movimento de Amélie (WASD ou setas) ---
    var _dx = (keyboard_check(vk_right) || keyboard_check(ord("D"))) - (keyboard_check(vk_left) || keyboard_check(ord("A")));
    var _dy = (keyboard_check(vk_down)  || keyboard_check(ord("S"))) - (keyboard_check(vk_up)   || keyboard_check(ord("W")));
    if (_dx != 0 || _dy != 0) {
        var _dir = point_direction(0, 0, _dx, _dy);
        player_x += lengthdir_x(vel_player * _dt, _dir);
        player_y += lengthdir_y(vel_player * _dt, _dir);
    }
    player_x = clamp(player_x, 60, gui_w - 60);
    player_y = clamp(player_y, floor_top + 30, floor_bottom - 30);

    // --- As portas trocam de lugar em tempo real ---
    troca_timer -= _dt;
    if (troca_timer <= 0) {
        troca_timer = troca_intervalo * random_range(0.8, 1.2);
        var _a = doors[irandom(array_length(doors) - 1)];
        var _novo = irandom(slots_n - 1);
        if (_novo != _a.slot) {
            for (var q = 0; q < array_length(doors); q++) {
                if (doors[q].slot == _novo) { doors[q].slot = _a.slot; break; }   // troca com quem estava lá
            }
            _a.slot = _novo;
        }
    }
    for (var di = 0; di < array_length(doors); di++) {
        var _d  = doors[di];
        var _tx = slots_x[_d.slot];
        _d.x += clamp(_tx - _d.x, -vel_porta * _dt, vel_porta * _dt);
    }

    // --- Porta ao alcance ---
    perto = undefined;
    var _melhor = 99999;
    for (var pii = 0; pii < array_length(doors); pii++) {
        var _dp = doors[pii];
        var _dist = abs(player_x - _dp.x);
        if (_dist <= 70 && player_y <= floor_top + 120 && _dist < _melhor) {
            _melhor = _dist;
            perto = _dp;
        }
    }

    // --- Abrir (E, espaço ou clique) ---
    var _usar = keyboard_check_pressed(ord("E")) || keyboard_check_pressed(vk_space) || mouse_check_button_pressed(mb_left);
    if (_usar && !is_undefined(perto)) {
        abre_porta(perto);
    }

    // --- Tempo limite da rodada: não achou a porta correta a tempo ---
    if (estado == "corredor" && tempo_rodada <= 0) {
        if (registra_erro(gui_w * 0.5, "Tempo esgotado! O corredor se alongou.")) nova_rodada();
		global.d4_finnished = true;
	}

    // --- Tempo total esgotado ---
    if (estado == "corredor" && tempo <= 0) {
        termina_corredor(false);
		global.d4_finnished = true;
    }

} else if (estado == "fim") {

    // Tela de resultado com fade-out nos últimos segundos
    fim_timer -= _dt;
    fade_alpha = clamp(fim_timer / fade_duracao, 0, 1);
    if (fim_timer <= 0) {
        estado  = "fechado";     // garante que nada mais é desenhado
        visible = false;
		instance_create_depth(0,0,0,room_transition_manager, {target_room, target_entrance});
        instance_destroy();
    }
}
