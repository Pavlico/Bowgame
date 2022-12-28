import 'CoreLibs/graphics.lua'
import 'CoreLibs/sprites'
import 'CoreLibs/animation'
import 'CoreLibs/animator'
import 'CoreLibs/crank'
import 'CoreLibs/frameTimer'
import 'CoreLibs/timer'
import 'upgrades/upgrades'
class('BulletStorm').extends(Upgrade)
function BulletStorm:init(active, lvl)
    self.id = "bs"
    self.upgradeType = "abilites"
    self.lvl = lvl
    self.lvlShop  = lvl
    self.active = active
    self.name = "Bullet Storm"
    self.descriptionLvlOne = "Fire 3 bullets, each deal 1 damage. Aim with crank. To use press RIGHT. Cooldown: 20sec"
    self.descriptionLvlTwo = "Fire 4 bullets, each deal 1 damage. Aim with crank. To use press RIGHT. Cooldown: 20sec"
    self.descriptionLvlThree = "Fire 6 bullets, each deal 1 damage. Aim with crank. To use press RIGHT. Cooldown: 20sec"
    self.description = self.descriptionLvlOne
    self.image = "images/upgrades/bulletStorm/bulletStorm.png"
end

function BulletStorm:apply()
    if existingButtonSprite ~= nil then
        existingButtonSprite:remove()
    end
end

function BulletStorm:stopCrankNormalUsage()
    GAME_OBJECT:stopCrankMovement()
    GAME_OBJECT:stopHeroArrowShoot()
end

function BulletStorm:fire()

end

function BulletStorm:changeHeroPosture()

end

function BulletStorm:aim()
    
end

class('Bullet').extends(gfx.sprite)
function Bullet:init(x,y)

end