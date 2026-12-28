-- The dances, all of them out of the game itself, and which style of music has which moves. This file is written by a tool (tools/flashmob/dances.py in our
-- repository) from what was measured in the game: 200 dances, the way of nine bones, fifty times a second.
-- beats = how many beats one round of the dance has. long = how many seconds the whole recording takes. first = where in it the first beat is, 0 to 1.
-- from, to = only this piece of it goes round and round, because before and after it somebody just stands there. Its first beat is at "from".
-- With these numbers the script makes every dance exactly so fast that its steps fall on the beats of the song.
-- A name for each move, and in brackets { him, her } where a man and a woman dance it differently.
Dances = {
    shuffle_him = { dict = 'anim@amb@nightclub@mini@dance@dance_solo@shuffle@', clip = 'high_center', beats = 12, long = 5.8, first = 0.0783 },
    shuffle_her = { dict = 'anim@amb@casino@mini@dance@dance_solo@female@var_b@', clip = 'high_center', beats = 12, long = 5.8, first = 0.0783 },
    kick = { dict = 'anim@amb@nightclub@mini@dance@dance_solo@techno_monkey@', clip = 'high_center', beats = 12, long = 5.8, first = 0.0067 },
    robot = { dict = 'anim@amb@nightclub@lazlow@hi_podium@', clip = 'danceidle_hi_15_crazyrobot_laz', beats = 8, long = 15.0, from = 0.1053, to = 0.372 },
    karate_him = { dict = 'anim@amb@nightclub@mini@dance@dance_solo@techno_karate@', clip = 'high_center', beats = 12, long = 5.8, first = 0.0067 },
    karate_her = { dict = 'anim@amb@casino@mini@dance@dance_solo@female@var_a@', clip = 'high_center', beats = 12, long = 5.8, first = 0.0067 },
    point = { dict = 'anim@amb@nightclub@lazlow@hi_podium@', clip = 'danceidle_mi_15_robot_laz', beats = 8, long = 15.0, from = 0.2567, to = 0.5233 },
    hooray = { dict = 'anim@mp_player_intcelebrationmale@banging_tunes', clip = 'banging_tunes', beats = 8, long = 7.0, from = 0.1986, to = 0.77 },
    jump = { dict = 'anim@amb@nightclub@lazlow@hi_podium@', clip = 'danceidle_hi_11_turnaround_laz', beats = 8, long = 11.0, from = 0.1845, to = 0.5482 },
    sidestep_him = { dict = 'anim@amb@nightclub@mini@dance@dance_paired@dance_b@', clip = 'ped_a_dance_idle', beats = 12, long = 5.9333, first = 0.01 },
    sidestep_her = { dict = 'anim@amb@nightclub@mini@dance@dance_paired@dance_b@', clip = 'ped_b_dance_idle', beats = 12, long = 5.9333, first = 0.0 },
    swing = { dict = 'anim@amb@nightclub@mini@dance@dance_solo@male@var_b@', clip = 'high_center', beats = 12, long = 5.8, first = 0.0 },
    knees = { dict = 'anim@amb@nightclub@mini@dance@dance_solo@jumper@', clip = 'high_center', beats = 12, long = 5.8, first = 0.0083 },
    lean = { dict = 'timetable@tracy@ig_5@idle_a', clip = 'idle_a', beats = 8, long = 8.0, from = 0.2537, to = 0.7538 },
    hands = { dict = 'timetable@tracy@ig_5@idle_a', clip = 'idle_c', beats = 8, long = 10.4667, from = 0.169, to = 0.55 },
    open_him = { dict = 'anim@amb@nightclub@mini@dance@dance_paired@dance_d@', clip = 'ped_a_dance_idle', beats = 14, long = 6.8333, first = 0.0686 },
    open_her = { dict = 'anim@amb@nightclub@mini@dance@dance_paired@dance_d@', clip = 'ped_b_dance_idle', beats = 14, long = 6.8333, first = 0.0014 },
    disco_him = { dict = 'anim@mp_player_intcelebrationmale@uncle_disco', clip = 'uncle_disco', beats = 8, long = 6.3333, from = 0.1477, to = 0.7631 },
    disco_her = { dict = 'anim@mp_player_intcelebrationfemale@uncle_disco', clip = 'uncle_disco', beats = 8, long = 6.3333, from = 0.0769, to = 0.6923 },
    wide = { dict = 'anim@amb@nightclub@mini@dance@dance_paired@dance_m@', clip = 'ped_a_dance_idle', beats = 17, long = 8.4333, first = 0.0447 },
    flow_him = { dict = 'anim@amb@nightclub@mini@dance@dance_paired@dance_l@', clip = 'ped_a_dance_idle', beats = 22, long = 10.7333, first = 0.0391 },
    flow_her = { dict = 'anim@amb@nightclub@mini@dance@dance_paired@dance_l@', clip = 'ped_b_dance_idle', beats = 22, long = 10.7333, first = 0.0309 },
    belly = { dict = 'anim@amb@nightclub@lazlow@hi_railing@', clip = 'ambclub_09_mi_hi_bellydancer_laz', beats = 8, long = 9.0, from = 0.265, to = 0.7094 },
    boxing = { dict = 'anim@amb@nightclub@mini@dance@dance_solo@beach_boxing@', clip = 'high_center', beats = 12, long = 5.8, first = 0.0042 },
    fish = { dict = 'anim@mp_player_intcelebrationmale@find_the_fish', clip = 'find_the_fish', beats = 8, long = 6.6667, from = 0.0986, to = 0.67 },
    roof_him = { dict = 'anim@mp_player_intcelebrationmale@raise_the_roof', clip = 'raise_the_roof', beats = 8, long = 6.6667, from = 0.0893, to = 0.6607 },
    roof_her = { dict = 'anim@mp_player_intcelebrationfemale@raise_the_roof', clip = 'raise_the_roof', beats = 8, long = 6.6667, from = 0.0829, to = 0.6543 },
    low = { dict = 'anim@amb@nightclub@lazlow@hi_podium@', clip = 'danceidle_hi_17_spiderman_laz', beats = 8, long = 17.0, from = 0.2368, to = 0.4721 },
}

-- id: the word in music.lua and behind the command. label: what stands in the menu. words: other ways to write the id. moves: in this order for the arrow keys.
-- steady: the moves that take turns while the song goes on. calm: where it gets quiet. big: where it bursts out again. All three are numbers in the list of moves.
-- colour: of the light at the loudspeaker, and in the menu. slow: the same three for a song below 110 beats a minute, without the moves in which somebody jumps
Styles = {
    electro = { label = 'Electro', words = { 'edm', 'techno' }, colour = { 0, 200, 255 },
        moves = { { 'shuffle_him', 'shuffle_her' }, 'kick', 'robot', { 'karate_him', 'karate_her' }, 'point', 'hooray', 'jump' },
        steady = { 1, 2, 3, 4 }, calm = 5, big = { 6, 7 } },
    house = { label = 'House', words = { 'deephouse' }, colour = { 255, 60, 170 },
        moves = { { 'sidestep_him', 'sidestep_her' }, 'knees', 'swing', 'lean', 'hands', { 'open_him', 'open_her' }, 'hooray' },
        steady = { 1, 2, 3, 4 }, calm = 5, big = { 6, 7 },
        slow = { below = 110, steady = { 1, 2, 3 }, calm = 4, big = { 6, 7 } } },
    rnb = { label = 'R&B / Reggaeton', words = { 'r&b', 'rb', 'soul', 'reggaeton', 'r&b/reggaeton' }, colour = { 170, 90, 255 },
        moves = { { 'flow_him', 'flow_her' }, { 'sidestep_him', 'sidestep_her' }, 'belly', 'swing', 'point', { 'roof_him', 'roof_her' } },
        steady = { 1, 2, 3, 4 }, calm = 5, big = { 6 } },
    disco = { label = 'Disco Funk', words = { 'funk', 'discofunk', 'disco-funk' }, colour = { 255, 200, 30 },
        moves = { { 'disco_him', 'disco_her' }, 'lean', 'wide', 'kick', 'hands', { 'open_him', 'open_her' } },
        steady = { 1, 2, 3, 4 }, calm = 5, big = { 6 },
        slow = { below = 110, steady = { 1, 3, 4 }, calm = 2, big = { 6 } } },
    hiphop = { label = 'Hip-Hop', words = { 'hip-hop', 'hip', 'rap' }, colour = { 70, 230, 90 },
        moves = { 'boxing', { 'karate_him', 'karate_her' }, 'fish', 'wide', 'point', { 'roof_him', 'roof_her' }, 'low' },
        steady = { 1, 2, 3, 4 }, calm = 5, big = { 6, 7 } },
}
