// Salva a cor e o alpha atuais para não afetar outros desenhos do jogo
var _prev_alpha = draw_get_alpha();
var _prev_color = draw_get_color();

draw_set_alpha(alpha);
draw_set_color(c_black);

// Desenha um retângulo cobrindo toda a resolução da GUI
draw_rectangle(0, 0, display_get_gui_width(), display_get_gui_height(), false);

// Restaura o alpha e a cor originais
draw_set_alpha(_prev_alpha);
draw_set_color(_prev_color);