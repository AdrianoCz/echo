// obj_minigame_enfrentamento - Evento DRAW GUI
if (estado == "fechado") exit;

// A cena é desenhada numa surface: assim a distorção e o fade-out afetam tudo junto
if (!surface_exists(surf)) surf = surface_create(gui_w, gui_h);

var _dist = clamp(distorcao_vis + bump, 0, 1) * intensidade_efeito;

surface_set_target(surf);
draw_clear_alpha(c_black, 1);
gpu_set_colorwriteenable(true, true, true, false);   // mantém a surface 100% opaca

draw_set_font(font_npc_name)
// 1) Fundo
desenhar_fundo();

// 2) Título e HUD
draw_set_color(c_white);
draw_text(30, 20, dados.titulo);
draw_set_halign(fa_center);
draw_text(gui_w * 0.5, 20, "Elos refeitos: " + string(feitos) + " / " + string(total));
draw_set_halign(fa_right);
draw_text(gui_w - 30, 20, "Erros: " + string(erros) + " / " + string(cfg.max_erros));
draw_set_halign(fa_left);
draw_set_color(c_ltgray);
draw_text(30, 46, "[H] dica (" + string(max(0, cfg.max_dicas - dicas_usadas)) + ")   |   Arraste de um nó até outro para ligá-los");

// 3) Ligações já feitas
for (var k = 0; k < array_length(ligacoes); k++) {
    var _l = ligacoes[k];
    if (_l.feito) {
        var _a = nos[_l.ai];
        var _b = nos[_l.bi];
        draw_set_color(make_color_rgb(60, 140, 90));
        draw_line_width(_a.px, _a.py, _b.px, _b.py, 7);
        draw_set_color(c_lime);
        draw_line_width(_a.px, _a.py, _b.px, _b.py, 3);
    }
}

// 4) Ligações erradas (somem em instantes)
for (var e = 0; e < array_length(linhas_erradas); e++) {
    var _le = linhas_erradas[e];
    draw_set_alpha(clamp(_le.t / 0.8, 0, 1));
    draw_set_color(c_red);
    draw_line_width(nos[_le.a].px, nos[_le.a].py, nos[_le.b].px, nos[_le.b].py, 4);
}
draw_set_alpha(1);

// 5) Linha sendo arrastada
if (estado == "jogando" && origem != -1) {
    draw_set_color(c_white);
    draw_line_width(nos[origem].px, nos[origem].py, device_mouse_x_to_gui(0), device_mouse_y_to_gui(0), 3);
}

// 6) Nós
for (var i = 0; i < array_length(nos); i++) desenha_no(i);

// 7) Legenda (instrução, dicas e revelações), com efeito de digitação
draw_set_alpha(0.85);
draw_set_color(c_black);
draw_rectangle(legenda_x1, legenda_y1, legenda_x2, legenda_y2, false);
draw_set_alpha(1);
draw_set_color(c_white);
draw_rectangle(legenda_x1, legenda_y1, legenda_x2, legenda_y2, true);
draw_set_halign(fa_center);
draw_set_valign(fa_middle);
draw_text_ext((legenda_x1 + legenda_x2) * 0.5, (legenda_y1 + legenda_y2) * 0.5,
              string_copy(legenda_txt, 1, floor(legenda_chars)), 22, legenda_x2 - legenda_x1 - 60);
draw_set_halign(fa_left);
draw_set_valign(fa_top);

// 8) Distorção do ambiente: some camada por camada a cada elo correto
draw_set_alpha(_dist * 0.4);
draw_set_color(make_color_rgb(40, 10, 60));
draw_rectangle(0, 0, gui_w, gui_h, false);
repeat (floor(_dist * 14)) {                       // listras de ruído
    var _yy = irandom(gui_h);
    draw_set_alpha(0.15);
    draw_set_color(choose(c_white, c_black));
    draw_rectangle(0, _yy, gui_w, _yy + irandom_range(1, 5), false);
}
draw_set_alpha(1);

// 9) Flash de acerto (verde) ou erro (vermelho)
if (flash > 0) {
    draw_set_alpha(flash * 0.25);
    draw_set_color(flash_cor);
    draw_rectangle(0, 0, gui_w, gui_h, false);
    draw_set_alpha(1);
}

// 10) Telas de texto (final ou recuo)
if (estado == "linhas") {
    draw_set_alpha(0.65);
    draw_set_color(c_black);
    draw_rectangle(0, 0, gui_w, gui_h, false);
    draw_set_alpha(1);
    draw_set_color((desfecho == "revelacao") ? c_white : c_ltgray);
    draw_set_halign(fa_center);
    draw_set_valign(fa_middle);
    draw_text_ext(gui_w * 0.5, gui_h * 0.5, string_copy(linhas[linha_i], 1, floor(linha_chars)), 30, 900);
    draw_set_color(c_gray);
    draw_text(gui_w * 0.5, 700, "[clique ou espaço para continuar]");
    draw_set_halign(fa_left);
    draw_set_valign(fa_top);
}

draw_set_color(c_white);
draw_set_alpha(1);
gpu_set_colorwriteenable(true, true, true, true);
surface_reset_target();

// Desenha a cena na tela: faixas deslocadas (distorção) e fade-out
var _fa  = fade_alpha;
var _amp = 26 * _dist;
if (_fa >= 1) gpu_set_blendenable(false);
draw_set_color(c_black);
draw_set_alpha(_fa);
draw_rectangle(0, 0, gui_w, gui_h, false);        // cobre as bordas expostas pelo deslocamento
draw_set_alpha(1);
if (_amp > 0.5) {
    for (var sy = 0; sy < gui_h; sy += 8) {
        var _ox = dsin(tempo_total * 140 + sy * 2.2) * _amp;
        draw_surface_part_ext(surf, 0, sy, gui_w, 8, _ox, sy, 1, 1, c_white, _fa);
    }
} else {
    draw_surface_ext(surf, 0, 0, 1, 1, 0, c_white, _fa);
}
gpu_set_blendenable(true);
if (_dist > 0.05) {                                // imagem "fantasma"
    draw_surface_ext(surf, dsin(tempo_total * 90) * _amp * 0.6, 0, 1, 1, 0, c_white, 0.18 * _dist * _fa);
}
draw_set_color(c_white);
