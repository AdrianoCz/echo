alpha = 1;
duration_seconds = 2
// Timers (assuming 60 FPS)
display_timer = 0;      // Frames before fade-out begins
fade_speed = 0.04;      // Slightly snappier fade for a small UI strip
is_active = false;

// Layout: Slim strip centered near bottom of 1366x768
box_width = 560;
box_height = 38;
box_x = round((1366 - box_width) / 2); // 403 (integer-aligned for crisp 1px lines)
box_y = 768 - box_height - 32;         // 698 (32px from bottom)
padding_x = 14;
var _text_w = string_width(text);
box_width = clamp(_text_w + (padding_x * 2), 140, 900);
box_x = round((1366 - box_width) / 2);

// Helper function to trigger the strip
show_text = function show_text() {
    display_timer = duration_seconds * 60;
    is_active = true;
}
show_text()