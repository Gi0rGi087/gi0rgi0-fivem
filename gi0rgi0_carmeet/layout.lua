-- The meet that the command puts up. Every line: object, metres to the right, metres forward, turn in degrees.
-- You stand at 0, 0, just before the entrance, and look forward. With turn 0 the front of an object looks back at you,
-- a plus turns it to your right, a minus to your left. Change it, take lines out, add your own: also objects of the game or of other packs.
-- Needs a flat, free place, about 30 metres wide and 40 metres deep.
Layout = {
    -- the way in
    { 'gi0_entrance_arch', 0.0, 3.0, 0 },
    { 'gi0_cable_ramp', -3.15, 4.4, 0 }, { 'gi0_cable_ramp', -2.25, 4.4, 0 }, { 'gi0_cable_ramp', -1.35, 4.4, 0 }, { 'gi0_cable_ramp', -0.45, 4.4, 0 },
    { 'gi0_cable_ramp', 0.45, 4.4, 0 }, { 'gi0_cable_ramp', 1.35, 4.4, 0 }, { 'gi0_cable_ramp', 2.25, 4.4, 0 }, { 'gi0_cable_ramp', 3.15, 4.4, 0 },
    { 'gi0_barrier_banner', -12.35, 3.0, 0 }, { 'gi0_barrier_banner', -10.15, 3.0, 0 }, { 'gi0_barrier_banner', -7.95, 3.0, 0 }, { 'gi0_barrier_banner', -5.75, 3.0, 0 },
    { 'gi0_barrier_banner', 5.75, 3.0, 0 }, { 'gi0_barrier_banner', 7.95, 3.0, 0 }, { 'gi0_barrier_banner', 10.15, 3.0, 0 }, { 'gi0_barrier_banner', 12.35, 3.0, 0 },
    { 'gi0_flag_black', -6.6, 1.9, 8 }, { 'gi0_flag_white', -11.0, 1.9, 8 }, { 'gi0_flag_black', 6.6, 1.9, -8 }, { 'gi0_flag_white', 11.0, 1.9, -8 },
    { 'gi0_sign_arrow', 5.2, 0.6, -12 }, { 'gi0_rollup_rules', -5.2, 1.4, 14 },

    -- left: information
    { 'gi0_tent_black', -11.4, 8.4, 55 }, { 'gi0_table', -10.5, 7.75, 55 }, { 'gi0_rollup_meet', -8.9, 9.3, 40 },

    -- left: two places for show cars, purple
    { 'gi0_show_floor', -8.6, 14.6, 50 }, { 'gi0_spec_board', -5.1, 14.3, 42 }, { 'gi0_led_tube_purple', -12.0, 15.1, 50 }, { 'gi0_led_tube_purple', -9.7, 17.9, 50 }, { 'gi0_sign_reserved', -6.4, 11.6, 42 },
    { 'gi0_show_floor', -8.6, 20.2, 50 }, { 'gi0_spec_board', -5.1, 19.9, 42 }, { 'gi0_led_tube_purple', -12.0, 20.7, 50 }, { 'gi0_led_tube_purple', -9.7, 23.5, 50 },

    -- right: two places, blue
    { 'gi0_show_floor', 8.6, 9.6, -50 }, { 'gi0_spec_board', 5.1, 9.3, -42 }, { 'gi0_led_tube_blue', 12.0, 10.1, -50 }, { 'gi0_led_tube_blue', 9.7, 12.9, -50 }, { 'gi0_sign_reserved', 6.4, 6.6, -42 },
    { 'gi0_show_floor', 8.6, 15.2, -50 }, { 'gi0_spec_board', 5.1, 14.9, -42 }, { 'gi0_led_tube_blue', 12.0, 15.7, -50 }, { 'gi0_led_tube_blue', 9.7, 18.5, -50 },

    -- right: the fifth place, for car care
    { 'gi0_show_floor', 8.6, 20.8, -50 }, { 'gi0_led_tube_blue', 9.7, 24.1, -50 }, { 'gi0_wheel_rack', 12.6, 21.4, -75 }, { 'gi0_detail_cart', 5.9, 21.7, 40 },
    { 'gi0_wash_buckets', 7.4, 22.7, 35 }, { 'gi0_pressure_washer', 12.2, 23.0, -40 }, { 'gi0_wheel', 11.6, 19.6, -60 },
    { 'gi0_show_ramp', 10.1, 21.05, 130 }, { 'gi0_show_ramp', 9.1, 22.3, 130 },   -- drive in forwards, the front wheels end up on them

    -- the stage
    { 'gi0_podium_white', 0.0, 30.0, 0 }, { 'gi0_led_wall', -3.3, 35.0, 8 }, { 'gi0_led_wall', 0.0, 35.25, 0 }, { 'gi0_led_wall', 3.3, 35.0, -8 },
    { 'gi0_light_tower', -6.4, 33.4, 28 }, { 'gi0_light_tower', 6.4, 33.4, -28 },
    { 'gi0_rope_2m', -4.0, 25.6, 0 }, { 'gi0_rope_2m', -2.0, 25.6, 0 }, { 'gi0_rope_2m', 0.0, 25.6, 0 }, { 'gi0_rope_2m', 2.0, 25.6, 0 }, { 'gi0_rope_post', 4.0, 25.6, 0 },
    { 'gi0_led_bar_white', -2.6, 26.3, 0 }, { 'gi0_led_bar_white', 0.0, 26.3, 0 }, { 'gi0_led_bar_white', 2.6, 26.3, 0 },

    -- right of the stage: DJ desk and prizes
    { 'gi0_dj_booth', 10.6, 32.6, -35 }, { 'gi0_speaker', 8.9, 33.8, -30 }, { 'gi0_speaker', 12.2, 31.2, -45 },
    { 'gi0_tent_black', 12.4, 27.2, -65 }, { 'gi0_table_trophies', 11.4, 26.75, -65 },

    -- left of the stage: photos
    { 'gi0_photo_wall', -11.2, 32.6, 35 }, { 'gi0_carpet', -8.9, 29.3, 35 }, { 'gi0_softbox', -7.6, 31.9, 282 }, { 'gi0_softbox', -11.9, 28.9, 146 },
    { 'gi0_belt_2m', -9.8, 28.6, -55 }, { 'gi0_belt_post', -8.65, 26.95, -55 }, { 'gi0_belt_2m', -7.9, 29.9, -55 }, { 'gi0_belt_post', -6.75, 28.25, -55 },
}
