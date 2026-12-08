// obj_minigame_corredor - Evento CREATE  (Labirinto da Percepção)
// Fundo do corredor (sprite opcional): 1366 x 768 px
//   parede de portas: y 90 a 260 | piso: y 260 a 640
// Porta (sprite opcional): 110 x 150 px, origem na BASE-CENTRO
// Amélie (sprite opcional): desenhada em player_x, player_y
//
// Como criar:
//   var _m = instance_create_depth(0, 0, -1000, obj_minigame_corredor);
//   _m.dia = global.dia;   // opcional (1 a 5)
stop_player();
layer_clear_fx("efeito")
target_room = room_corredor_final_d4
target_entrance = entrance_corredor_final_d4;

frame = 0;

if (!variable_instance_exists(id, "dia")) dia = 1;

gui_w = 1366;
gui_h = 768;
gui_w_orig = display_get_gui_width();    // guardados para restaurar ao terminar
gui_h_orig = display_get_gui_height();
display_set_gui_size(gui_w, gui_h);

// --- Ajustes rápidos (mexa aqui para balancear) --------------
duracao_corredor  = 75;    // tempo total (s) para atravessar o corredor
tempo_rodada_max  = 5;   // tempo limite (s) para achar a porta correta de cada rodada
etapas_meta       = 4;     // portas verdadeiras necessárias (cada erro soma +1)
max_erros         = 4;     // erros (ilusão aberta ou tempo da rodada esgotado) até se perder
troca_intervalo   = 2;   // segundos entre trocas de lugar das portas
vel_porta         = 900;   // velocidade (px/s) das portas ao trocar de lugar
vel_player        = 360;   // velocidade de Amélie (px/s)
visibilidade      = max(0.55, 1 - (dia - 1) * 0.1);   // 1 = falhas bem visíveis, menor = mais sutis
duracao_resultado = 3;     // segundos da tela de resultado antes de fechar
fade_duracao      = 1;     // fade-out no final da tela de resultado

// Variação de sanidade (change_sanity) conforme o desempenho
sanidade_0_erros = 5;
sanidade_1_erro  = 0;
sanidade_2_erros = 0;
sanidade_3_erros = -25;
sanidade_falha   = -25;    // se se perdeu no corredor (tempo total esgotado ou erros demais)

// --- Geometria do corredor (vista de cima) -------------------
wall_top     = 90;
floor_top    = 260;     // base das portas e início das sombras
floor_bottom = 640;
door_w       = 110;
door_h       = 150;
sombra_len   = 70;      // altura da sombra no piso
slots_x = [200, 440, 683, 926, 1166];   // posições possíveis das portas na parede
slots_n = 5;
n_portas = 4;           // portas visíveis ao mesmo tempo (1 é real)

// --- Estado --------------------------------------------------
estado       = "corredor";   // "corredor" -> "fim" -> "fechado"
tempo        = duracao_corredor;
tempo_rodada = tempo_rodada_max;
tempo_total  = 0;
etapa        = 0;
erros        = 0;
ruido        = 0;            // tremor do cansaço nas sombras (cresce com os erros)
resultado    = "";
fim_texto    = "";
fim_timer    = 0;
sanidade_aplicada = false;

player_x = 120;  player_y = 450;
perto    = undefined;       // porta ao alcance de Amélie

doors       = [];
troca_timer = troca_intervalo;
scroll_v    = 0;            // rolagem do piso (efeito de corredor infinito)
scroll_alvo = 0;

shake      = 0;
flash      = 0;
transicao  = 0;             // 1 = tela preta, vai a 0
fade_alpha = 1;
feedbacks  = [];

surf = -1;                      // surface onde a cena é desenhada (fade-out e tremor)
usar_sprite_fundo  = true;     // troque para true quando tiver o sprite do corredor
usar_sprite_porta  = true;
usar_sprite_amelie = true;

// --- Textos flutuantes de feedback --------------------------
add_feedback = function(_x, _y, _txt, _cor) {
    array_push(feedbacks, { x: _x, y: _y, texto: _txt, cor: _cor, t: 1.5 });
};

// --- Nova rodada: 4 portas, só uma é real --------------------
nova_rodada = function() {
    doors = [];
    var _livres = [0, 1, 2, 3, 4];
    var _real = irandom(n_portas - 1);
    for (var i = 0; i < n_portas; i++) {
        var _idx  = irandom(array_length(_livres) - 1);
        var _slot = _livres[_idx];
        array_delete(_livres, _idx, 1);
        array_push(doors, {
            slot: _slot,
            x: slots_x[_slot],
            real: (i == _real),
            falha: (i == _real) ? -1 : irandom(3),   // tipo de falha na sombra (só nas ilusões)
            faixa: irandom(6),
            fase: random(360)
        });
    }
    player_x = 120;           // o corredor "recomeça": sensação de corredor infinito
    player_y = 450;
    scroll_alvo += 500;
    transicao = 1;
    troca_timer = troca_intervalo;
    tempo_rodada = tempo_rodada_max;    // reinicia o tempo limite da porta correta
};

// --- Sombra da porta: aqui ficam as pistas ------------------
// Luz vinda da direita => a sombra de uma porta REAL cai sempre para a esquerda,
// estável e inteira. As ilusões têm uma falha:
//   0 = sombra inclinada para o lado errado
//   1 = sombra que pisca
//   2 = uma faixa da sombra some
//   3 = sombra curta demais
desenha_sombra = function(_d) {
    var _y0 = floor_top;
    var _len = sombra_len;
    var _sk = -40;
    var _alpha = 0.4;
    var _faixa_fraca = -1;

    if (!_d.real) {
        switch (_d.falha) {
            case 0: _sk = lerp(-40, 40, visibilidade); break;
            case 1:
                if (dsin(tempo_total * 700 + _d.fase) > 0.75) _alpha *= lerp(1, 0.1, visibilidade);
                break;
            case 2: _faixa_fraca = _d.faixa; break;
            case 3: _len = lerp(sombra_len, sombra_len * 0.4, visibilidade); break;
        }
    }
    _sk += random_range(-1, 1) * ruido;     // cansaço: tudo treme um pouco

    var _bandas = 7;
    draw_set_color(c_black);
    for (var b = 0; b < _bandas; b++) {
        var _t0 = b / _bandas;
        var _t1 = (b + 1) / _bandas;
        var _a = _alpha;
        if (b == _faixa_fraca) _a *= lerp(1, 0, visibilidade);
        draw_set_alpha(_a);
        draw_primitive_begin(pr_trianglestrip);
        draw_vertex(_d.x - door_w * 0.5 + _sk * _t0, _y0 + _len * _t0);
        draw_vertex(_d.x + door_w * 0.5 + _sk * _t0, _y0 + _len * _t0);
        draw_vertex(_d.x - door_w * 0.5 + _sk * _t1, _y0 + _len * _t1);
        draw_vertex(_d.x + door_w * 0.5 + _sk * _t1, _y0 + _len * _t1);
        draw_primitive_end();
    }
    draw_set_alpha(1);
};

// --- Porta (placeholder, ou sprite se ativado) ---------------
desenha_porta = function(_d) {
    if (usar_sprite_porta) {
        draw_sprite(spr_porta_corredor, 0, _d.x, floor_top);   // 110 x 150, origem base-centro
        return;
    }
    var _x1 = _d.x - door_w * 0.5, _x2 = _d.x + door_w * 0.5;
    var _y1 = floor_top - door_h,  _y2 = floor_top;
    draw_set_color(make_color_rgb(105, 75, 52));
    draw_rectangle(_x1, _y1, _x2, _y2, false);
    draw_set_color(make_color_rgb(85, 58, 40));
    draw_rectangle(_x1 + 12, _y1 + 14, _x2 - 12, _y1 + 68, false);
    draw_rectangle(_x1 + 12, _y1 + 80, _x2 - 12, _y2 - 12, false);
    draw_set_color(make_color_rgb(215, 190, 90));
    draw_circle(_x2 - 14, _y1 + door_h * 0.55, 5, false);
    draw_set_color(c_black);
    draw_rectangle(_x1, _y1, _x2, _y2, true);
};

// --- Fundo do corredor (placeholder; sprite se ativado) ------
desenhar_corredor = function() {
    if (usar_sprite_fundo) {
        draw_sprite(spr_bg_corredor, 0, 0, 0);   // 1366 x 768
        return;
    }
    var _dis = clamp(erros / max_erros, 0, 1);

    draw_set_alpha(1);
    draw_set_color(make_color_rgb(18, 18, 24));
    draw_rectangle(0, 0, gui_w, gui_h, false);
    // parede das portas
    draw_set_color(make_color_rgb(122, 126, 138));
    draw_rectangle(0, wall_top, gui_w, floor_top, false);
    // piso
    draw_set_color(make_color_rgb(172, 170, 160));
    draw_rectangle(0, floor_top, gui_w, floor_bottom, false);
    // parede de baixo
    draw_set_color(make_color_rgb(95, 100, 112));
    draw_rectangle(0, floor_bottom, gui_w, 700, false);

    // azulejos do piso: o espaçamento "respira" e piora com os erros
    var _sp  = 90 + 14 * dsin(tempo_total * 45) * (0.3 + _dis);
    var _off = scroll_v % _sp;
    draw_set_color(make_color_rgb(140, 138, 130));
    for (var tx = -_off; tx <= gui_w; tx += _sp) draw_line(tx, floor_top, tx, floor_bottom);
    draw_line(0, (floor_top + floor_bottom) * 0.5, gui_w, (floor_top + floor_bottom) * 0.5);

    // poças de luz que passam: o corredor parece não ter fim
    var _spl  = 320;
    var _offl = scroll_v % _spl;
    draw_set_color(c_white);
    for (var lx = -_offl + 160; lx <= gui_w + 200; lx += _spl) {
        var _fa = 0.14;
        if (random(1) < _dis * 0.15) _fa = 0.03;    // as luzes falham
        draw_set_alpha(_fa);
        draw_ellipse(lx - 130, floor_top + 40, lx + 130, floor_bottom - 40, false);
    }
    draw_set_alpha(1);

    draw_set_color(c_white);
    draw_set_halign(fa_center);
    draw_text(gui_w * 0.5, 672, "[ PLACEHOLDER - fundo 1366x768 ]");
    draw_set_halign(fa_left);
};

// --- Fim do minigame: aplica a sanidade e mostra o resultado ---
termina_corredor = function(_ok) {
    if (_ok) {
        switch (erros) {
            case 0:  resultado = "perfeito"; fim_texto = "Você atravessou o corredor sem se perder."; break;
            case 1:  resultado = "bom";      fim_texto = "Você chegou à sala, mas hesitou no caminho."; break;
            case 2:  resultado = "ruim";     fim_texto = "Você chegou à sala. O corredor ainda gira na sua cabeça."; break;
            default: resultado = "pessimo";  fim_texto = "Você chegou à sala, exausta. Não sabe como."; break;
        }
    } else {
        resultado = "perdido";
        fim_texto = "O corredor não termina. Você se perdeu nele.";
    }

    if (!sanidade_aplicada) {
        sanidade_aplicada = true;
        var _delta;
        switch (resultado) {
            case "perfeito": _delta = sanidade_0_erros; break;
            case "bom":      _delta = sanidade_1_erro;  break;
            case "ruim":     _delta = sanidade_2_erros; break;
            case "pessimo":  _delta = sanidade_3_erros; break;
            default:         _delta = sanidade_falha;   break;
        }
        change_sanity(_delta);
    }

    estado    = "fim";
    fim_timer = duracao_resultado;
    flash     = 1;
};

// --- Registra um erro: o corredor se alonga ------------------
// Retorna true se o minigame continua, false se Amélie se perdeu de vez.
registra_erro = function(_x, _txt) {
    erros++;
    etapas_meta++;
    flash = 1;
    shake = 10;
    add_feedback(_x, floor_top - 20, _txt, c_red);
    if (erros >= max_erros) {
        termina_corredor(false);
        return false;
    }
    return true;
};

// --- Abrir uma porta ----------------------------------------
abre_porta = function(_d) {
    if (_d.real) {
        etapa++;
        add_feedback(_d.x, floor_top - 20, "Era real.", c_lime);
        if (etapa >= etapas_meta) { termina_corredor(true); return; }
        nova_rodada();
    } else {
        if (registra_erro(_d.x, "Ilusão! O corredor se alongou.")) nova_rodada();
    }
};

nova_rodada();
