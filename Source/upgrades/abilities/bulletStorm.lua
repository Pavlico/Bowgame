import 'CoreLibs/graphics.lua'
import 'CoreLibs/sprites'
import 'CoreLibs/animation'
import 'CoreLibs/animator'
import 'CoreLibs/crank'
import 'CoreLibs/frameTimer'
import 'CoreLibs/timer'
import 'upgrades/upgrades'
import 'screen'

local gfx = playdate.graphics
local pd = playdate

local jumpTable, result = gfx.imagetable.new("images/upgrades/bulletStorm/jump")
local jumpAnimation = gfx.animation.loop.new(75, jumpTable)
local jumpBackTable, result = gfx.imagetable.new("images/upgrades/bulletStorm/jumpBack")
local jumpBackAnimation = gfx.animation.loop.new(75, jumpBackTable)
local fireHookTable, result = gfx.imagetable.new("images/upgrades/bulletStorm/hookFire")
local fireHookAnimation = gfx.animation.loop.new(75, fireHookTable)
local loadedHookTable, result = gfx.imagetable.new("images/upgrades/bulletStorm/loadedCanHook")
local loadedHookAnimation = gfx.animation.loop.new(500, loadedHookTable)
local loadedCantHookTable, result = gfx.imagetable.new("images/upgrades/bulletStorm/loadedCantHook")
local loadedCantHookAnimation = gfx.animation.loop.new(500, loadedCantHookTable)
local aimTargetTable, result = gfx.imagetable.new("images/upgrades/bulletStorm/aimTargetCountdown")
local aimTargetAnimation = gfx.animation.loop.new(104, aimTargetTable)
local circleTable, result = gfx.imagetable.new("images/upgrades/bulletStorm/crankCircle")
local circleAnimation = gfx.animation.loop.new(500, circleTable)
local indicatorTable, result = gfx.imagetable.new("images/upgrades/bulletStorm/crankIndicator")
local indicatorAnimation = gfx.animation.loop.new(500, indicatorTable)
local gunTable, result = gfx.imagetable.new("images/upgrades/bulletStorm/gun")
jumpAnimation.shouldLoop = false
jumpBackAnimation.shouldLoop = false
fireHookAnimation.shouldLoop = false

local crankAimTable = {}
crankAimTable[0] = 20
crankAimTable[5] = 19
crankAimTable[10] = 18
crankAimTable[15] = 17
crankAimTable[20] = 16
crankAimTable[25] = 15
crankAimTable[30] = 14
crankAimTable[35] = 13
crankAimTable[40] = 12
crankAimTable[45] = 1
crankAimTable[50] = 2
crankAimTable[55] = 3
crankAimTable[60] = 4
crankAimTable[65] = 5
crankAimTable[70] = 6
crankAimTable[75] = 7
crankAimTable[80] = 8
crankAimTable[85] = 9
crankAimTable[90] = 10
crankAimTable[95] = 11
crankAimTable[100] = 11
-- crankAimTable[105] = 11
local bulletStormAbility = nil
local hookShooter = nil
local shootTreshold = 100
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
    self.image = "images/upgrades/bulletStorm/bulletStormIcon.png"
    self.ability = nil
    self.hookShooter = nil
    self.modifiers = {3,4,5}
    self.defaultCooldown = 4 * 1000
end

function BulletStorm:apply()
    if self.ability == nil then
        self.ability = BulletStormAbility()
        self.hookShooter = HookShooter(GAME_OBJECT.hero.y)
        bulletStormAbility = self.ability
        hookShooter = self.hookShooter
    end
    self.ability.cdTime = self.defaultCooldown - COOLDOWN_MODIFIER * self.defaultCooldown - math.floor(self.modifiers[self.lvl] * 1.5)
    self.ability.shootingTime = self.ability.shootDelay * self.modifiers[self.lvl] + 400
    self.ability.timeBeforeBack = self.ability.jumpTime + self.ability.jumpDelay + self.ability.shootingTime
    self.ability.jumpTimeSum = self.ability.timeBeforeBack + self.ability.jumpBackTime + self.ability.jumpBackDelay 
end

function BulletStorm:disable()
    self.hookShooter.disable = true
    self.ability.disable = true
end

function BulletStorm:enable()
    self.hookShooter.disable = false
    self.ability.disable = false
end

class('BulletStormAbility').extends(gfx.sprite)
function BulletStormAbility:init()
    BulletStormAbility.super.init(self)
    self.activated = false
    self.cdTime = cdTime
    self.jumpStarted = false
    self.jumpTime = 1900
    self.jumpDelay = 400
    self.jumpBackTime = 700
    self.jumpBackDelay = 1000
    self.shootDelay = 500 -- change in bullet
    self.handGunAdded = false
    self.handGunObject = HandGun(self.x, self.y)
    self.aimObject = AimTarget()
    self.gunlessImg = gfx.image.new("images/upgrades/bulletStorm/withoutGun.png")
    self.crankCircleObject = CrankCircle()
    self.crankIndicatorObject = CrankIndicatorBullet()
    self.cd = true
    self.disable = false
    self:add()
end

function BulletStormAbility:update()
    BulletStormAbility.super.update(self)
    if self.disable == true then
        return
    end
    if GAME_OBJECT.pause == false and self.cd == true and GAME_OBJECT.hero.inAbility == false then
        if pd.buttonJustPressed(pd.kButtonRight) and self.cd == true and hookShooter.y > shootTreshold then
            self.shade = Shade()
            self.jumpStarted = true
            local heroY = GAME_OBJECT.hero.y
            hookShooter:changeAnimation()
            if self.hook == nil then
                self.hook = Hook()
            end
            self.hook:fire()
            self.hook.rope:fire(self.hook.y)
            GAME_OBJECT:stopNormalControls()
            self:setHeroAnimator(heroY)
            function activate()
                self.cd = true
                self:setVisible(true)
            end
            self:startJump()
            pd.timer.new(self.cdTime, activate)
            self.cd = false
        end
    end
end

function BulletStormAbility:setHeroAnimator(y)
    local arcEndMod = 0
    local jumpAnimator = gfx.animator.new(self.jumpTime, pd.geometry.arc.new(70, y, 40, 270, 95, true), pd.easingFunctions.outQuint, self.jumpDelay)
    GAME_OBJECT.hero:setAnimator(jumpAnimator)
    function jumpBack()
        self.handGunObject:setVisible(false)
        self.handGunObject.shootingTimer:remove()
        self.handGunObject.startFireing = false
        self.aimObject:setVisible(false)
        self.crankIndicatorObject:setVisible(false)
        self.crankCircleObject:setVisible(false)
        self.crankIndicatorObject.active = false
        self:startJumpBack()
        local jumpBackAnimator = gfx.animator.new(self.jumpBackTime, pd.geometry.arc.new(70, y, 40, 95, 270, false), pd.easingFunctions.linear, self.jumpBackDelay)
        GAME_OBJECT.hero:setAnimator(jumpBackAnimator)
    end
    function startNormalControls()
        self.shade:remove()
        GAME_OBJECT:startNormalControls()
    end
    function startShooting()
        self.aimObject:setVisible(true)
        self.aimObject.currentAnimation.frame = 1
        self.aimObject:moveTo(self.aimObject.x, self.aimObject.y, self.aimObject.a, self.aimObject.b)
        self.crankCircleObject:setVisible(true)
        self.crankCircleObject:moveTo(GAME_OBJECT.hero.x, GAME_OBJECT.hero.y - 5)
        self.handGunObject:setVisible(true)
        self.handGunObject:moveTo(GAME_OBJECT.hero.x + 14, GAME_OBJECT.hero.y - 3)
        self.crankIndicatorObject.active = true
        self.crankIndicatorObject:setVisible(true)
        GAME_OBJECT.hero:setImage(self.gunlessImg)
        GAME_OBJECT.hero.currentAnimation = nil
    end
    pd.timer.new(self.jumpTime + self.jumpDelay, startShooting)
    pd.timer.new(self.timeBeforeBack, jumpBack)
    pd.timer.new(self.jumpTimeSum, startNormalControls)
end

function BulletStormAbility:startJump()
    jumpAnimation.frame = jumpAnimation.startFrame
    GAME_OBJECT.hero.currentAnimation = jumpAnimation
end

function BulletStormAbility:startJumpBack()
    jumpBackAnimation.frame = jumpBackAnimation.startFrame
    GAME_OBJECT.hero.currentAnimation = jumpBackAnimation
end

function BulletStormAbility:aim()
    
end

class('HandGun').extends(gfx.sprite)
function HandGun:init()
    HandGun.super.init(self)
    self.img = gunTable:getImage(1)
    self:setImage(self.img)
    self:setVisible(false)
    self.aiming = false
    self:setZIndex(90)
    self.shootDelay = 500
    self.angle = nil
    self.shootingTimer = nil
    self.startFireing = false
    self.shootCount = 0
    self:add()
end

function HandGun:getImageNum(crankPos)
    -- 2 to 9 down by 5 down, 11 18 up by 5
    if crankPos <= 45 or crankPos >= 270 then
        return 22
    end
    if crankPos > 145 then
        return 11
    end
    crankPos = crankPos - 45
    self.angle = math.floor(crankPos / 5) * 5
    
    return crankAimTable[self.angle]
end

function HandGun:moveHand()
    imgNum = self:getImageNum(crankPos)
    self:setImage(gunTable:getImage(imgNum))
end

function HandGun:update()
    HandGun.super.update(self)
    if self:isVisible() then
        if self.startFireing == false then
            self.startFireing = true
            function fire()
                self.shootCount = self.shootCount + 1
                Bullet(self.x, self.y)
            end
            function fireFirstShoot()
                self.shootingTimer = pd.timer.keyRepeatTimerWithDelay(self.shootDelay, self.shootDelay, fire)
            end
            pd.timer.new(self.shootDelay, fireFirstShoot)
        end
        crankPos = pd.getCrankPosition()
        self:moveHand(crankPos)
    end
end

class('Bullet').extends(gfx.sprite)
function Bullet:init(x, y)
    Bullet.super.init(self)
    self:setZIndex(100)
    self:setSize(2,2)
    self:setCollideRect(-3.5,-3.5,7,7)
    self:setTag(HERO_SPECIAL_PROJECTILE_TAG)
    crankPosition = pd.getCrankPosition()
    if crankPosition < 40 or crankPosition >= 270 then
        crankPosition = 35
    end
    if crankPosition > 145 and crankPosition < 270 then
        crankPosition = 145
    end
    local crankRad = math.rad(crankPosition)
    local a = math.sin(crankRad) * 200
    local b = math.cos(crankRad) * 200
    local aH = math.sin(crankRad) * 17
    local bH = math.cos(crankRad) * 17
    self.endX = x+a
    self.endY = y-b
    self.sX = x -11 + aH
    self.sY = y - 2 - bH
    self:setGroups(COLLISION_GROUPS.arrow)
    self:setCollidesWithGroups({COLLISION_GROUPS.enemies})
    self.bang = false
    self.hit = false
    local lineSegment = pd.geometry.lineSegment.new(self.sX, self.sY, self.endX, self.endY)
    local overlappingInfo = gfx.sprite.querySpriteInfoAlongLine(lineSegment)
    if overlappingInfo ~= {} then
        for i = 1, #overlappingInfo do
            if (overlappingInfo[i].sprite:getTag() == ENEMY_TAG or overlappingInfo[i].sprite:getTag() == ENEMY_BODY_DMG_TAG) and self.bang == false then
                xM, yM = overlappingInfo[i].entryPoint:unpack()
                self.bang = true
                self:moveTo(overlappingInfo[i].entryPoint)
                BulletLine(self.sX, self.sY, xM, yM, 5)
            end
        end
    end
    function selfRemove()
        self:remove()
    end
    pd.timer.new(50, selfRemove)
    self:add()
end

function Bullet:update()
    Bullet.super.update(self)
    if self.bang == false then
        BulletLine(self.sX, self.sY, self.endX, self.endY, 5)
    end
end

class('BulletLine').extends(gfx.sprite)
function BulletLine:init(sX, sY, x, y, thick)
    BulletLine.super.init(self)
    self:setBounds(0,0,300,385)
    self.sX = sX
    self.sY = sY
    self.x = x
    self.y = y
    self.lineThickness = thick
    self:setZIndex(100)
    function selfRemove()
        self:remove()
    end
    pd.timer.new(50, selfRemove)
    self:add()
end

function BulletLine:draw()
    self.lineThickness = self.lineThickness - 1
    gfx.setLineCapStyle(gfx.kLineCapStyleButt)
    gfx.setLineWidth(self.lineThickness)
    gfx.setColor(gfx.kColorWhite)
    gfx.drawLine(self.sX, self.sY, self.x, self.y)
end

function Bullet:removeOnHit()
    local function removeWithDelay()
        self:remove()
    end
    pd.timer.new(50, removeWithDelay)
end

class('AimTarget').extends(gfx.sprite)
function AimTarget:init()
    AimTarget.super.init(self)
    self:setZIndex(100)
    self.img = gfx.image.new("images/upgrades/bulletStorm/aimTarget.png")
    self:setImage(self.img)
    self.distance = 70
    self:setVisible(false)
    self.currentAnimation = aimTargetAnimation
    self:add()

end

function AimTarget:update()
    AimTarget.super.update(self)
    local crankPosition = pd.getCrankPosition()
    if crankPosition < 40 or crankPosition >= 270 then
        crankPosition = 35
    end
    if crankPosition > 145 and crankPosition < 270 then
        crankPosition = 145
    end
    if crankPosition > 100 then
        crankPosition = crankPosition - 3
    end
    local crankRad = math.rad(crankPosition)
    self.a = math.sin(crankRad) * self.distance 
    self.b = math.cos(crankRad) * self.distance
    self.tX = GAME_OBJECT.hero.x + 4 + self.a
    self.tY = GAME_OBJECT.hero.y - 4 - self.b
    self:moveTo(self.tX, self.tY)
    self:setImage(self.currentAnimation:image())
end

class('Hook').extends(gfx.sprite)
function Hook:init()
    Hook.super.init(self)
    self:setZIndex(100)
    self.hookImg = gfx.image.new("images/upgrades/bulletStorm/hook.png")
    self.landedImg = gfx.image.new("images/upgrades/bulletStorm/hookLanded.png")
    self:setImage(self.hookImg)
    self.fadeOut = false
    self.fadedAlpha = 1
    self:add()
    self:setVisible(true)
    self.rope = Rope()
end

function Hook:update()
    Hook.super.update(self)
    if self:isVisible() == true then
        if self.animator:progress() == 1 then
            self:setImage(self.landedImg)
        end
    end
    if self.fadeOut == true then
        local image = self:getImage():fadedImage(self.fadedAlpha, 1)
        self:setImage(image)
        if self.fadedAlpha >= 0 then
            self.fadedAlpha = self.fadedAlpha - 0.1
        end
    end
end

function Hook:fire()
    self:setVisible(true)
    self:setImage(self.hookImg)
    local y = GAME_OBJECT.hero.y
    local hookAnimator = gfx.animator.new(175, pd.geometry.lineSegment.new(49, y-28, 135, y-28))
    self.animator = hookAnimator
    self:setAnimator(hookAnimator)
    function hide()
        self:setVisible(false)
        self.fadeOut = false
    end
    function fadeOut()
        self.fadeOut = true
    end
    pd.timer.new(bulletStormAbility.jumpTimeSum + 2000, hide)
    pd.timer.new(bulletStormAbility.jumpTimeSum + 1800, fadeOut)
end

class('HookShooter').extends(gfx.sprite)
function HookShooter:init(y)
    HookShooter.super.init(self)
    self:setZIndex(100)
    self.loadedHook = gfx.image.new("images/upgrades/bulletStorm/loadedHook.png")
    self.emptyHook = gfx.image.new("images/upgrades/bulletStorm/emptyHook.png")
    self.loadedHookAnimation = loadedHookAnimation
    self.fireHookAnimation = fireHookAnimation
    self.loadedCantHookAnimation = loadedCantHookAnimation
    self.currentAnimation = self.loadedHookAnimation
    self.x = 100
    self.empty = false
    self.disable = false
    self:add()
end

function HookShooter:update()
    HookShooter.super.update(self)
    self:moveTo(53, GAME_OBJECT.ladder.y - 20)
    if self.empty == true then
        self:setImage(self.emptyHook)
        return
    end
    if self.disable == true then
        self:setImage(self.loadedCantHookAnimation:image())
        return
    end

    if self.y > shootTreshold  then
        self:setImage(self.currentAnimation:image())
    else
        self:setImage(self.loadedCantHookAnimation:image())
    end
    
end

function HookShooter:changeAnimation()
    function setEmpty()
        self.empty = true
    end
    pd.timer.new(1500, setEmpty)
    function setFull()
        self.empty = false
        self.currentAnimation = self.loadedHookAnimation
    end
    pd.timer.new(bulletStormAbility.cdTime, setFull)
    self.fireHookAnimation.frame = self.fireHookAnimation.startFrame
    self.currentAnimation = self.fireHookAnimation
end

class("Rope").extends(gfx.sprite)
function Rope:init()
    Rope.super.init(self)
    self:setZIndex(100)
    self.yStartRope = GAME_OBJECT.ladder.y - 19
    self.yEndRope = GAME_OBJECT.hero.y - 28
    self:setBounds(0, 0, 150, 380)
    self:add()
end

function Rope:fire()
    self.yStartRope = GAME_OBJECT.ladder.y - 19
    self.yEndRope = GAME_OBJECT.hero.y - 29
    -- self.setAlwaysRedraw(true)
    self:setVisible(true)
    function hide()
        -- self.setAlwaysRedraw(false)
        self:setVisible(false)
    end
    pd.timer.new(bulletStormAbility.jumpTimeSum, hide)
end

function Rope:draw()
    if self:isVisible() == true then
        gfx.setLineCapStyle(gfx.kLineCapStyleRound)
        gfx.setLineWidth(1)
        gfx.setColor(gfx.kColorWhite)
        local yHand = GAME_OBJECT.hero.y - 10 
        local heroX = GAME_OBJECT.hero.x - 10
        if yHand < self.yStartRope  or heroX < 50 then
            gfx.drawLine(49, self.yStartRope  , 130, self.yEndRope)
        else
            gfx.drawLine(49, self.yStartRope , heroX + 5, yHand - 7 )
            gfx.drawLine(heroX + 5, yHand - 7 , 130, self.yEndRope)
        end
    end
end

class("CrankCircle").extends(gfx.sprite)
function CrankCircle:init(y)
    CrankCircle.super.init(self)
    self:setZIndex(100)
    self.img = gfx.image.new("images/upgrades/bulletStorm/crankCircleEmpty")
    self:setImage(self.img)
    self.currentAnimation = circleAnimation
    self:setVisible(false)
    self:add()
end
function CrankCircle:update()
    CrankCircle.super.update(self)
    local crankPosition = pd.getCrankPosition()
    if crankPosition < 35 or crankPosition > 155 then
        self:setImage(self.currentAnimation:image())
    else 
        self:setImage(self.img)
    end
end
class("CrankIndicatorBullet").extends(gfx.sprite)
function CrankIndicatorBullet:init(y)
    CrankIndicatorBullet.super.init(self)
    self:setZIndex(100)
    self.img = gfx.image.new("images/upgrades/bulletStorm/crankIndicator")
    self.active = false
    self.currentAnimation = indicatorAnimation
    self:setVisible(false)
    self:add()
end

function CrankIndicatorBullet:update()
    CrankIndicatorBullet.super.update(self)
    local crankPosition = pd.getCrankPosition()
    if crankPosition < 35 and self.active == true or crankPosition > 155 and self.active == true then
        self:setImage(self.currentAnimation:image())
        self:setVisible(true)
        local crankRad = math.rad(crankPosition)
        local a = math.sin(crankRad) * 30
        local b = math.cos(crankRad) * 30
        self:moveTo(GAME_OBJECT.hero.x + a, GAME_OBJECT.hero.y - 5 - b)
    elseif self.active == true then
        self:setVisible(false)
    end
end
