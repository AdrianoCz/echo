// obj_minigame_anotacoes - Evento DRAW GUI
if (estado == "fechado") exit;

// A cena é desenhada numa surface para permitir o fade-out do conjunto
if (!surface_exists(surf)) surf = surface_create(gui_w, gui_h);

surface_set_target(surf);
draw_clear_alpha(c_black, 1);
gpu_set_colorwriteenable(true, true, true, false);   // mantém a surface 100% opaca

// 1) Fundo (placeholder ou sprite)
desenhar_fundo();

// 2) Caderno
if (usar_sprite_caderno) {
    // draw_sprite(spr_caderno, 0, cad_x, cad_y);   // 700 x 600
} else {
    draw_set_color(make_color_rgb(238, 232, 212));
    draw_rectangle(cad_x, cad_y, cad_x + cad_w, cad_y + cad_h, false);
    draw_set_color(make_color_rgb(200, 205, 220));
    for (var ly = cad_y + 40; ly < cad_y + cad_h; ly += 30) draw_line(cad_x, ly, cad_x + cad_w, ly);
    draw_set_color(make_color_rgb(210, 120, 120));
    draw_line(cad_x + 60, cad_y, cad_x + 60, cad_y + cad_h);
    draw_set_color(c_black);
    draw_rectangle(cad_x, cad_y, cad_x + cad_w, cad_y + cad_h, true);
}
draw_set_color(c_black);
draw_set_halign(fa_center);
draw_text(cad_x + cad_w * 0.5, cad_y + 8, "CADERNO");
draw_set_halign(fa_left);

// 3) Linhas-alvo do caderno (oscilam com a mente)
for (var si = 0; si < array_length(slots); si++) {
    var _sd = slots[si];
    var _x1 = _sd.x - nota_w * 0.5;
    var _y1 = _sd.y - nota_h * 0.5;
    var _x2 = _sd.x + nota_w * 0.5;
    var _y2 = _sd.y + nota_h * 0.5;

    if (si == hover_slot) {
        if (hover_d <= tol_perfeito)  draw_set_color(c_lime);
        else if (hover_d <= tol_ok)   draw_set_color(c_yellow);
        else                          draw_set_color(c_orange);
        draw_rectangle(_x1 - 2, _y1 - 2, _x2 + 2, _y2 + 2, true);
        draw_rectangle(_x1 - 1, _y1 - 1, _x2 + 1, _y2 + 1, true);
    } else {
        draw_set_color(make_color_rgb(90, 120, 200));
    }
    draw_rectangle(_x1, _y1, _x2, _y2, true);
    draw_line(_x1 - 40, _sd.y, _x1, _sd.y);
    draw_line(_x2, _sd.y, _x2 + 40, _sd.y);
}

// 4) Anotações: colocadas, depois as do quadro, e por último a que está sendo arrastada
for (var ni = 0; ni < array_length(notas); ni++) {
    var _na = notas[ni];
    if (_na.estado == 2) desenha_nota(_na, false);
}
for (var nj = 0; nj < array_length(notas); nj++) {
    var _nb = notas[nj];
    var _arr = (!is_undefined(arrastando) && _nb == arrastando);
    if (_nb.estado == 0 && !_arr) desenha_nota(_nb, false);
}
if (!is_undefined(arrastando)) desenha_nota(arrastando, true);

// 5) Cores empalidecem conforme a mente piora
draw_set_alpha(palidez * 0.6);
draw_set_color(make_color_rgb(200, 205, 210));
draw_rectangle(0, 0, gui_w, gui_h, false);
draw_set_alpha(1);

// 6) Textos flutuantes de feedback
draw_set_halign(fa_center);
draw_set_valign(fa_middle);
for (var fi = 0; fi < array_length(feedbacks); fi++) {
    var _fb = feedbacks[fi];
    draw_set_alpha(clamp(_fb.t, 0, 1));
    draw_set_color(c_black);
    draw_text(_fb.x + 1, _fb.y + 1, _fb.texto);
    draw_set_color(_fb.cor);
    draw_text(_fb.x, _fb.y, _fb.texto);
}
draw_set_alpha(1);
draw_set_halign(fa_left);
draw_set_valign(fa_top);

// 7) Interrupção do garoto inconveniente
if (interr_ativa) {
    draw_set_color(c_white);
    draw_roundrect(interr_box.x1, interr_box.y1, interr_box.x2, interr_box.y2, false);
    draw_set_color(c_black);
    draw_roundrect(interr_box.x1, interr_box.y1, interr_box.x2, interr_box.y2, true);
    draw_set_halign(fa_center);
    draw_set_valign(fa_middle);
    var _bx = (interr_box.x1 + interr_box.x2) * 0.5;
    draw_text(_bx, interr_box.y1 + 32, "Garoto: Ei, me passa as anotações de ontem?");
    draw_set_color(c_gray);
    draw_text(_bx, interr_box.y1 + 62, "[clique para dispensar]");
    draw_set_color(c_red);
    draw_rectangle(interr_box.x1 + 10, interr_box.y2 - 14,
                   interr_box.x1 + 10 + (interr_box.x2 - interr_box.x1 - 20) * clamp(interr_resta / interr_dur, 0, 1),
                   interr_box.y2 - 6, false);
    draw_set_halign(fa_left);
    draw_set_valign(fa_top);
}

// 8) HUD: mente, tempo, anotações
var _hx = 383, _hy = 20, _hw = 600, _hh = 28;
draw_set_color(c_black);
draw_set_alpha(0.6);
draw_rectangle(_hx - 4, _hy - 4, _hx + _hw + 4, _hy + _hh + 4, false);
draw_set_alpha(1);
draw_set_color(merge_color(c_red, c_lime, mente / 100));
draw_rectangle(_hx, _hy, _hx + _hw * (mente / 100), _hy + _hh, false);
draw_set_color(c_white);
draw_rectangle(_hx, _hy, _hx + _hw, _hy + _hh, true);
draw_set_halign(fa_center);
draw_text(_hx + _hw * 0.5, _hy + _hh + 8, "MENTE");
draw_set_halign(fa_left);
draw_text(30, 20, "Aula: " + string(ceil(max(0, tempo))) + "s");
draw_set_halign(fa_right);
draw_text(gui_w - 30, 20, "Anotações: " + string(perfeitos + oks) + "/" + string(total));
draw_set_halign(fa_center);
draw_text(gui_w * 0.5, 745, "Arraste as anotações do quadro até as linhas do caderno e solte quando estiverem alinhadas");
draw_set_halign(fa_left);

// 9) Tela de resultado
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

// Desenha a cena na tela (com fade-out no final)
if (fade_alpha >= 1) {
    gpu_set_blendenable(false);
    draw_surface(surf, 0, 0);
    gpu_set_blendenable(true);
} else {
    draw_surface_ext(surf, 0, 0, 1, 1, 0, c_white, fade_alpha);
}
