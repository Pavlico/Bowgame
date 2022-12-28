import 'CoreLibs/graphics.lua'
import 'CoreLibs/sprites'
import 'CoreLibs/animation'
import 'CoreLibs/animator'
import 'CoreLibs/crank'
import 'CoreLibs/frameTimer'
import 'CoreLibs/timer'
import 'upgrades/upgrades'
class('HeavensGrace').extends(Upgrade)
function HeavensGrace:init(active, lvl)
    self.id = "hg"
    self.upgradeType = "Support"
    self.lvl = lvl
    self.lvlShop  = lvl
    self.active = active
    self.name = "Heaven's Grace"
    self.descriptionLvlOne = "Once each wave, randomly affected area will affect monsters with -1hp status (will not KO them). Lasts 4 sec"
    self.descriptionLvlTwo = "Once each wave, randomly affected area will affect monsters with -1hp status  (will not KO them). Lasts 6 sec"
    self.descriptionLvlThree ="Once each wave, randomly affected area will affect monsters with -1hp status  (will not KO them). Lasts 9 sec"
    self.description = self.descriptionLvlOne
    self.image = "images/upgrades/rainofarrows"
end