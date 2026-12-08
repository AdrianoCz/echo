// obj_minigame_enfrentamento - Evento CREATE  (O Enfrentamento das Barreiras)
// O CONTEÚDO (fragmentos, ligações, textos, sanidade) fica em scr_enfrentamento_dados.
//
// Fundo (sprite opcional): 1366 x 768 px
// Nó do muro (sprite opcional): 250 x 76 px, origem no CENTRO
//   3 subimagens: 0 = normal, 1 = destacado, 2 = conectado
//
// Como criar:
//   instance_create_depth(0, 0, -1000, obj_minigame_enfrentamento);
stop_player();



gui_w = 1366;
gui_h = 768;
gui_w_orig = display_get_gui_width();    // guardados para restaurar ao terminar
gui_h_orig = display_get_gui_height();
display_set_gui_size(gui_w, gui_h);

// --- Conteúdo -----------------------------------------------
dados = enfrentamento_dados();
cfg   = dados.config;
fade_duracao = 1;           // segundos de fade-out no final
intensidade_efeito = 0.5;   // força da distorção visual: 1 = máxima, 0.5 = metade, 0 = sem efeito

// --- Layout --------------------------------------------------
no_w = 250;  no_h = 76;
legenda_x1 = 100;  legenda_y1 = 650;  legenda_x2 = 1266;  legenda_y2 = 745;

usar_sprite_fundo = false;  // troque para true quando tiver o sprite de fundo
usar_sprite_no    = true;  // troque para true quando tiver o sprite dos nós

// --- Auxiliar: lê um campo opcional de um struct ------------
campo = function(_s, _nome, _padrao) {
    return variable_struct_exists(_s, _nome) ? variable_struct_get(_s, _nome) : _padrao;
};

// --- Nós (fragmentos) ---------------------------------------
nos = [];
var _mapa = {};
for (var i = 0; i < array_length(dados.fragmentos); i++) {
    var _f = dados.fragmentos[i];
    if (variable_struct_exists(_mapa, _f.id)) {
        show_debug_message("[Enfrentamento] O id '" + string(_f.id) + "' aparece mais de uma vez nos fragmentos.");
    }
    array_push(nos, {
        id: _f.id,
        texto: _f.texto,
        tipo: campo(_f, "tipo", "memoria"),
        x: _f.x,  y: _f.y,          // posição base (usada no clique)
        px: _f.x, py: _f.y,         // posição desenhada (com a distorção)
        fase: random(360),
        conectado: false
    });
    variable_struct_set(_mapa, _f.id, i);
}

// --- Ligações corretas --------------------------------------
ligacoes = [];
for (var k = 0; k < array_length(dados.ligacoes); k++) {
    var _l  = dados.ligacoes[k];
    var _ok = true;
    if (!variable_struct_exists(_mapa, _l.a)) {
        show_debug_message("[Enfrentamento] Ligação " + string(k + 1) + ": o fragmento '" + string(_l.a) + "' não existe.");
        _ok = false;
    }
    if (!variable_struct_exists(_mapa, _l.b)) {
        show_debug_message("[Enfrentamento] Ligação " + string(k + 1) + ": o fragmento '" + string(_l.b) + "' não existe.");
        _ok = false;
    }
    if (_ok) {
        array_push(ligacoes, {
            pos: k + 1,                                      // posição na lista (usada em "requer")
            ai: variable_struct_get(_mapa, _l.a),
            bi: variable_struct_get(_mapa, _l.b),
            revelacao: campo(_l, "revelacao", ""),
            dica: campo(_l, "dica", ""),
            requer: campo(_l, "requer", 0),
            feito: false
        });
    }
}
total = array_length(ligacoes);
feitos = 0;

// --- Estado --------------------------------------------------
estado      = "jogando";     // "jogando" -> "linhas" -> "fim" -> "fechado"
desfecho    = "";            // "revelacao" (venceu) ou "recuo" (falhou)
tempo_total = 0;
erros       = 0;
dicas_usadas = 0;
sanidade_aplicada = false;

hover  = -1;                 // nó sob o mouse
origem = -1;                 // nó de onde o jogador começou a arrastar

distorcao_alvo = (total > 0) ? 1 : 0;   // 1 = tudo distorcido, 0 = limpo
distorcao_vis  = distorcao_alvo;        // valor suavizado
bump = 0;                               // pico de distorção ao errar
flash = 0;
flash_cor = c_white;

legenda_txt   = dados.instrucao;
legenda_chars = 0;

linhas_erradas = [];         // linhas vermelhas que somem
destaque_t = 0;  destaque_a = -1;  destaque_b = -1;

linhas = [];  linha_i = 0;  linha_chars = 0;  linha_t = 0;
fim_timer = 0;
fade_alpha = 1;
surf = -1;

// --- Funções -------------------------------------------------
fala = function(_txt) {
    legenda_txt = _txt;
    legenda_chars = 0;
};

procura_no_em = function(_mx, _my) {
    for (var i = array_length(nos) - 1; i >= 0; i--) {
        var _n = nos[i];
        if (point_in_rectangle(_mx, _my, _n.x - no_w * 0.5, _n.y - no_h * 0.5,
                                         _n.x + no_w * 0.5, _n.y + no_h * 0.5)) return i;
    }
    return -1;
};

acha_ligacao = function(_i, _j) {
    for (var k = 0; k < array_length(ligacoes); k++) {
        var _l = ligacoes[k];
        if ((_l.ai == _i && _l.bi == _j) || (_l.ai == _j && _l.bi == _i)) return k;
    }
    return -1;
};

// A ligação de posição _pos (1, 2, 3...) já foi feita? (0 ou inexistente = sim)
ligacao_feita_pos = function(_pos) {
    if (_pos <= 0) return true;
    for (var k = 0; k < array_length(ligacoes); k++) {
        if (ligacoes[k].pos == _pos) return ligacoes[k].feito;
    }
    return true;
};

aplica_sanidade = function(_ok) {
    if (sanidade_aplicada) return;
    sanidade_aplicada = true;

    var _delta;
    if (!_ok) {
        _delta = cfg.sanidade_falha;
    } else {
        var _pontos = erros + dicas_usadas * 0.5;
        var _faixas = cfg.faixas_sanidade;
        _delta = _faixas[array_length(_faixas) - 1].valor;
        for (var i = 0; i < array_length(_faixas); i++) {
            if (_pontos <= _faixas[i].ate_erros) { _delta = _faixas[i].valor; break; }
        }
    }
    change_sanity(_delta);
};

// Inicia a sequência de telas de texto (final bom ou recuo)
comeca_linhas = function(_arr, _desfecho) {
    desfecho = _desfecho;
    origem = -1;
    distorcao_alvo = (_desfecho == "revelacao") ? 0 : 1;
    if (array_length(_arr) == 0) {
        estado = "fim";
        fim_timer = cfg.duracao_fim;
        return;
    }
    estado = "linhas";
    linhas = _arr;
    linha_i = 0;
    linha_chars = 0;
    linha_t = 0;
};

proxima_linha = function() {
    linha_i++;
    if (linha_i >= array_length(linhas)) {
        estado = "fim";
        fim_timer = cfg.duracao_fim;
    } else {
        linha_chars = 0;
        linha_t = 0;
    }
};

// Tentativa de ligar o nó _i ao nó _j
tentativa = function(_i, _j) {
    var _k = acha_ligacao(_i, _j);

    if (_k == -1) {                                   // ERRO
        erros++;
        bump = 0.25;
        flash = 1;  flash_cor = c_red;
        array_push(linhas_erradas, { a: _i, b: _j, t: 0.8 });
        var _msgs = dados.msg_erro;
        fala(_msgs[irandom(array_length(_msgs) - 1)]);
        if (erros >= cfg.max_erros) {
            aplica_sanidade(false);
            comeca_linhas(dados.falha_linhas, "recuo");
        }
        return;
    }

    var _l = ligacoes[_k];
    if (_l.feito) { fala(dados.msg_repetido); return; }
    if (!ligacao_feita_pos(_l.requer)) { fala(dados.msg_cedo); return; }

    // ACERTO: uma camada da distorção se desfaz
    _l.feito = true;
    nos[_l.ai].conectado = true;
    nos[_l.bi].conectado = true;
    feitos++;
    flash = 1;  flash_cor = c_lime;
    distorcao_alvo = (total - feitos) / total;
    fala(_l.revelacao);

    if (feitos >= total) {
        aplica_sanidade(true);
        comeca_linhas(dados.final_linhas, "revelacao");
    }
};

// Dica (tecla H)
usa_dica = function() {
    if (dicas_usadas >= cfg.max_dicas) { fala(dados.msg_sem_dicas); return; }
    for (var k = 0; k < array_length(ligacoes); k++) {
        var _l = ligacoes[k];
        if (!_l.feito && ligacao_feita_pos(_l.requer) && _l.dica != "") {
            dicas_usadas++;
            fala(_l.dica);
            if (cfg.dica_destaca_nos) {
                destaque_a = _l.ai;  destaque_b = _l.bi;  destaque_t = 3;
            }
            return;
        }
    }
};

// --- Nó (placeholder, ou sprite se ativado) ------------------
desenha_no = function(_i) {
    var _n  = nos[_i];
    var _x  = _n.px,  _y = _n.py;
    var _x1 = _x - no_w * 0.5,  _y1 = _y - no_h * 0.5;
    var _x2 = _x + no_w * 0.5,  _y2 = _y + no_h * 0.5;
    var _dest = (destaque_t > 0 && (_i == destaque_a || _i == destaque_b));
    var _sub  = _n.conectado ? 2 : ((_i == hover || _i == origem || _dest) ? 1 : 0);

    if (usar_sprite_no) {
        draw_sprite(botao_d5, _sub, _x, _y);   // 250 x 76, origem no centro
    } else {
        var _cor = (_n.tipo == "dialogo") ? make_color_rgb(130, 95, 55) : make_color_rgb(55, 85, 130);
        if (_sub == 2) _cor = merge_color(_cor, make_color_rgb(60, 140, 90), 0.6);
        if (_sub == 1) _cor = merge_color(_cor, c_white, 0.2);
        draw_set_color(_cor);
        draw_rectangle(_x1, _y1, _x2, _y2, false);
        if (_i == origem || _dest) draw_set_color(c_yellow);
        else if (_n.conectado)     draw_set_color(c_lime);
        else                       draw_set_color(c_white);
        draw_rectangle(_x1, _y1, _x2, _y2, true);
    }

    draw_set_color(c_white);
    draw_set_halign(fa_center);
    draw_set_valign(fa_middle);
    draw_text_ext(_x, _y, _n.texto, 16, no_w - 24);
    draw_set_halign(fa_left);
    draw_set_valign(fa_top);
};

// --- Fundo placeholder: o muro (substituir por sprite) -------
desenhar_fundo = function() {
    if (usar_sprite_fundo) {
        // draw_sprite(spr_bg_enfrentamento, 0, 0, 0);   // 1366 x 768
        return;
    }
    draw_set_alpha(1);
    draw_set_color(make_color_rgb(48, 44, 58));
    draw_rectangle(0, 0, gui_w, gui_h, false);
    draw_set_color(make_color_rgb(32, 29, 40));
    var _linha = 0;
    for (var by = 0; by <= gui_h; by += 40) {
        draw_line(0, by, gui_w, by);
        var _desl = (_linha mod 2 == 0) ? 0 : 60;
        for (var bx = _desl; bx <= gui_w; bx += 120) draw_line(bx, by, bx, by + 40);
        _linha++;
    }
    draw_set_color(c_white);
    draw_set_halign(fa_center);
    draw_text(gui_w * 0.5, 130, "[ PLACEHOLDER - fundo 1366x768 ]");
    draw_set_halign(fa_left);
};
