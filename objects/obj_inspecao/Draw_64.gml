if (alpha <= 0) instance_destroy();
draw_set_font(font_regular_interaction)
var _prev_alpha = draw_get_alpha();
var _prev_color = draw_get_color();
var _prev_halign = draw_get_halign();
var _prev_valign = draw_get_valign();

var _x1 = box_x;
var _y1 = box_y;
var _x2 = box_x + box_width - 1;
var _y2 = box_y + box_height - 1;

// 1. Black strip background
draw_set_alpha(alpha);
draw_set_color(c_black);
draw_rectangle(_x1, _y1, _x2, _y2, false);

// 2. Crisp 1px white border
draw_set_color(c_white);
draw_rectangle(_x1, _y1, _x2, _y2, true);

// 3. Vertically centered text inside the strip
draw_set_halign(fa_left);
draw_set_valign(fa_middle);
// draw_set_font(fnt_ui_small); // Optional: set your small UI font here

draw_text_ext(
    _x1 + padding_x,
    round((_y1 + _y2) / 2),
    text,
    -1,
    box_width - (padding_x * 2)
);

// Restore previous draw settings
draw_set_alpha(_prev_alpha);
draw_set_color(_prev_color);
draw_set_halign(_prev_halign);
draw_set_valign(_prev_valign);