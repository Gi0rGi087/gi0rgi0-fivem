-- What stands where. Every line: object, metres to the right, metres ahead, turn in degrees.
-- The lectern is at 0, 0, and you look at it as the audience does: "ahead" goes to the wall, a minus towards the chairs. With turn 0 the front of an
-- object looks at the audience, a plus turns it to your right, a minus to your left. 'lectern' = the front looks at the lectern.
--   up    it stands on the stage
--   must  without room for it there is no press conference. Everything else is left out where a lamp post stands
-- Change it, take lines out, add your own, also objects of the game: { 'prop_plant_int_01a', 2.6, 1.0, 0 }
-- The chairs come from Config.Rows and Config.Chairs, their places are at the end.
Layout = {
    small = {
        { 'gi0_press_wall', 0.0, 1.7, 0, must = true },
        { 'gi0_press_lectern', 0.0, 0.0, 0, must = true },
        { 'gi0_press_flag_left', -1.8, 1.25, 0 },
        { 'gi0_press_flag_right', 1.8, 1.25, 0 },
    },
    large = {
        { 'gi0_press_stage', 0.0, 0.75, 0, must = true },
        { 'gi0_press_wall', 0.0, 1.75, 0, up = true, must = true },
        { 'gi0_press_lectern', 0.0, 0.0, 0, up = true, must = true },
        { 'gi0_press_flag_left', -1.95, 1.3, 0, up = true },
        { 'gi0_press_flag_right', 1.95, 1.3, 0, up = true },
        { 'gi0_press_speaker', -3.6, -0.3, 10 },
        { 'gi0_press_speaker', 3.6, -0.3, -10 },
        { 'gi0_press_light', -3.5, -1.9, 'lectern' },
        { 'gi0_press_light', 3.5, -1.9, 'lectern' },
        { 'gi0_press_camera', 0.0, 'back', 'lectern' },            -- behind the last row, in the middle
        { 'gi0_press_camera', -3.8, -3.7, 'lectern' },
    },
}

-- The first row, from one row to the next, from chair to chair, and the way in the middle: metres.
Rows = { first = -2.9, row = 0.95, chair = 0.58, aisle = 1.1, back = 1.5 }
