--!strict
local WHITE = "\27[97m"
local RESET = "\27[0m"

local counter = 0
while true do
  counter += 1
  print(`{WHITE}{counter}{RESET}`)
end
