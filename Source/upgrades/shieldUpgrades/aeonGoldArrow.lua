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

-- Aeon Gold Arrow (upgrades.txt): the first 1/2/3 arrows fired after shield activation
-- (depending on level) instantly kill whatever they hit and each award a bonus coin
-- ("turns enemy into gold"). While those charges are used, the marked arrow itself flashes
-- (inverted image) while flying, see Arrow:manageGoldBlink().
-- Icons/descriptions intentionally skipped for now, see upgrades.txt.
class('AeonGoldArrow').extends(Upgrade)
function AeonGoldArrow:init(active, lvl)
    self.id = "ag"
    self.upgradeType = "shield"
    self.lvl = lvl
    self.lvlShop = lvl
    self.active = active
    self.name = "Golden Touch"
    self.longDescription = "When activating AEON SHIELD, the first 1/2/3 arrows fired instantly kill their target and award a bonus coin each."
    self.descriptionLvlOne = "Activating shield, first 1 arrow instantly kills its target and awards a bonus coin."
    self.descriptionLvlTwo = "Activating shield, first 2 arrows instantly kill their targets and award a bonus coin each."
    self.descriptionLvlThree = "Activating shield, first 3 arrows instantly kill their targets and award a bonus coin each."
    self.description = self.descriptionLvlOne
    self.image = "images/upgrades/aeonShield/aeonCoinArrow/aeonCoinArrow.png"
    self.modifiers = {1, 2, 3}
    self.cost = {3, 4, 5}
end

function AeonGoldArrow:apply()
    local shield = GAME_OBJECT.upgrades.activeList['as']
    if shield and shield.aeonButton then
        shield.aeonButton.goldArrowCount = self.modifiers[self.lvl]
    end
end
