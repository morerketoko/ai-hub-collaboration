execute if entity @s[tag=farm_test_power] run return run function farm_test:release
execute if items block ~ ~ ~ container.0 * unless items block ~ ~ ~ container.0 minecraft:bone if block ~ ~ ~-1 minecraft:barrel if function farm_test:buffer run item replace block ~ ~ ~ container.0 with minecraft:air
execute if items block ~ ~ ~ container.0 minecraft:bone if block ~ ~1 ~ minecraft:air if block ~ ~ ~ minecraft:crafter[triggered=false,crafting=false] run function farm_test:pulse
