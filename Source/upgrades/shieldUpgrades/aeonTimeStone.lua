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

-- Aeon Time Stone (upgrades.txt): adds 3/6/9 sec to the shield barrier's duration.
-- Icons/descriptions intentionally skipped for now, see upgrades.txt.
class('AeonTimeStone').extends(Upgrade)
function AeonTimeStone:init(active, lvl)
    self.id = "ats"
    self.upgradeType = "shield"
    self.lvl = lvl
    self.lvlShop = lvl
    self.active = active
    self.name = "Time Stone"
    self.longDescription = "When activating AEON SHIELD, extends the barrier duration by 3/6/9 sec."
    self.descriptionLvlOne = "Activating shield, extends the barrier by 3 sec."
    self.descriptionLvlTwo = "Activating shield, extends the barrier by 6 sec."
    self.descriptionLvlThree = "Activating shield, extends the barrier by 9 sec."
    self.description = self.descriptionLvlOne
    self.image = "images/upgrades/aeonShield/aeonTimeStone/aeonTimeStoneIcon.png"
    self.modifiers = {3, 6, 9}
    self.cost = {3, 4, 5}
end

function AeonTimeStone:apply()
    local shield = GAME_OBJECT.upgrades.activeList['as']
    if shield and shield.aeonButton then
        shield.aeonButton.timeStoneBonus = self.modifiers[self.lvl]
    end
end
