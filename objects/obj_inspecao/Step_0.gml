show_debug_message(display_timer)
if (is_active) {
    if (alpha < 1) {
        alpha = min(alpha + fade_speed, 1);
    }
    
    if (display_timer > 0) {
        display_timer--;
    } else {
        is_active = false;
    }
} else {
    if (alpha > 0) {
        alpha = max(alpha - fade_speed, 0);
    }
}