import 'CoreLibs/graphics.lua'
import 'CoreLibs/sprites'
import 'CoreLibs/animation'
import 'CoreLibs/animator'
import 'CoreLibs/crank'
import 'CoreLibs/frameTimer'
import 'CoreLibs/timer'
import 'upgrades/upgrades'
class('RepairTeam').extends(Upgrade)
function RepairTeam:init(active, lvl)
    self.id = "rt"
    self.upgradeType = "Tower"
    self.lvl = lvl
    self.lvlShop  = lvl
    self.active = active
    self.name = "Repair Team"
    self.descriptionLvlOne = "After each wave team will repair your tower by 3%"
    self.descriptionLvlTwo = "After each wave team will repair your tower by 5%"
    self.descriptionLvlThree = "After each wave team will repair your tower by 8%"
    self.description = self.descriptionLvlOne
    self.image = "images/upgrades/rainofarrows"
end