if(instance_exists(obj_player)) {is_paused = obj_player.is_paused}
var _pct = sanity / 100;

var _target_speed, _target_amp, _target_freq, _target_jitter, _target_col;

// 5 Sanity Variations (100% down to 0%)
if (_pct > 0.80) {
    // State 1: Calm / Steady
    _target_speed  = 0.07;
    _target_amp    = 8;
    _target_freq   = 0.07;
    _target_jitter = 0;
    _target_col    = #4ADE80; // Green
} else if (_pct > 0.60) {
    // State 2: Uneasy / Slightly Elevated
    _target_speed  = 0.12;
    _target_amp    = 12;
    _target_freq   = 0.09;
    _target_jitter = 0.4;
    _target_col    = #A3E635; // Yellow-Green
} else if (_pct > 0.40) {
    // State 3: Anxious / Quickening
    _target_speed  = 0.19;
    _target_amp    = 17;
    _target_freq   = 0.12;
    _target_jitter = 1.2;
    _target_col    = #FACC15; // Yellow
} else if (_pct > 0.20) {
    // State 4: Panicked / Erratic Spikes
    _target_speed  = 0.28;
    _target_amp    = 23;
    _target_freq   = 0.16;
    _target_jitter = 2.8;
    _target_col    = #FB923C; // Orange
} else {
    // State 5: Critical / Breaking Point
    _target_speed  = 0.42;
    _target_amp    = 27;
    _target_freq   = 0.22;
    _target_jitter = 5.0;
    _target_col    = #F87171; // Red
}

// Smoothly transition between states
wave_speed  = lerp(wave_speed, _target_speed, 0.1);
wave_amp    = lerp(wave_amp, _target_amp, 0.1);
wave_freq   = lerp(wave_freq, _target_freq, 0.1);
wave_jitter = lerp(wave_jitter, _target_jitter, 0.1);
wave_color  = merge_color(wave_color, _target_col, 0.1);

// Advance wave scrolling
wave_phase += wave_speed;