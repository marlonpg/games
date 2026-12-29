-- Rebuild every asset. In Aseprite: File > Scripts, or:  aseprite -b --script art/src/build_all.lua
ROOT = ROOT or "C:/Users/gamba/Documents/github/games/arruma-ai"
for _,f in ipairs{"room","items","extras"} do dofile(ROOT.."/art/src/"..f..".lua") end
