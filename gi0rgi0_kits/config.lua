Config = {}

-- Print what the script does in the server console (for testing). Leave false on a live server.
Config.Debug = false

-- Language of the messages (only English is included in the free edition).
Config.Locale = 'en'

-- Who a one-time kit belongs to:
--   'character' : once per character (each character on a multi-character server gets it)
--   'account'   : once per Rockstar licence, whatever character the player uses
Config.ClaimPer = 'character'

-- May players claim a kit while they are dead (or in last stand), and while they are handcuffed? Staff can always give one.
Config.ClaimWhileDead = false
Config.ClaimWhileHandcuffed = false

-- Command players use to claim the starter kit. Set to false to turn the player claim off.
Config.StarterCommand = 'starterkit'
Config.StarterKit = 'starter'

-- Staff command: /givekit [server id] [kit name], or /givekit [kit name] to give it to yourself
-- Allowed only for groups given the ACE permission, for example in server.cfg:
--   add_ace group.admin command.givekit allow
Config.StaffCommand = 'givekit'

-- Kits. Item names must exist in your inventory (ox_inventory: data/items.lua; QBCore: qb-core/shared/items.lua; ESX: the items table).
Config.Kits = {
    starter = {
        label = 'Starter kit',
        items = {
            { name = 'phone', count = 1 },
            { name = 'bandage', count = 2 },
        },
    },
}
