--!strict
local WHITE = "\x1b[97m"
local RESET = "\x1b[0m"

local counter = 0
while true do
  counter += 1
  print(`{WHITE}{counter}{RESET}`)
end
