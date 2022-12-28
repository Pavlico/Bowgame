import 'CoreLibs/graphics.lua'
import 'CoreLibs/sprites'
import 'CoreLibs/animation'
import 'CoreLibs/animator'
import 'CoreLibs/crank'
import 'CoreLibs/frameTimer'
import 'CoreLibs/timer'
import 'upgrades/upgrades'
class('QuickeningSliver').extends(Upgrade)
function QuickeningSliver:init(active, lvl)
    self.id = "qs"
    self.upgradeType = "hero"
    self.lvl = lvl
    self.lvlShop  = lvl
    self.active = active
    self.name = "Quickening Sliver"
    self.descriptionLvlOne = "Your lift moves 10% faster, arrows reload 5% faster"
    self.descriptionLvlTwo = "Your lift moves 20% faster, arrows reload 10% faster"
    self.descriptionLvlThree = "Your lift moves 30% faster, arrows reload 15% faster"
    self.description = self.descriptionLvlOne
    self.image = "images/upgrades/rainofarrows"
end