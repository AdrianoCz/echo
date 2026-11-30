// obj_minigame_corredor - Evento DRAW GUI
if (estado == "fechado") exit;

// A cena é desenhada numa surface (permite fade-out e tremor de tela)
if (!surface_exists(surf)) surf = surface_create(gui_w, gui_h);

surface_set_target(surf);
draw_clear_alpha(c_black, 1);
gpu_set_colorwriteenable(true, true, true, false);   // mantém a surface 100% opaca

var _dis = clamp(erros / max_erros, 0, 1);

// 1) Corredor
desenhar_corredor();

// 2) Sombras (as pistas) e portas
for (var i1 = 0; i1 < array_length(doors); i1++) desenha_sombra(doors[i1]);
for (var i2 = 0; i2 < array_length(doors); i2++) desenha_porta(doors[i2]);

// 3) Amélie
    if (usar_sprite_amelie) {
         draw_sprite_ext(spr_idle_up, round(frame), player_x, player_y,4,4, false, c_white, 1);
    } else {
    draw_set_color(make_color_rgb(235, 205, 215));
    draw_circle(player_x, player_y, 18, false);
    draw_set_color(c_black);
    draw_circle(player_x, player_y, 18, true);
}
if (estado == "corredor" && !is_undefined(perto)) {
    draw_set_color(c_white);
    draw_set_halign(fa_center);
    draw_text(player_x, player_y - 38, "[E] abrir");
    draw_set_halign(fa_left);
}

// 4) Escuridão que cresce com os erros e luzes que falham
var _esc = 0.1 + _dis * 0.35;
if (random(1) < _dis * 0.05) _esc = 0.55;
draw_set_alpha(_esc);
draw_set_color(c_black);
draw_rectangle(0, 0, gui_w, gui_h, false);
draw_set_alpha(1);

// 5) Textos flutuantes
draw_set_halign(fa_center);
draw_set_valign(fa_middle);
for (var i3 = 0; i3 < array_length(feedbacks); i3++) {
    var _fb = feedbacks[i3];
    draw_set_alpha(clamp(_fb.t, 0, 1));
    draw_set_color(c_black);
    draw_text(_fb.x + 1, _fb.y + 1, _fb.texto);
    draw_set_color(_fb.cor);
    draw_text(_fb.x, _fb.y, _fb.texto);
}
draw_set_alpha(1);
draw_set_halign(fa_left);
draw_set_valign(fa_top);

// 6) HUD
draw_set_color(c_white);
draw_text(30, 20, "Tempo: " + string(ceil(max(0, tempo))) + "s");
draw_set_halign(fa_center);
draw_text(gui_w * 0.5, 20, "Portas: " + string(etapa) + " / " + string(etapas_meta));
draw_set_halign(fa_right);
draw_text(gui_w - 30, 20, "Erros: " + string(erros) + " / " + string(max_erros));
draw_set_halign(fa_center);

// Barra do tempo limite para achar a porta correta
var _bx = 383, _by = 50, _bw = 600, _bh = 16;
var _f  = clamp(tempo_rodada / tempo_rodada_max, 0, 1);
var _pisca = (_f < 0.25 && dsin(current_time * 0.8) > 0);   // pisca quando está acabando
draw_set_color(c_black);
draw_set_alpha(0.6);
draw_rectangle(_bx - 3, _by - 3, _bx + _bw + 3, _by + _bh + 3, false);
draw_set_alpha(1);
draw_set_color(_pisca ? c_white : merge_color(c_red, c_lime, _f));
draw_rectangle(_bx, _by, _bx + _bw * _f, _by + _bh, false);
draw_set_color(c_white);
draw_rectangle(_bx, _by, _bx + _bw, _by + _bh, true);
draw_text(gui_w * 0.5, _by + _bh + 6, "ACHE A PORTA CORRETA: " + string(ceil(max(0, tempo_rodada))) + "s");

draw_text(gui_w * 0.5, 728, "Mover: WASD / setas   |   Abrir: E, espaço ou clique   |   Observe as sombras no chão");
draw_set_halign(fa_left);

// 7) Transição (tela preta que clareia) e flash
if (transicao > 0) {
    draw_set_alpha(transicao);
    draw_set_color(c_black);
    draw_rectangle(0, 0, gui_w, gui_h, false);
    draw_set_alpha(1);
}
if (flash > 0) {
    draw_set_alpha(flash * 0.5);
    draw_set_color(c_white);
    draw_rectangle(0, 0, gui_w, gui_h, false);
    draw_set_alpha(1);
}

// 8) Tela de resultado
if (estado == "fim") {
    draw_set_alpha(0.7);
    draw_set_color(c_black);
    draw_rectangle(0, 0, gui_w, gui_h, false);
    draw_set_alpha(1);
    draw_set_color(c_white);
    draw_set_halign(fa_center);
    draw_set_valign(fa_middle);
    draw_text(gui_w * 0.5, gui_h * 0.5, fim_texto);
    draw_set_halign(fa_left);
    draw_set_valign(fa_top);
}

draw_set_color(c_white);
draw_set_alpha(1);
gpu_set_colorwriteenable(true, true, true, true);
surface_reset_target();

// Desenha a cena na tela: tremor (leve zoom para não mostrar bordas) e fade-out
if (shake > 0.5) {
    var _sc2 = 1.04;
    var _px  = -gui_w * 0.02 + random_range(-shake, shake);
    var _py  = -gui_h * 0.02 + random_range(-shake, shake);
    if (fade_alpha >= 1) {
        gpu_set_blendenable(false);
        draw_surface_ext(surf, _px, _py, _sc2, _sc2, 0, c_white, 1);
        gpu_set_blendenable(true);
    } else {
        draw_surface_ext(surf, _px, _py, _sc2, _sc2, 0, c_white, fade_alpha);
    }
} else if (fade_alpha >= 1) {
    gpu_set_blendenable(false);
    draw_surface(surf, 0, 0);
    gpu_set_blendenable(true);
} else {
    draw_surface_ext(surf, 0, 0, 1, 1, 0, c_white, fade_alpha);
}
