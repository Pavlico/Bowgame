import 'CoreLibs/graphics.lua'
import 'CoreLibs/sprites'
import 'CoreLibs/animation'
import 'CoreLibs/animator'
import 'CoreLibs/crank'
import 'CoreLibs/frameTimer'
import 'CoreLibs/timer'
import 'upgrades/upgrades'
class('RangeShot').extends(Upgrade)
function RangeShot:init(active, lvl)
    self.id = "rs"
    self.upgradeType = "Arrow"
    self.lvl = lvl
    self.lvlShop  = lvl
    self.active = active
    self.name = "Range Shot"
    self.descriptionLvlOne = "Deal 1 additional damage when target is 500 range away"
    self.descriptionLvlTwo = "Deal 2 additional damage when target is 500 range away"
    self.descriptionLvlThree = "Deal 3 additional damage when target is 400 range away, wont lose streak when arrows fall more then 400 range"
    self.description = self.descriptionLvlOne
    self.image = "images/upgrades/rainofarrows"
end