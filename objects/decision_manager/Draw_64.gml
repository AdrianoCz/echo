if(room != main_menu && !is_paused) {
draw_set_color(#272C3B);
draw_rectangle(meter_x, meter_y, meter_x + meter_w, meter_y + meter_h, false);

draw_set_color(#1B1F2A);
draw_rectangle(meter_x, meter_y, meter_x + meter_w, meter_y + meter_h, true);

// 2. Draw Subtle Center Baseline
var _mid_y = meter_y + (meter_h * 0.5);
draw_set_alpha(0.2);
draw_set_color(c_white);
draw_line(meter_x + 4, _mid_y, meter_x + meter_w - 4, _mid_y);
draw_set_alpha(1);

// 3. Draw Heartbeat Wave
var _pad = 6; // Keep wave inside box borders
var _start_x = meter_x + _pad;
var _end_x   = meter_x + meter_w - _pad;
var _step    = 2; // Draw every 2 pixels for crisp performance

var _prev_x = _start_x;
var _prev_y = _mid_y;

draw_set_color(wave_color);

for (var _px = _start_x; _px <= _end_x; _px += _step) {
    var _local_x = _px - _start_x;
    var _t = (_local_x * wave_freq) - wave_phase;
    
    // Sharp heartbeat spike + secondary smaller beat + high-frequency erratic tremor
    var _primary_beat   = power(sin(_t), 5);
    var _secondary_beat = 0.35 * power(sin(_t * 2.0 + 0.8), 3);
    var _erratic_noise  = random_range(-wave_jitter, wave_jitter) + sin(_t * 7.3) * (wave_jitter * 0.5);
    
    var _offset_y = ((_primary_beat + _secondary_beat) * wave_amp) + _erratic_noise;
    
    // Clamp inside the 65px box height so extreme jitter never pokes out
    var _curr_y = clamp(_mid_y - _offset_y, meter_y + _pad, meter_y + meter_h - _pad);
    
    if (_px > _start_x) {
        draw_line_width(_prev_x, _prev_y, _px, _curr_y, 2);
    }
    
    _prev_x = _px;
    _prev_y = _curr_y;
	draw_set_font(font_npc_name)

}

// Reset draw color
draw_set_color(c_white);
}