import 'CoreLibs/graphics.lua'
import 'CoreLibs/sprites'
import 'CoreLibs/animation'
import 'CoreLibs/animator'
import 'CoreLibs/crank'
import 'CoreLibs/frameTimer'
import 'CoreLibs/timer'
import 'upgrades/upgrades'
import 'upgrades/generic/GenericWisp'

local gfx = playdate.graphics
local pd = playdate

local wispTable, result = gfx.imagetable.new("images/upgrades/generic/oakWisp/oakWisp")
local wispTableAnimation = gfx.animation.loop.new(500, wispTable)
local destroyTable, result = gfx.imagetable.new("images/upgrades/generic/oakWisp/destroyOakWisp")
local destroyAnimation = gfx.animation.loop.new(100, destroyTable)
local smallOak, result = gfx.imagetable.new("images/upgrades/generic/oakWisp/smallOakWisp")
local smallOakAnimation = gfx.animation.loop.new(100, smallOak)

local existingButtonSprite = nil

class('OakWisp').extends(Upgrade)
function OakWisp:init(active, lvl)
    self.id = "ow"
    self.upgradeType = "abilites"
    self.lvl = lvl
    self.lvlShop  = lvl
    self.longDescription = "Destroying Oak Wisp fires two vertical projectiles (up and down). Cd 50 sec"
    self.active = active
    self.name = "Aeon Shield"
    self.descriptionLvlOne = "Destroying Oak Wisp fires two vertical projectiles (up and down). Cd 50 sec"
    self.descriptionLvlTwo = "Destroying Oak Wisp fires two vertical projectiles (up and down). Cd 40 sec"
    self.descriptionLvlThree = "Destroying Oak Wisp fires two vertical projectiles (up and down). Cd 20 sec"
    self.description = self.descriptionLvlOne
    self.image = "images/upgrades/generic/oakWisp/OakWispIcon.png"
    self.modifiers = {7}
    self.defaultCooldown = 40
    self.cooldown = self.defaultCooldown - COOLDOWN_MODIFIER * self.defaultCooldown
    self.cost = {1, 2, 3}
end

function OakWisp:apply()
    if existingButtonSprite == nil then
        existingButtonSprite = OakWispAbility(self.modifiers[self.lvl], self.cooldown)
    end
    
end

class('OakWispAbility').extends(GenericWispAbility)
function OakWispAbility:init()
    OakWispAbility.super.init(self)
    self.currentAnimation = wispTableAnimation
    self.lineThickness = 6
    self.destroyAnimation = destroyAnimation
    self:setCollidesWithGroups({COLLISION_GROUPS.arrow, COLLISION_GROUPS.enemies})
    self.bang = false
    self:moveTo(170, 360)
    self:add()
end

function OakWispAbility:update()
    OakWispAbility.super.update(self)
    self:setImage(self.currentAnimation:image())
end

function OakWispAbility:applyUpgrade()
    self.startDraw = true
    self:fire()
end

function OakWispAbility:fire()
    local function fire()
        SmallOak(self.x, self.y - 10, -1.8)
        SmallOak(self.x, self.y + 10, -1.2)
    end
    pd.timer.new(300, fire)
    
    
end

class('SmallOak').extends(gfx.sprite)
function SmallOak:init(x, y, direction)
    SmallOak.super.init(self)
    self.animation = smallOakAnimation
    self.direction = direction
    self.hit = false
    self:setImage(self.animation:image())
    self:moveTo(x,y)
    self:setCollideRect(0,0,12,12)
    self:setTag(HERO_PROJECTILE_TAG)
    self:setGroups(COLLISION_GROUPS.arrow)
    self:setCollidesWithGroups({COLLISION_GROUPS.ground, COLLISION_GROUPS.buttons})
    local function remove()
        self:remove()
    end
    pd.timer.new(5000, remove)
    self:add()
end

function SmallOak:update()
    SmallOak.super.update(self)
    self:setImage(self.animation:image())
    self:moveBy(1, self.direction*1.5)
end

function SmallOak:removeOnHit()

end