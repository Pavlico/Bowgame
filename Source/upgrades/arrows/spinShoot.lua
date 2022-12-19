import 'CoreLibs/graphics.lua'
import 'CoreLibs/sprites'
import 'CoreLibs/animation'
import 'CoreLibs/animator'
import 'CoreLibs/crank'
import 'CoreLibs/frameTimer'
import 'CoreLibs/timer'
import 'upgrades/upgrades'
class('SpinShoot').extends(Upgrade)
function SpinShoot:init(active)
    self.id = "ss"
    self.upgradeType = "Arrow"
    self.lvl = nil
    self.active = active
    self.name = "Spin Shoot"
    self.description = "Press down button to fire, fires arrow that is curved to the top, pierces monsters"
    self.image = "images/upgrades/rainofarrows"
end