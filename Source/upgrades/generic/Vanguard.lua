import 'CoreLibs/graphics.lua'
import 'CoreLibs/sprites'
import 'CoreLibs/animation'
import 'CoreLibs/animator'
import 'CoreLibs/crank'
import 'CoreLibs/frameTimer'
import 'CoreLibs/timer'
import 'upgrades/upgrades'

local gfx = playdate.graphics
local pd = playdate

class('Vanguard').extends(Upgrade)
function Vanguard:init(active, lvl)
    self.id = "vg"
    self.upgradeType = "generic"
    self.lvl = lvl
    self.lvlShop  = lvl
    self.longDescription = "Killing enemies gives you an additional soul(s) per lvl."
    self.active = active
    self.name = "Soul Mask"
    self.descriptionLvlOne = "Killing enemies gives you 1 additional soul."
    self.descriptionLvlTwo = "Killing enemies gives you 2 additional souls."
    self.descriptionLvlThree = "Killing enemies gives you 3 additional souls."
    self.description = self.descriptionLvlOne
    self.image = "images/upgrades/generic/vanguard/VanguardIcon.png"
    self.modifiers = {5, 10, 15}
    self.cost = {1, 2, 4}
end

function Vanguard:apply()
    GAME_OBJECT.ladder.vanguard = true
    GAME_OBJECT.ladder.hp = self.modifiers[self.lvl]
end
