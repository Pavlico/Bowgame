import 'CoreLibs/graphics.lua'
import 'CoreLibs/sprites'
import 'CoreLibs/animation'
import 'CoreLibs/animator'
import 'CoreLibs/crank'
import 'CoreLibs/frameTimer'
import 'CoreLibs/timer'
import 'upgrades/upgrades'
class('VampireFang').extends(Upgrade)
function VampireFang:init(active, lvl)
    self.id = "vs"
    self.upgradeType = "Arrow"
    self.lvl = lvl
    self.lvlShop  = lvl
    self.active = active
    self.name = "Vampire Fang"
    self.descriptionLvlOne = "Killing monster restores 1hp to tower"
    self.descriptionLvlTwo = "Killing monster restores 2hp to tower"
    self.descriptionLvlThree = "Killing monster restores 3hp to tower"
    self.description = self.descriptionLvlOne
    self.image = "images/upgrades/rainofarrows"
end