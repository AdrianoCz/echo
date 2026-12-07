// obj_minigame_anotacoes - Evento CREATE
// Fundo (sprite): 1366 x 768 px
// Caderno (sprite opcional): 700 x 600 px, desenhado em x=600, y=90
// Nota (sprite opcional): 300 x 44 px, com a origem no CENTRO
//
// Como criar:
//   var _m = instance_create_depth(0, 0, -1000, obj_minigame_anotacoes);
//   _m.dia = global.dia;   // opcional (1 a 5)
global.mng_d1_completed = false

dot_cycle_counter = 0;
dot = 1

if (!variable_instance_exists(id, "dia")) dia = 1;

gui_w = 1366;
gui_h = 768;
gui_w_orig = display_get_gui_width();    // guardados para restaurar ao terminar
gui_h_orig = display_get_gui_height();
display_set_gui_size(gui_w, gui_h);

// --- Ajustes rápidos (mexa aqui para balancear) --------------
duracao           = 50;    // segundos de explicação do professor
duracao_resultado = 3;     // segundos da tela de resultado antes de fechar
fade_duracao      = 1;     // segundos de fade-out no final da tela de resultado

mente_inicial = 75;        // 0 a 100: quão estável a mente de Amélie começa
// Se a sua sanidade global tiver outro nome, troque "sanidade" abaixo:
if (variable_global_exists("sanidade")) mente_inicial = global.sanidade;

drenagem       = 0.5 + dia * 0.1 * dot;   // a mente piora sozinha (por segundo)
bonus_perfeito = 1.5;                 // mente ganha ao alinhar perfeitamente
bonus_ok       = 0.5;               // mente ganha ao alinhar "mais ou menos"
pen_descuidado = 5;                 // mente perdida ao soltar torto demais
pen_expirada   = 10;                 // mente perdida ao deixar uma anotação sumir
pen_interrupcao = 5;                // mente perdida ao ignorar o garoto

tol_perfeito = 15;    // distância (px) para contar como perfeito
tol_ok       = 40;		// distância (px) para contar como ok
tol_solta    = 70;   // acima disso a nota só volta para o quadro, sem punição

vida_nota       = max(6, 12 - dia * 0.8);   // segundos até o professor apagar a anotação
tempo_colocada  = 2.5;                      // segundos que a nota fica no caderno
spawn_min       = 1.4;                      // intervalo entre anotações (segundos)
spawn_max       = 2.4;

// Variação de sanidade (change_sanity) conforme o desempenho
aproveit_otimo   = 0.7;    // % de anotações alinhadas para o resultado ótimo
aproveit_medio   = 0.5;
sanidade_otimo   = 20;
sanidade_medio   = 0;
sanidade_ruim    = -20;
sanidade_perdeu  = -20;    // a mente chegou a 0 antes do fim da aula

// --- Áudio: som abafado conforme a mente piora --------------
// Requer GameMaker 2022.8 ou mais novo. Se der erro em "AudioEffectType",
// ponha false aqui e apague as linhas marcadas com [AUDIO].
usar_filtro_audio = true;
fx_lpf = undefined;
if (usar_filtro_audio) {                                   // [AUDIO]
    fx_lpf = audio_effect_create(AudioEffectType.LPF2);    // [AUDIO]
    fx_lpf.cutoff = 20000;                                 // [AUDIO]
    fx_lpf.q = 1;                                          // [AUDIO]
    audio_bus_main.effects[0] = fx_lpf;                    // [AUDIO]
}                                                          // [AUDIO]
// Zumbido opcional (descomente e use o seu som):
// zumbido = audio_play_sound(snd_zumbido, 10, true);
// audio_sound_gain(zumbido, 0, 0);

// --- Quadro (esquerda): onde as anotações aparecem -----------
lanes_n = 6;
lane_x  = 260;
lane_y0 = 200;
lane_dy = 85;
nota_w  = 300;
nota_h  = 44;

// --- Caderno (direita): linhas onde alinhar as anotações -----
cad_x = 600;  cad_y = 83.333;  cad_w = 700;  cad_h = 600;
slots = [];
for (var i = 0; i < 5; i++) {
    array_push(slots, {
        bx: 950,  by: 190 + i * 90,     // posição base
        x:  950,  y:  190 + i * 90,     // posição atual (oscila)
        fase: random(360),
        livre: true
    });
}

frases = [
    "Teorema do valor médio", "Limites laterais", "Derivada da composta",
    "Integral por partes", "Séries convergentes", "Matriz inversa",
    "Autovalores", "Regra da cadeia", "Domínio e imagem",
    "Prova por indução", "Fórmula de Taylor", "Continuidade"
];

// --- Estado --------------------------------------------------
estado       = "jogando";    // "jogando" -> "fim" -> "fechado"
resultado    = "";
fim_texto    = "";
fim_timer    = 0;
fade_alpha   = 1;
tempo        = duracao;
tempo_total  = 0;
mente        = clamp(mente_inicial, 0, 100);
palidez      = 1 - mente / 100;    // 0 = normal, 1 = tudo pálido e abafado

notas        = [];
arrastando   = undefined;
hover_slot   = -1;
hover_d      = 99999;
spawn_timer  = 1;
feedbacks    = [];

total = 0;  perfeitos = 0;  oks = 0;  descuidados = 0;  expirados = 0;
sanidade_aplicada = false;

// Interrupção do garoto inconveniente
interr_ativa = false;
interr_timer = random_range(9, 14);
interr_dur   = 6;
interr_resta = 0;
interr_box   = { x1: 700, y1: 230, x2: 1200, y2: 340 };

surf = -1;                      // surface onde a cena é desenhada (para o fade-out)
usar_sprite_fundo   = true;    // troque para true quando tiver o sprite de fundo
usar_sprite_caderno = true;
usar_sprite_nota    = true;

// --- Fundo placeholder (substituir por sprite depois) -------
desenhar_fundo = function() {
    if (usar_sprite_fundo) {
        draw_sprite(quadro, 0, 0, 0);   // 1366 x 768
        return;
    }
    draw_set_alpha(1);
    // Parede e chão
    draw_set_color(make_color_rgb(165, 150, 125));
    draw_rectangle(0, 0, gui_w, gui_h, false);
    draw_set_color(make_color_rgb(80, 66, 54));
    draw_rectangle(0, 700, gui_w, gui_h, false);
    // Quadro (esquerda)
    draw_set_color(make_color_rgb(32, 62, 50));
    draw_rectangle(40, 90, 480, 670, false);
    draw_set_color(make_color_rgb(120, 90, 60));
    draw_rectangle(40, 90, 480, 670, true);
    // Mesa (direita)
    draw_set_color(make_color_rgb(110, 82, 58));
    draw_rectangle(560, 60, 1340, 720, false);
    // Textos
    draw_set_color(c_white);
    draw_set_halign(fa_center);
    draw_set_valign(fa_middle);
    draw_text(260, 112, "QUADRO");
    draw_text(260, 712, "[ PLACEHOLDER - fundo 1366x768 ]");
    draw_set_halign(fa_left);
    draw_set_valign(fa_top);
};

// --- Desenha uma anotação (placeholder, ou sprite se ativado) ---
desenha_nota = function(_n, _destaque) {
    var _x1 = _n.x - nota_w * 0.5;
    var _y1 = _n.y - nota_h * 0.5;
    var _x2 = _n.x + nota_w * 0.5;
    var _y2 = _n.y + nota_h * 0.5;

    if (usar_sprite_nota) {
       draw_sprite(nota, 0, _n.x, _n.y);   // 300 x 44, origem no centro
    } else {
        if (_n.estado == 2)    draw_set_color(make_color_rgb(190, 235, 190));
        else if (_destaque)    draw_set_color(make_color_rgb(255, 252, 175));
        else                   draw_set_color(make_color_rgb(250, 240, 150));
        draw_rectangle(_x1, _y1, _x2, _y2, false);
        draw_set_color(c_black);
        draw_rectangle(_x1, _y1, _x2, _y2, true);
    }

    draw_set_color(c_black);
    draw_set_halign(fa_center);
    draw_set_valign(fa_middle);
    draw_text(_n.x, _n.y - 2, _n.texto);
    draw_set_halign(fa_left);
    draw_set_valign(fa_top);

    // barra de tempo até o professor apagar a anotação
    if (_n.estado == 0) {
        var _f = clamp(_n.vida / vida_nota, 0, 1);
        draw_set_color(merge_color(c_red, c_lime, _f));
        draw_rectangle(_x1, _y2 - 5, _x1 + nota_w * _f, _y2, false);
    }
};

// --- Cria uma nova anotação numa linha livre do quadro ------
cria_nota = function() {
    var _livres = [];
    for (var li = 0; li < lanes_n; li++) {
        var _ocupada = false;
        for (var k = 0; k < array_length(notas); k++) {
            if (notas[k].lane == li && notas[k].estado == 0) { _ocupada = true; break; }
        }
        if (!_ocupada) array_push(_livres, li);
    }
    if (array_length(_livres) == 0) return;

    var _lane = _livres[irandom(array_length(_livres) - 1)];
    array_push(notas, {
        x: lane_x,  y: lane_y0 + _lane * lane_dy,
        hx: lane_x, hy: lane_y0 + _lane * lane_dy,      // posição "de casa" no quadro
        lane: _lane,
        texto: frases[irandom(array_length(frases) - 1)],
        vida: vida_nota,
        estado: 0,          // 0 = no quadro, 2 = colocada no caderno
        slot: -1,
        placed_t: 0
    });
    total++;
};

// --- Textos flutuantes de feedback --------------------------
add_feedback = function(_x, _y, _txt, _cor) {
    array_push(feedbacks, { x: _x, y: _y, texto: _txt, cor: _cor, t: 1 });
};

// --- Resultado -> sanidade (aplicado uma única vez) ----------
aplica_resultado = function() {
    if (sanidade_aplicada) return;
    sanidade_aplicada = true;

    var _delta;
    switch (resultado) {
        case "otimo":  _delta = sanidade_otimo;  break;
        case "medio":  _delta = sanidade_medio;  break;
        case "ruim":   _delta = sanidade_ruim;   break;
        default:       _delta = sanidade_perdeu; break;
    }
    change_sanity(_delta);
};
