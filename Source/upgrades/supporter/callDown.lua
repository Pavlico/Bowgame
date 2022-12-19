import 'CoreLibs/graphics.lua'
import 'CoreLibs/sprites'
import 'CoreLibs/animation'
import 'CoreLibs/animator'
import 'CoreLibs/crank'
import 'CoreLibs/frameTimer'
import 'CoreLibs/timer'
import 'upgrades/upgrades'
class('CallDown').extends(Upgrade)
function CallDown:init(active)
    self.id = "cd"
    self.upgradeType = "Support"
    self.lvl = nil
    self.active = active
    self.name = "Call Down"
    self.description = "Calls support from air, cut the rope with arrow to drop stone that will damage enemies. Deals 1dmg, cd 20 sec"
    self.image = "images/upgrades/rainofarrows"
end