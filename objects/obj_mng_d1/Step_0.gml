obj_player.is_paused = true;
global.can_pause = false;
stop_player();
// obj_minigame_anotacoes - Evento STEP
var _dt = min(delta_time / 1000000, 0.1) * dot;
var _mx = device_mouse_x_to_gui(0);
var _my = device_mouse_y_to_gui(0);

dot_cycle_counter++

if(dot_cycle_counter == 60){
dot *= 1.01
dot_cycle_counter = 0
show_debug_message(_dt)
}

// Quanto pior a mente, mais pálido e abafado fica tudo
palidez = 1 - clamp(mente, 0, 100) / 100;
if (usar_filtro_audio) fx_lpf.cutoff = 20000 * power(0.035, palidez);   // [AUDIO] 20000 Hz -> 700 Hz
// audio_sound_gain(zumbido, palidez * 0.6, 0);                         // zumbido opcional

if (estado == "jogando") {

    tempo       -= _dt;
    tempo_total += _dt;
    mente = clamp(mente - drenagem * _dt, 0, 100);

    // --- A mente oscila: as linhas do caderno balançam mais quando a mente piora ---
    var _ay = 6 + palidez * 34;
    var _ax = 4 + palidez * 22;
    for (var i = 0; i < array_length(slots); i++) {
        var _s = slots[i];
        _s.x = _s.bx + _ax * dsin(tempo_total * 95  + _s.fase);
        _s.y = _s.by + _ay * dsin(tempo_total * 150 + _s.fase * 1.7);
    }

    // --- Interrupção do garoto inconveniente ---
    var _consumido = false;
    if (interr_ativa) {
        interr_resta -= _dt;
        if (mouse_check_button_pressed(mb_left)
            && point_in_rectangle(_mx, _my, interr_box.x1, interr_box.y1, interr_box.x2, interr_box.y2)) {
            interr_ativa = false;                       // dispensou o garoto
            interr_timer = random_range(10, 15);
            _consumido = true;
        } else if (interr_resta <= 0) {
            interr_ativa = false;                       // ignorou: a mente sofre
            interr_timer = random_range(10, 15);
            mente -= pen_interrupcao;
            add_feedback(950, 200, "Distraída...", c_red);
        }
    } else {
        interr_timer -= _dt;
        if (interr_timer <= 0) {
            interr_ativa = true;
            interr_resta = interr_dur;
        }
    }

    // --- Pegar uma anotação do quadro ---
    if (mouse_check_button_pressed(mb_left) && !_consumido && is_undefined(arrastando)) {
        for (var k = array_length(notas) - 1; k >= 0; k--) {
            var _n = notas[k];
            if (_n.estado == 0
                && point_in_rectangle(_mx, _my, _n.x - nota_w * 0.5, _n.y - nota_h * 0.5,
                                                _n.x + nota_w * 0.5, _n.y + nota_h * 0.5)) {
                arrastando = _n;
                break;
            }
        }
    }

    // --- Arrastar e soltar ---
    hover_slot = -1;
    hover_d    = 99999;
    if (!is_undefined(arrastando)) {
        var _nd  = arrastando;
        var _seg = mouse_check_button(mb_left);

        if (_seg) {
            var _j = palidez * 14;                      // a mão treme com a mente
            _nd.x = _mx + dsin(tempo_total * 540) * _j;
            _nd.y = _my + dcos(tempo_total * 430) * _j;
        }

        // linha livre mais próxima
        for (var sl = 0; sl < array_length(slots); sl++) {
            var _sc = slots[sl];
            if (_sc.livre) {
                var _dd = point_distance(_nd.x, _nd.y, _sc.x, _sc.y);
                if (_dd < hover_d) { hover_d = _dd; hover_slot = sl; }
            }
        }
        if (hover_d > tol_solta) hover_slot = -1;

        if (!_seg) {
            // soltou
            if (hover_slot != -1) {
                var _alvo = slots[hover_slot];
                if (hover_d <= tol_ok) {
                    if (hover_d <= tol_perfeito) {
                        perfeitos++;
                        mente += bonus_perfeito;
                        add_feedback(_alvo.x, _alvo.y - 40, "Perfeito!", c_lime);
                    } else {
                        oks += 0.75;
                        mente += bonus_ok;
                        add_feedback(_alvo.x, _alvo.y - 40, "Ok", c_yellow);
                    }
                    _nd.estado   = 2;
                    _nd.slot     = hover_slot;
                    _nd.placed_t = tempo_colocada;
                    _alvo.livre  = false;
                } else {
                    descuidados++;
                    mente -= pen_descuidado;
                    add_feedback(_alvo.x, _alvo.y - 40, "Torto!", c_orange);
                    _nd.x = _nd.hx;
                    _nd.y = _nd.hy;
                }
            } else {
                _nd.x = _nd.hx;                         // soltou longe: volta para o quadro
                _nd.y = _nd.hy;
            }
            arrastando = undefined;
            hover_slot = -1;
        }
    }

    // --- Atualizar anotações (colocadas seguem a linha; as do quadro expiram) ---
    for (var m = array_length(notas) - 1; m >= 0; m--) {
        var _nn = notas[m];
        if (_nn.estado == 2) {
            var _slp = slots[_nn.slot];
            _nn.x = _slp.x;
            _nn.y = _slp.y;
            _nn.placed_t -= _dt;
            if (_nn.placed_t <= 0) {
                _slp.livre = true;
                array_delete(notas, m, 1);
            }
        } else {
            var _sendo_arrastada = (!is_undefined(arrastando) && _nn == arrastando);
            if (!_sendo_arrastada) {
                _nn.vida -= _dt;
                if (_nn.vida <= 0) {
                    expirados++;
                    mente -= pen_expirada;
                    add_feedback(_nn.hx, _nn.hy - 30, "Perdeu a anotação", c_red);
                    array_delete(notas, m, 1);
                }
            }
        }
    }

    // --- Textos flutuantes ---
    for (var f = array_length(feedbacks) - 1; f >= 0; f--) {
        var _fb = feedbacks[f];
        _fb.t -= _dt * 1.2;
        _fb.y -= 30 * _dt;
        if (_fb.t <= 0) array_delete(feedbacks, f, 1);
    }

    // --- Novas anotações ---
    spawn_timer -= _dt;
    if (spawn_timer <= 0) {
        cria_nota();
        spawn_timer = random_range(spawn_min, spawn_max) / (1 + dia * 0.12);
    }

    mente = clamp(mente, 0, 100);

    // --- Fim ---
    if (mente <= 0) {
        resultado = "perdeu";
        fim_texto = "Você perdeu o fio da aula.";
        estado = "fim";
        fim_timer = duracao_resultado;
        aplica_resultado();
    } else if (tempo <= 0) {
        var _aprov = (perfeitos + oks) / max(1, total);
        if (_aprov >= aproveit_otimo) {
            resultado = "otimo";
            fim_texto = "Suas anotações estão em ordem.";
        } else if (_aprov >= aproveit_medio) {
            resultado = "medio";
            fim_texto = "Dá para estudar com isso... talvez.";
        } else {
            resultado = "ruim";
            fim_texto = "As anotações viraram rabiscos.";
        }
        estado = "fim";
        fim_timer = duracao_resultado;
        aplica_resultado();
    }

} else if (estado == "fim") {
	global.mng_d1_completed = true;
    // Tela de resultado com fade-out nos últimos segundos
    fim_timer -= _dt;
    fade_alpha = clamp(fim_timer / fade_duracao, 0, 1);
    if (fim_timer <= 0) {
        estado  = "fechado";     // garante que nada mais é desenhado
        visible = false;
        instance_destroy();
    }
}
