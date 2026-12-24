-- The petrol stations of the map. id and name are for the console and for other scripts, x y z is the middle between the pumps.
-- sign: the sign that stands there from the start. z is the ground, h is your own heading when you look at its front, size = 'small' makes a small one.
-- hides: a sign of the map with painted prices, by its model, that goes while ours stands there.
-- Your map looks different? Take out the part "sign", or the whole line of a station that you do not have, or add your own ones. A sign that staff put up more
-- than 90 metres away from all of these makes a station of its own.
Stations = {
    { id = 'davis', name = 'Davis Avenue', x = 175.5, y = -1562.1, z = 28.3, sign = { x = 187.05, y = -1567.05, z = 28.29, h = 120.0 } },
    { id = 'grove', name = 'Grove Street', x = -70.7, y = -1761.5, z = 28.5, sign = { x = -82.90, y = -1750.20, z = 28.52, h = 300.0, hides = 'prop_sign_gas_01' } },
    { id = 'dutch_london', name = 'Dutch London Street', x = -525.4, y = -1211.1, z = 17.3, sign = { x = -529.00, y = -1190.90, z = 18.44, h = 340.0 } },
    { id = 'little_seoul', name = 'Little Seoul', x = -724.0, y = -935.9, z = 18.2, sign = { x = -739.10, y = -935.00, z = 18.36, h = 338.0 } },
    { id = 'strawberry', name = 'Strawberry Avenue', x = 265.1, y = -1261.1, z = 28.3, sign = { x = 245.10, y = -1260.70, z = 28.45, h = 0.0 } },
    { id = 'popular', name = 'Popular Street', x = 819.0, y = -1028.6, z = 25.5, sign = { x = 798.50, y = -1022.60, z = 25.11, h = 0.0 } },
    { id = 'capital', name = 'Capital Boulevard', x = 1208.6, y = -1402.5, z = 34.4, sign = { x = 1196.30, y = -1415.50, z = 34.21, h = 90.0 } },
    { id = 'mirror_park', name = 'Mirror Park', x = 1181.1, y = -330.3, z = 68.3, sign = { x = 1183.10, y = -349.80, z = 68.30, h = 45.0 } },
    { id = 'clinton', name = 'Clinton Avenue', x = 621.0, y = 268.9, z = 102.3, sign = { x = 596.50, y = 256.40, z = 102.34, h = 300.0 } },
    { id = 'morningwood', name = 'Morningwood', x = -1436.8, y = -276.7, z = 45.4, sign = { x = -1418.35, y = -286.60, z = 45.30, h = 131.0 } },
    { id = 'pacific_bluffs', name = 'Pacific Bluffs', x = -2096.7, y = -319.5, z = 12.2, sign = { x = -2123.90, y = -327.80, z = 12.66, h = 323.0 } },
    { id = 'alta', name = 'Alta Street', x = -319.8, y = -1471.7, z = 29.7, sign = { x = -302.70, y = -1479.70, z = 29.48, h = 177.0 } },
    { id = 'richman_glen', name = 'Richman Glen', x = -1799.8, y = 803.2, z = 137.7, sign = { x = -1769.80, y = 811.60, z = 139.81, h = 131.0 } },
    { id = 'palomino', name = 'Palomino Freeway', x = 2581.1, y = 361.6, z = 107.7, sign = { x = 2601.10, y = 363.00, z = 107.50, h = 354.0 } },
    { id = 'senora_way', name = 'Senora Way', x = 2539.8, y = 2594.8, z = 37.0, sign = { x = 2562.10, y = 2611.80, z = 36.88, h = 195.0 } },
    { id = 'senora_freeway', name = 'Senora Freeway', x = 2679.7, y = 3264.4, z = 54.4, sign = { x = 2703.70, y = 3277.40, z = 54.68, h = 150.0 } },
    { id = 'harmony', name = 'Harmony', x = 1208.0, y = 2659.9, z = 36.9, sign = { x = 1219.70, y = 2672.70, z = 36.62, h = 270.0 } },
    { id = 'route_68', name = 'Route 68', x = 1039.3, y = 2671.2, z = 38.7, sign = { x = 1019.00, y = 2679.70, z = 38.63, h = 267.0 } },
    { id = 'route_68_middle', name = 'Route 68, middle', x = 264.0, y = 2607.0, z = 44.0, sign = { x = 267.30, y = 2620.90, z = 43.67, h = 278.0 } },
    { id = 'route_68_west', name = 'Route 68, west', x = 49.6, y = 2779.1, z = 57.0, sign = { x = 45.00, y = 2770.10, z = 57.16, h = 55.0 } },
    { id = 'zancudo', name = 'Lago Zancudo', x = -2555.3, y = 2334.3, z = 32.2, sign = { x = -2574.60, y = 2329.30, z = 32.06, h = 96.0 } },
    { id = 'airfield', name = 'Sandy Shores Airfield', x = 1785.6, y = 3330.7, z = 40.4, sign = { x = 1779.10, y = 3345.20, z = 39.68, h = 210.0 } },
    { id = 'sandy_shores', name = 'Sandy Shores', x = 2005.2, y = 3774.4, z = 31.4, sign = { x = 2020.50, y = 3777.40, z = 31.18, h = 210.0 } },
    { id = 'grapeseed', name = 'Grapeseed', x = 1687.3, y = 4929.7, z = 41.2, sign = { x = 1680.10, y = 4936.20, z = 41.09, h = 340.0 } },
    { id = 'braddock', name = 'Braddock Pass', x = 1701.7, y = 6416.5, z = 31.8, sign = { x = 1678.00, y = 6417.40, z = 30.88, h = 74.0 } },
    { id = 'paleto_east', name = 'Paleto Bay, east', x = 169.9, y = 6614.9, z = 31.0, sign = { x = 160.10, y = 6587.60, z = 31.05, h = 45.0 } },
    { id = 'paleto', name = 'Paleto Bay', x = -94.2, y = 6419.7, z = 30.6, sign = { x = -77.20, y = 6436.50, z = 30.44, h = 315.0 } },
}
