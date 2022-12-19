import 'CoreLibs/graphics.lua'
import 'CoreLibs/sprites'
import 'CoreLibs/animation'
import 'CoreLibs/animator'
import 'CoreLibs/crank'
import 'CoreLibs/frameTimer'
import 'CoreLibs/timer'
import 'upgrades/upgrades'
class('DoubleShoot').extends(Upgrade)
function DoubleShoot:init(active)
    self.id = "da"
    self.upgradeType = "Arrow"
    self.lvl = nil
    self.active = active
    self.name = "Double Shoot"
    self.description = "Shoots additional arrow with half of the power"
    self.image = "images/upgrades/rainofarrows"
end