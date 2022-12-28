import 'CoreLibs/graphics.lua'
import 'CoreLibs/sprites'
import 'CoreLibs/animation'
import 'CoreLibs/animator'
import 'CoreLibs/crank'
import 'CoreLibs/frameTimer'
import 'CoreLibs/timer'
import 'upgrades/upgrades'
class('MeduzaArrows').extends(Upgrade)
function MeduzaArrows:init(active, lvl)
    self.id = "ma"
    self.upgradeType = "Arrow"
    self.lvl = lvl
    self.lvlShop  = lvl
    self.active = active
    self.name = "Meduza's Arrows"
    self.descriptionLvlOne = "If hit kills the creep, turns it into stone that falls down, dealing 1 dmg to next monster it falls into"
    self.descriptionLvlTwo = "If hit kills the creep, turns it into stone that falls down, dealing 2 dmg to next monster it falls into"
    self.descriptionLvlThree ="If hit kills the creep, turns it into stone that falls down, dealing 3 dmg to next monster it falls into"
    self.description = self.descriptionLvlOne
    self.image = "images/upgrades/bulletBarrage"
end