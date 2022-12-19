import 'CoreLibs/graphics.lua'
import 'CoreLibs/sprites'
import 'CoreLibs/animation'
import 'CoreLibs/animator'
import 'CoreLibs/crank'
import 'CoreLibs/frameTimer'
import 'CoreLibs/timer'
import 'upgrades/upgrades'
class('HeavensGrace').extends(Upgrade)
function HeavensGrace:init(active)
    self.id = "hg"
    self.upgradeType = "Support"
    self.lvl = nil
    self.active = active
    self.name = "Heaven's Grace"
    self.description = "All enemies in randomly affected area will have -1hp (will not KO them). Area:20 range, cd:25 sec, active time:5 sec"
    self.image = "images/upgrades/rainofarrows"
end