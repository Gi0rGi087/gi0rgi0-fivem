-- The 3D objects in numbers: metres of the tall sign, pixels of the pictures. assets/pricesign/measures.py has the same ones, and a test compares them.
Objects = {
    TOP = 4.58, STEP = .62,                            -- upper edge of the first row, and from one row to the next
    ROWS = 4, COPIES = 4,                              -- rows on a sign; copies of the lit faces, so that so many stations near one player can show other prices
    SIZES = {
        tall = { share = 1.0, reach = 300.0, foot = { 2.86, .86 }, high = 5.93, deep = .34 },                    -- share: of these metres. reach: from so far away the game draws it
        small = { share = .5, reach = 160.0, foot = { 1.44, .50 }, high = 2.97, deep = .17 },
    },
    HEAD = 'gi0_price_prints', FACE = 'gi0_price_face_',                                                         -- the files with the pictures
    -- Pictures of a lit face for all four rows: near by, farther off and far away the game takes another one by itself.
    LED = { { 'gi0_led', 384, 512 }, { 'gi0_led_mid', 144, 192 }, { 'gi0_led_far', 48, 64 } },
    NAMES = { { 'gi0_names', 192, 512 }, { 'gi0_names_far', 48, 128 } },
}
