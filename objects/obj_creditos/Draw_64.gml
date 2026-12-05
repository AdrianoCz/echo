display_set_gui_size(gui_w, gui_h);
draw_set_font(font_npc_name)
// Fundo da tela
draw_set_color(cor_fundo);
draw_rectangle(0, 0, gui_w, gui_h, false);

var _cx = gui_w * 0.5; // 683
var _cy = gui_h * 0.5; // 384

// Durante ESPERA_INICIAL ou PAUSA_VAZIA, nada é desenhado no centro
if (estado == "EXIBINDO") {
    var _slide = slides[indice_slide];
    
    draw_set_halign(fa_center);
    draw_set_valign(fa_middle);
    
    switch (_slide.tipo) {
        case "LOGO":
            if (sprite_exists(spr_logo)) {
                draw_sprite_ext(spr_logo, 0, _cx, _cy, escala_logo, escala_logo, 0, c_white, 1);
            } else {
                // Fallback caso ainda não tenha criado o sprite do logo
                draw_set_color(c_white);
                draw_text_transformed(_cx, _cy, "ECHO", 3.0, 3.0, 0);
            }
            break;
            
        case "PESSOA":
            // Nome em destaque acima do centro
            draw_set_color(cor_nome);
            draw_text_transformed(_cx, _cy - 22, _slide.nome, 1.8, 1.8, 0);
            
            // Função logo abaixo do nome
            draw_set_color(cor_cargo);
            draw_text_transformed(_cx, _cy + 26, _slide.cargo, 1.15, 1.15, 0);
            break;
            
        case "FINAL":
            draw_set_color(cor_nome);
            draw_text_transformed(_cx, _cy - 20, _slide.nome, 1.8, 1.8, 0);
            
            draw_set_color(cor_cargo);
            draw_text_transformed(_cx, _cy + 26, _slide.cargo, 1.1, 1.1, 0);
            break;
    }
}

// Dica discreta no rodapé
draw_set_halign(fa_right);
draw_set_valign(fa_bottom);
draw_set_color(cor_cargo);
draw_text(gui_w - 30, gui_h - 20, "[Espaço/Clique] Próximo   |   [ESC] Pular");

// Reset de estado gráfico
draw_set_halign(fa_left);
draw_set_valign(fa_top);
draw_set_color(c_white);