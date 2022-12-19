import 'CoreLibs/graphics.lua'
import 'CoreLibs/sprites'
import 'CoreLibs/animation'
import 'CoreLibs/animator'
import 'CoreLibs/crank'
import 'CoreLibs/frameTimer'
import 'CoreLibs/timer'
import 'upgrades/upgrades'
class('FrostArrows').extends(Upgrade)
function FrostArrows:init(active)
    self.id = "fa"
    self.upgradeType = "Arrow"
    self.lvl = nil
    self.active = active
    self.name = "Frost Arrows"
    self.description = "Arrows slows enemies for 50% of their movement"
    self.image = "images/upgrades/rainofarrows"
end