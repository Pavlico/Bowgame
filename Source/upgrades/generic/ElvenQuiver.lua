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


class('ElvenQuiver').extends(Upgrade)
function ElvenQuiver:init(active, lvl)
    self.id = "eq"
    self.upgradeType = "generic"
    self.lvl = lvl
    self.lvlShop  = lvl
    self.longDescription = "Adds additional space to your quiver of special arrows."
    self.active = active
    self.name = "Elven Quiver"
    self.descriptionLvlOne = "Your quiver can hold 1 more special arrow."
    self.descriptionLvlTwo = "Your quiver can hold 2 more special arrows."
    self.descriptionLvlThree = "Your quiver can hold 3 more special arrows."
    self.description = self.descriptionLvlOne
    self.image = "images/upgrades/generic/elvenQuiver/ElvenQuiverIcon.png"
    self.modifiers = {1, 2, 3}
    self.cost = {1, 2, 3}
end

function ElvenQuiver:apply()
    GAME_OBJECT.hero.quiverSizeUpgrade = self.modifiers[self.lvl]
    GAME_OBJECT.hero:upgradeQuiver()
end
