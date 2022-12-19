import 'CoreLibs/graphics.lua'
import 'CoreLibs/sprites'
import 'CoreLibs/animation'
import 'CoreLibs/animator'
import 'CoreLibs/crank'
import 'CoreLibs/frameTimer'
import 'CoreLibs/timer'
import 'upgrades/upgrades'
class('RepairTeam').extends(Upgrade)
function RepairTeam:init(active)
    self.id = "rt"
    self.upgradeType = "Tower"
    self.lvl = nil
    self.active = active
    self.name = "Repair Team"
    self.description = "After each round team will repair your tower for x hp"
    self.image = "images/upgrades/rainofarrows"
end