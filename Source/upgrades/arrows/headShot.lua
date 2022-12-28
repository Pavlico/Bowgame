import 'CoreLibs/graphics.lua'
import 'CoreLibs/sprites'
import 'CoreLibs/animation'
import 'CoreLibs/animator'
import 'CoreLibs/crank'
import 'CoreLibs/frameTimer'
import 'CoreLibs/timer'
import 'upgrades/upgrades'
class('HeadShot').extends(Upgrade)
function HeadShot:init(active, lvl)
    self.id = "hs"
    self.upgradeType = "Arrow"
    self.lvl = lvl
    self.lvlShop  = lvl
    self.active = active
    self.name = "HeadShot"
    self.descriptionLvlOne = "Arrow has 10% chance to deal 1 additional"
    self.descriptionLvlTwo = "Arrow has 20% chance to deal 1 additional"
    self.descriptionLvlThree = "Arrow has 30% chance to deal 1 additional"
    self.description = self.descriptionLvlOne
    self.image = "images/upgrades/rainofarrows"
end