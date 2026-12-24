Config = {}

-- Chat command. Usage in game:
--   /liverycycle            start (or stop, if already running) on the vehicle you sit in
--   /liverycycle 8          start, changing livery every 8 seconds
--   /liverycycle stop       stop
-- false: no command, only the display vehicles below.
Config.Command = 'liverycycle'

-- false: only players allowed by the server's permission system (ACE) may use the command.
--        txAdmin admins are normally allowed already. To allow a group yourself, add to server.cfg:
--        add_ace group.admin command.liverycycle allow
-- true:  every player may use it.
Config.AllowEveryone = false

-- Seconds between livery changes when the command gives no number, and the allowed range.
Config.DefaultInterval = 5
Config.MinInterval = 2
Config.MaxInterval = 120

-- Stop cycling when someone takes the driver's seat (command-started vehicles only).
Config.StopWhenDriven = true

-- Put the vehicle back on the livery it had before cycling started.
Config.RestoreOnStop = true

-- Most vehicles a server will cycle at once through the command.
Config.MaxCommandVehicles = 20

-- Permanent display vehicles. The script creates them when it starts and removes them when it stops.
-- Needs OneSync (on by default in txAdmin). Leave the list empty if you only want the command.
--   model    spawn name of the vehicle
--   coords   vector4(x, y, z, heading)
--   interval seconds between liveries (optional)
--   type     automobile (default), bike, boat, heli, plane, submarine, trailer
--   plate    number plate text, up to 8 characters (optional)
--   locked   lock the doors (default true)
--   frozen   hold the vehicle in place (default true)
-- To get coordinates, stand on the spot and open the txAdmin menu (/tx): it shows your position.
-- Spots inside interiors (for example the car dealership) only work if your server loads that
-- interior; otherwise the car is created in empty space. Outdoor spots always work.
Config.DisplayVehicles = {
    -- Example, tested: Legion Square plaza, Sultan RS (8 liveries).
    -- { model = 'sultanrs', coords = vector4(200.0, -930.0, 30.7, 150.0), interval = 4, plate = 'SHOWCAR' },
}

-- Print what the script does in the F8 console (for testing). Leave false on a live server.
Config.Debug = false

Config.Text = {
    started      = 'Livery showcase started: changing every %d seconds.',
    stopped      = 'Livery showcase stopped.',
    not_in_car   = 'Sit in the vehicle you want to showcase first.',
    no_liveries  = 'This vehicle has only one livery, so there is nothing to cycle.',
    too_many     = 'The server is already cycling the maximum number of vehicles.',
    is_display   = 'This is a permanent display vehicle; change it in config.lua.',
}
