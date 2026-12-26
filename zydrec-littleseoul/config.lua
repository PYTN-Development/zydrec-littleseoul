Config = {}

-- Set to true to see debug prints in F8. Default is false.
Config.Debug = true

--[[
Each floor's mode on rooms: 'empty' | 'basic' | 'full'.

Empty: Unfurnished apartment with no furniture or appliances just the basic shell.
Basic (recommended): Apartment with room dividers, ready to move in and furnish.
Full: Fully furnished apartment, ready to live in.
--]]
Config.FloorModes = {
  [1] = 'full',
  [2] = 'full',
  [3] = 'full',
  [4] = 'full',
  [5] = 'basic',
  [6] = 'basic',
  [7] = 'basic',
  [8] = 'empty',
  [9] = 'empty',
  [10] = 'empty',
}

Config.CafeOpen = true -- [true/false] Enable or disable the cafe.

return Config
