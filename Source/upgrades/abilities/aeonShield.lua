import 'CoreLibs/graphics.lua'
import 'CoreLibs/sprites'
import 'CoreLibs/animation'
import 'CoreLibs/animator'
import 'CoreLibs/crank'
import 'CoreLibs/frameTimer'
import 'CoreLibs/timer'
import 'upgrades/upgrades'

local gfx = playdate.graphics
local pd = playdate

local buttonShieldTable, result = gfx.imagetable.new("images/upgrades/aeonShield/buttonShield")
local buttonShieldAnimation = gfx.animation.loop.new(500, buttonShieldTable)
local buttonShieldActivateTable, result = gfx.imagetable.new("images/upgrades/aeonShield/buttonShieldActivate")
local buttonShieldActivateAnimation = gfx.animation.loop.new(50, buttonShieldActivateTable)
local buttonShieldShowTable, result = gfx.imagetable.new("images/upgrades/aeonShield/buttonShieldShow")
local buttonShieldShowAnimation = gfx.animation.loop.new(100, buttonShieldShowTable)
local buttonShieldHideTable, result = gfx.imagetable.new("images/upgrades/aeonShield/buttonShieldHide")
local buttonShieldHideAnimation = gfx.animation.loop.new(100, buttonShieldHideTable)
local aeonBallTable, result = gfx.imagetable.new("images/upgrades/aeonShield/aeonArrow/aeonBall")
local aeonBallAnimation = gfx.animation.loop.new(50, aeonBallTable)
local aeonProjectileTable, result = gfx.imagetable.new("images/upgrades/aeonShield/aeonArrow/aeonArrow")
local aeonProjectileAnimation = gfx.animation.loop.new(50, aeonProjectileTable)
local aeonExplosionTable, result = gfx.imagetable.new("images/upgrades/aeonShield/aeonArrow/aeonExplode")
-- Aeon Device ground unit (upgrades.txt): frames 1-6 rise out of the ground, 6-9 charge up
-- to fire (300ms total, the shot fires exactly on frame 9), 9-10 finishes the fire pose
-- quickly, and 6-1 plays in reverse to hide the device once it's done firing.
local aeonDeviceTable, result = gfx.imagetable.new("images/upgrades/aeonShield/aeonArrow/aeonsDevice")
local AEON_DEVICE_HIDDEN_FRAME = 1
local AEON_DEVICE_IDLE_FRAME = 6
local AEON_DEVICE_CHARGE_END_FRAME = 9
local AEON_DEVICE_LAST_FRAME = 10
local AEON_DEVICE_RISE_FRAME_MS = 100
local AEON_DEVICE_CHARGE_FRAME_MS = 100 -- 6->9 is 3 steps @ 100ms = 300ms total
local AEON_DEVICE_FIRE_FRAME_MS = 100
local AEON_DEVICE_SHOT_GAP_MS = 3000 -- waits at frame 6 between shots
local shield = gfx.image.new("images/upgrades/aeonShield/active")
local fadedShield = shield:fadedImage(0.4, playdate.graphics.image.kDitherTypeBayer8x8)
local shieldDmg, result = gfx.imagetable.new("images/upgrades/aeonShield/barrier")
local size = shieldDmg:getLength()
for i=1,size do 
    local img = shieldDmg:getImage(i)
    shieldDmg:setImage(i, img:fadedImage(0.3, playdate.graphics.image.kDitherTypeBayer8x8))
end

buttonShieldShowAnimation.shouldLoop = false
buttonShieldHideAnimation.shouldLoop = false
buttonShieldActivateAnimation.shouldLoop = false

local existingButtonSprite = nil

class('AeonShield').extends(Upgrade)
function AeonShield:init()
    self.id = "as"
    self.upgradeType = "abilites"
    self.longDescription = "Create barrier that blocks dmg for 7 sec. Activate with button under the tower. Cd 40 sec"
    self.name = "Aeon Shield"
    self.description = "Create barrier that blocks dmg for 3 sec. Activates on hitting button that shows down."
    self.image = "images/upgrades/aeonShield/aeonShieldIcon.png"
    self.modifiers = 7 -- time in s
    self.defaultCooldown = 40
    self.cooldown = self.defaultCooldown - COOLDOWN_MODIFIER * self.defaultCooldown
    self.active = false
    self.aeonButton = nil
end

function AeonShield:apply()
    self.aeonButton = ButtonShield(self.modifiers, self.cooldown)
end

function AeonShield:disable()
    self.aeonButton:disable()
end

function AeonShield:enable()
    self.aeonButton:enable()
end

class('AeonShieldSprite').extends(gfx.sprite)
function AeonShieldSprite:init(modifier)
    AeonShieldSprite.super.init(self)
    self:setCollideRect(0,0,60,380)
    self:moveTo(0,0)
    self:setGroups({COLLISION_GROUPS.aeon_shield})
    self:setCollidesWithGroups({COLLISION_GROUPS.projectiles, COLLISION_GROUPS.destroyable_projectiles})
    self.modifier = modifier
    self.activeSprite = AeonActiveSprite()
    function removeSelf()
        self.activeSprite:remove()
        self:remove()
    end
    pd.timer.new(self.modifier * 1000, removeSelf)
    self:add()
end

function AeonShieldSprite:update()
    AeonShieldSprite.super.update(self)
    local overlappingSprites =  self:overlappingSprites()
    for i = 1, #overlappingSprites do
        local currentClass = overlappingSprites[i].className
        if currentClass == PROJECTILE_CLASS then
            local y = overlappingSprites[i].y
            overlappingSprites[i]:remove()
            AeonDmgSprite(y)
        end
    end
end

class('AeonActiveSprite').extends(gfx.sprite)
function AeonActiveSprite:init()
    AeonActiveSprite.super.init(self)
    self:setImage(fadedShield)
    self:moveTo(25,30)
    self:add()
end

function AeonActiveSprite:update()
    AeonActiveSprite.super.update(self)
    if self.y > 380 then
        self:moveTo(25, 30)
    end
    self:moveBy(0,6)
end

class('AeonDmgSprite').extends(gfx.sprite)
function AeonDmgSprite:init(y)
    AeonDmgSprite.super.init(self)
    local shieldDmgAnimation = gfx.animation.loop.new(30, shieldDmg)
    shieldDmgAnimation.shouldLoop = false
    self.currentAnimation = shieldDmgAnimation
    self.currentAnimation.frame = 1
    self.currentAnimation.pause = true
    self:setImage(self.currentAnimation:image())
    self:moveTo(50,y)
    function removeSelf()
        self:remove()
    end
    pd.timer.new(30*self.currentAnimation.endFrame, removeSelf)
    self:add()
end

function AeonDmgSprite:update()
    AeonDmgSprite.super.update(self)
    self:setImage(self.currentAnimation:image())
end

class('ButtonShield').extends(gfx.sprite)
function ButtonShield:init(modifier, cooldown)
    ButtonShield.super.init(self)
    self.standingAnimation = buttonShieldAnimation
    self.showAnimation = buttonShieldShowAnimation
    self.hideAnimation = buttonShieldHideAnimation
    self.activateAnimation = buttonShieldActivateAnimation
    self.currentAnimation = self.showAnimation
    self:resetAnimations()
    self.modifier = modifier
    self.activated = false
    self.cooldown = cooldown
    self:moveTo(80, 365)
    self:setGroups({COLLISION_GROUPS.buttons})
    self:setCollidesWithGroups({COLLISION_GROUPS.arrow})
    self:setCollideRect(15, 10, 10, 22)
    self:setImage(self.showAnimation:image())
    self.aeonArrow = 0
    -- Aeon Replenish / Aeon Time Stone shield-upgrade hooks (0/false = not equipped).
    self.replenishArrows = false
    self.timeStoneBonus = 0
    self.goldArrowCount = 0
    self.btimer = nil
    self:add()
    
end

function ButtonShield:resetAnimations()
    self.showAnimation.frame = self.showAnimation.startFrame
    self.hideAnimation.frame = self.hideAnimation.startFrame
end

function ButtonShield:enable()
    self:setCollideRect(15, 10, 10, 22)
    self.currentAnimation = self.showAnimation
    self.showAnimation.frame = self.showAnimation.startFrame
end
function ButtonShield:disable()
    self:clearCollideRect()
    self.currentAnimation = self.hideAnimation
    self.hideAnimation.frame = self.hideAnimation.startFrame
end

function ButtonShield:update()
    ButtonShield.super.update(self)
    if self.currentAnimation == self.showAnimation and self.showAnimation.frame == self.showAnimation.endFrame then
        self.currentAnimation = self.standingAnimation
    end
    if self.currentAnimation == self.activateAnimation and self.activateAnimation.frame == self.activateAnimation.endFrame then
        self.hideAnimation.frame = self.hideAnimation.startFrame
        self.currentAnimation = self.hideAnimation
    end
    if self.currentAnimation == self.hideAnimation and self.hideAnimation.frame == self.hideAnimation.endFrame then
        self:clearCollideRect()
    end
    self:setImage(self.currentAnimation:image())
    local overlappingSprites =  self:overlappingSprites()
    for i = 1, #overlappingSprites do
        local currentClass = overlappingSprites[i].className
        if currentClass == ARROW_CLASS and self.activated == false then
            self:trigger()
        end
    end
end

-- Activates the shield barrier, plus Aeon Arrow / Aeon Replenish if equipped.
-- Pulled out of the arrow-hit check above so a debug key can also fire it directly for
-- fast ability testing (see DEBUG_TEST_LOADOUT in game.lua).
function ButtonShield:trigger()
    if self.activated then return end
    self.currentAnimation = self.activateAnimation
    self.activateAnimation.frame = self.activateAnimation.startFrame
    self.activated = true
    self:clearCollideRect()
    if self.goldArrowCount and self.goldArrowCount > 0 and GAME_OBJECT and GAME_OBJECT.hero then
        GAME_OBJECT.hero.coinValue = self.goldArrowCount
        GAME_OBJECT.hero:fillQuiver("coin")
    end
    if self.replenishArrows and GAME_OBJECT and GAME_OBJECT.hero then
        GAME_OBJECT.hero:fillQuiver(GAME_OBJECT.hero.quiverKind)
    end
    local self_ = self
    local function startShield()
        AeonShieldSprite(self_.modifier + (self_.timeStoneBonus or 0))
        if self_.aeonArrow > 0 then
            self_:fireAeonDevice(self_.aeonArrow)
        end
    end
    local function showButton()
        self_:setCollideRect(15, 10, 10, 22)
    end
    pd.timer.new(600, startShield)
    pd.timer.new(self.cooldown * 1000, showButton)
end

-- Aeon Device is tied to the Aeon Arrow upgrade; it appears whenever the shield button
-- is triggered while Aeon Arrow is enabled.
function ButtonShield:fireAeonDevice(count)
    if not count or count <= 0 then return end
    AeonDeviceSprite(count)
end

function ButtonShield:aeonArrows(count)
    local function spawnBall()
        EnergyBall()
    end

    -- The very first Aeon ball waits a full 4 seconds before launching.
    local function startRepeating()
        self.btimer = pd.timer.keyRepeatTimerWithDelay(4000, 4000, spawnBall)
    end
    pd.timer.new(4000, startRepeating)

    local function remove()
        if self.btimer then
            self.btimer:remove()
            self.btimer = nil
        end
    end
    pd.timer.new(4000 * math.max(1, count) + 4000, remove)
end

class('EnergyBall').extends(gfx.sprite)
function EnergyBall:init()
    EnergyBall.super.init(self)
    local function remove()
        self:remove()
    end
    pd.timer.new(6000, remove)
    self:setImage(aeonBallAnimation:image())
    self:moveTo(119, 367)
    self:setCollideRect(3,-3,14,18)
    self:setGroups({COLLISION_GROUPS.wisp})
    self:setCollidesWithGroups({COLLISION_GROUPS.arrow})
    self.touched = false
    self:add()
end

function EnergyBall:update()
    EnergyBall.super.update(self)
    self:moveBy(0,-3)
    self:setImage(aeonBallAnimation:image())
    local overlappingSprites = self:overlappingSprites()
    for i = 1, #overlappingSprites do
        local currentClass = overlappingSprites[i].className
        -- DOUBLE CHECK: fire-up ball collision path
        -- This branch is for the aeon ball touching an arrow and converting into an aeon projectile.
        -- The arrow must be removed immediately; this is not the launch path.
        if currentClass == ARROW_CLASS and self.touched == false then
            self.touched = true
            local arrow = overlappingSprites[i]
            local hitX = self.x
            local hitY = arrow.y
            self:remove()
            if arrow then
                arrow:remove()
            end
            -- DOUBLE CHECK: impact effect only
            -- AeonExplode is the impact explosion, not the launch action.
            AeonExplode(hitX, hitY)
            AeonProjectile(hitX, hitY)
            return
        end
    end
end

class('AeonProjectile').extends(gfx.sprite)
function AeonProjectile:init(x,y)
    AeonProjectile.super.init(self)
    self:setCollideRect(15,0,20,22)
    self:setGroups(COLLISION_GROUPS.arrow)
    self:setCollidesWithGroups({COLLISION_GROUPS.enemies})
    self:setTag(HERO_SPECIAL_PROJECTILE_TAG)
    self:moveTo(x,y +2)
    self:setImage(aeonProjectileAnimation:image())
    self.speed = 8
    local function remove()
        self:remove()
    end
    pd.timer.new(2600, remove)
    self:add()
end
function AeonProjectile:update()
    AeonProjectile.super.update(self)
    self:moveBy(self.speed, 0)
    self:setImage(aeonProjectileAnimation:image())

    local overlappingSprites = self:overlappingSprites()
    for i = 1, #overlappingSprites do
        local other = overlappingSprites[i]
        if other and other:getTag() == ENEMY_TAG and other.hit == false then
            other.hit = true
            other.health = other.health - 1
            if other.health <= 0 then
                other:triggerDeath()
                if GAME_OBJECT then
                    GAME_OBJECT.score = (GAME_OBJECT.score or 0) + (other.scoreValue or 0) + (GAME_OBJECT.streakValue or 0)
                end
            else
                other.damaged = true
            end
        end
    end
    self.hit = false
end

function AeonProjectile:removeOnHit()
end

-- Aeon Device's ground unit. Rises out of the ground (1->6), then repeatedly charges up
-- (6->9, firing an aeon ball on frame 9), finishes the pose (9->10), and waits at frame 6
-- for the gap between shots -- until it has fired `count` balls, then hides (6->1).
class('AeonDeviceSprite').extends(gfx.sprite)
function AeonDeviceSprite:init(count)
    AeonDeviceSprite.super.init(self)
    self.shotsRemaining = math.max(0, tonumber(count) or 0)
    self.frame = AEON_DEVICE_HIDDEN_FRAME
    self:moveTo(122, 360)
    self:setImage(aeonDeviceTable:getImage(self.frame))
    self:add()
    self:rise()
end

-- Steps self.frame one at a time from `from` to `to` (inclusive, either direction),
-- waiting `stepMs` between frames, then calls onDone.
function AeonDeviceSprite:stepFrames(from, to, stepMs, onDone)
    local self_ = self
    self.frame = from
    self:setImage(aeonDeviceTable:getImage(self.frame))
    if from == to then
        if onDone then onDone() end
        return
    end
    local step = (to > from) and 1 or -1
    local function advance()
        self_.frame = self_.frame + step
        self_:setImage(aeonDeviceTable:getImage(self_.frame))
        if self_.frame == to then
            if onDone then onDone() end
        else
            pd.timer.new(stepMs, advance)
        end
    end
    pd.timer.new(stepMs, advance)
end

-- Step 1: on button hit, start showing the device from the ground.
function AeonDeviceSprite:rise()
    self:stepFrames(AEON_DEVICE_HIDDEN_FRAME, AEON_DEVICE_IDLE_FRAME, AEON_DEVICE_RISE_FRAME_MS, function()
        self:delayThenFire()
    end)
end

-- Step 2: when the rise finishes, delay 3 seconds, then run the fire animation and
-- fire a ball on image 9.
function AeonDeviceSprite:delayThenFire()
    local self_ = self
    pd.timer.new(AEON_DEVICE_SHOT_GAP_MS, function()
        self_:fireBall()
    end)
end

function AeonDeviceSprite:fireBall()
    local self_ = self
    self:stepFrames(AEON_DEVICE_IDLE_FRAME, AEON_DEVICE_CHARGE_END_FRAME, AEON_DEVICE_CHARGE_FRAME_MS, function()
        -- Fire exactly one ball on frame 9.
        EnergyBall()
        self_.shotsRemaining = self_.shotsRemaining - 1

        self_:stepFrames(AEON_DEVICE_CHARGE_END_FRAME, AEON_DEVICE_LAST_FRAME, AEON_DEVICE_FIRE_FRAME_MS, function()
            self_.frame = AEON_DEVICE_IDLE_FRAME
            self_:setImage(aeonDeviceTable:getImage(self_.frame))
            self_:holdThenDecide()
        end)
    end)
end

-- Step 3: hold 3 seconds. If no shots remain (this was the last ball for this device's
-- level), start the hide animation and finish the cycle. Otherwise (step 4) fire the
-- next ball, repeating the hold-then-decide step until all shots have been fired.
function AeonDeviceSprite:holdThenDecide()
    local self_ = self
    pd.timer.new(AEON_DEVICE_SHOT_GAP_MS, function()
        if self_.shotsRemaining > 0 then
            self_:fireBall()
        else
            self_:hide()
        end
    end)
end

function AeonDeviceSprite:hide()
    self:stepFrames(AEON_DEVICE_IDLE_FRAME, AEON_DEVICE_HIDDEN_FRAME, AEON_DEVICE_RISE_FRAME_MS, function()
        self:remove()
    end)
end

class('AeonFireUp').extends(gfx.sprite)
function AeonFireUp:init(x,y)
    AeonFireUp.super.init(self)
    self.aeonFireTableAnimation = gfx.animation.loop.new(100, aeonExplosionTable)
    self.aeonFireTableAnimation.shouldLoop = false
    self:moveTo(x, y)
    self:setImage(self.aeonFireTableAnimation:image())
    local function remove()
        self:remove()
    end
    pd.timer.new(100 * aeonExplosionTable:getLength(), remove)
    self:add()
end
function AeonFireUp:update()
    AeonFireUp.super.update(self)
    self:setImage(self.aeonFireTableAnimation:image())
end

class('AeonExplode').extends(gfx.sprite)
function AeonExplode:init(x,y)
    AeonExplode.super.init(self)
    self.aeonExplodeTableAnimation = gfx.animation.loop.new(60, aeonExplosionTable)
    self.aeonExplodeTableAnimation.shouldLoop = false
    self:moveTo(x, y)
    self:setImage(self.aeonExplodeTableAnimation:image())
    local function remove()
        self:remove()
    end
    pd.timer.new(60 * aeonExplosionTable:getLength(), remove)
    self:add()
end
function AeonExplode:update()
    AeonExplode.super.update(self)
    self:setImage(self.aeonExplodeTableAnimation:image())
end