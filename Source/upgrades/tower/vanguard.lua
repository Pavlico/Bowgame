import 'CoreLibs/graphics.lua'
import 'CoreLibs/sprites'
import 'CoreLibs/animation'
import 'CoreLibs/animator'
import 'CoreLibs/crank'
import 'CoreLibs/frameTimer'
import 'CoreLibs/timer'
import 'upgrades/upgrades'
class('Vanguard').extends(Upgrade)
function Vanguard:init(active, lvl)
    self.id = "vg"
    self.upgradeType = "Tower"
    self.lvl = lvl
    self.lvlShop  = lvl
    self.active = active
    self.name = "Vanguard"
    self.descriptionLvlOne = "Your ladder gets a shield that can block up to 10 damage. Counter resets on each wave"
    self.descriptionLvlTwo = "Your ladder gets a shield that can block up to 15 damage. Counter resets on each wave"
    self.descriptionLvlThree = "Your ladder gets a shield that can block up to 25 damage. Counter resets on each wave"
    self.description = self.descriptionLvlOne
    self.image = "images/upgrades/rainofarrows"
end