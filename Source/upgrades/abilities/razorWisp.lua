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

local razorWispTable, result = gfx.imagetable.new("images/upgrades/razorWisp/razorWisp")
local razorWispAnimation = gfx.animation.loop.new(75, razorWispTable)
local walkTable, result = gfx.imagetable.new("images/upgrades/razorWisp/walk")
local walkAnimation = gfx.animation.loop.new(100, walkTable)
local castTable, result = gfx.imagetable.new("images/upgrades/razorWisp/cast")
local castAnimation = gfx.animation.loop.new(100, castTable)
local jumpbackTable, result = gfx.imagetable.new("images/upgrades/razorWisp/jumpback")
local jumpAnimation = gfx.animation.loop.new(100, jumpbackTable)
local ladderTable, result = gfx.imagetable.new("images/upgrades/razorWisp/ladder")
local ladderAnimation = gfx.animation.loop.new(100, ladderTable)
local ladderBackTable, result = gfx.imagetable.new("images/upgrades/razorWisp/ladderBack")
local ladderBackAnimation = gfx.animation.loop.new(100, ladderBackTable)
local fireSpinTable, result = gfx.imagetable.new("images/upgrades/razorWisp/fireSpin")
local fireSpinAnimation = gfx.animation.loop.new(40, fireSpinTable)
local indicatorTable, result = gfx.imagetable.new("images/upgrades/bulletStorm/crankIndicator")
local indicatorAnimation = gfx.animation.loop.new(200, indicatorTable)

walkAnimation.shouldLoop = false
-- castAnimation.shouldLoop = tr
jumpAnimation.shouldLoop = false
ladderAnimation.shouldLoop = false
ladderBackAnimation.shouldLoop = false
local wispLocalization = nil
class('RazorWisp').extends(Upgrade)
function RazorWisp:init(active, lvl)
    self.id = "rw"
    self.upgradeType = "abilites"
    self.lvl = lvl
    self.lvlShop  = lvl
    self.active = active
    self.name = "Razor Wisp"
    self.descriptionLvlOne = "Release wisp that deals 1 damage on touch. Plan his movement with crank. Has 2 moves. To use press DOWN. Cooldown: 20sec"
    self.descriptionLvlTwo = "Release wisp that deals 1 damage on touch. Plan his movement with crank. Has 3 moves. To use press DOWN. Cooldown: 20sec"
    self.descriptionLvlThree = "Release wisp that deals 1 damage on touch. Plan his movement with crank. Has 4 moves To use press DOWN. Cooldown: 20sec"
    self.description = self.descriptionLvlOne
    self.image = "images/upgrades/razorWisp/razorWispIcon.png"
    self.ability = nil
    self.modifiers = {2,3,4}
    self.defaultCooldown = 25 * 1000
    self.cooldown = self.defaultCooldown - COOLDOWN_MODIFIER * self.defaultCooldown
end

function RazorWisp:apply()
    if self.ability == nil then
        self.ability = RazorWispAbility()
    end
    self.ability.cdTime = self.defaultCooldown - COOLDOWN_MODIFIER * self.defaultCooldown
    self.ability.fireTime = self.ability.shootDelay * self.modifiers[self.lvl]
end

function RazorWisp:disable()
    self.ability.disable = true
    self.ability:setVisible(false)
end

function RazorWisp:enable()
    self.ability.disable = false
    self.ability:setVisible(true)
end

class('RazorWispAbility').extends(gfx.sprite)
function RazorWispAbility:init()
    RazorWispAbility.super.init(self)
    self:setZIndex(100)
    self.currentAnimation = razorWispAnimation
    self.xRotation = 0
    self.maxXRotation = 20
    self.xRotationAddition = 0.5
    self.yRotation = 0
    self.yRotationAddition = 0.2
    self.zeroValue = 0
    self.isReadyMovement = true
    self.channelingStarted = false
    self.jumpBack = false
    self.jumpBackAnimator = nil
    self.currentAnimator = nil
    self.ladderUpgrade = nil
    self.shootDelay = 1200
    self.fireTime = 0
    self.hero = GAME_OBJECT.hero
    self.fireSpin = nil
    self.used = false
    self.delay = 300
    self.walkTime = 1500
    self.jumpBackTime = 600
    self.jumpBackDelay = self.jumpBackTime + self.delay
    self.walkWithDelay = self.walkTime + self.delay
    self.fireLength = 120
    self.razorLine = nil
    self.fullTime = self.fireTime + self.jumpBackDelay, self.walkWithDelay
    self.fireTimerObject = nil
    self.indicator = nil
    self.cd = true
    self.cdTime = nil
    self.disable = false
    self:add()
end

function RazorWispAbility:update()
    RazorWispAbility.super.update(self)
    if self.disable == true or GAME_OBJECT.pause == true then
        return
    end
    
    self:setImage(self.currentAnimation:image())
    if self.isReadyMovement == true then
        self:readyMovement()
    end
    if castAnimation.frame == castAnimation.endFrame then
        castAnimation.frame = 4
    end
    self:updatePoint()
    self:manageHeroMovement()
    if self.cd == true and self.hero.inAbility == false then
        self:listenForActivation()
    end
end

function RazorWispAbility:updatePoint()
    wispLocalization = pd.geometry.point.new(self.x, self.y)
end

function RazorWispAbility:fireWisp()
    local crankPosition = pd.getCrankPosition()
    local a, b = getSinACosB(crankPosition, self.fireLength)
    RazorLine(self.x, self.y, self.x + a, self.y - b)
    local lineSegment = pd.geometry.lineSegment.new(self.x, self.y, self.x + a, self.y - b)
    local overlappingInfo = gfx.sprite.querySpriteInfoAlongLine(lineSegment)
    if overlappingInfo ~= {} then
        for i = 1, #overlappingInfo do
            if overlappingInfo[i].sprite:getTag() == ENEMY_TAG or overlappingInfo[i].sprite:getTag() ==  ENEMY_BODY_DMG_TAG then
                xM, yM = overlappingInfo[i].entryPoint:unpack()
                Marker(xM, yM)
            end
        end
    end
    
    self:moveTo(self.x + a, self.y - b)
end

function RazorWispAbility:manageHeroMovement()
    if self.channelingStarted == true then
        self.channelingStarted = false
        function startCast()
            castAnimation.frame = castAnimation.startFrame
            self.hero.currentAnimation = castAnimation
            self.wispFired = true
            self.indicator = CrankIndicatorWisp()
            function fireSpin()
                function fire()
                    self:fireWisp(self.time)
                end
                function delayFirstShoot()
                    self.fireTimerObject = pd.timer.keyRepeatTimerWithDelay(self.shootDelay, self.shootDelay, fire)
                end
                pd.timer.new(self.shootDelay, delayFirstShoot)
                self.fireSpin = FireSpin(self.time)
            end
            pd.timer.new(self.delay, fireSpin)
        end
        pd.timer.new(self.walkWithDelay, startCast)   
    end
    if self.wispFired == true then
        self.wispFired = false
        function channel()
            jumpAnimation.frame = jumpAnimation.startFrame
            self.hero.currentAnimation = jumpAnimation
            self.jumpBackAnimator = gfx.animator.new(self.jumpBackTime, pd.geometry.lineSegment.new(self.hero.x, self.hero.y, self.hero.x - 40, self.hero.y),_, 300)
            self.hero:setAnimator(self.jumpBackAnimator)
            self.jumpBack = true
            self.ladderUpgrade.ladderBackAnimation.frame = self.ladderUpgrade.ladderBackAnimation.startFrame
            self.ladderUpgrade.currentAnimation = self.ladderUpgrade.ladderBackAnimation
        end        
        pd.timer.new(self.fireTime, channel)
    end
    if self.jumpBack == true then
        self.fireSpin:remove()
        self.jumpBack = false
        function startNormalControls()
            self.shade:remove()
            self.hero.currentAnimation = self.hero.standAnimation
            GAME_OBJECT:startNormalControls()
            self.fireTimerObject:remove()
            self.indicator:remove()
            self:setVisible(false)
        end
        pd.timer.new(self.jumpBackDelay, startNormalControls)
    end
end

function RazorWispAbility:readyMovement()
    self.xRotation = self.xRotation + self.xRotationAddition
    self.yRotation = self.yRotation + self.yRotationAddition
    if self.xRotation == self.maxXRotation or self.xRotation == self.zeroValue then
        self.xRotationAddition = -self.xRotationAddition
    end
    if self.xRotation == self.maxXRotation/2 then
        self.yRotationAddition = -self.yRotationAddition
    end
    self:moveTo(GAME_OBJECT.ladder.x + self.xRotation - 10, GAME_OBJECT.ladder.y - 40 + self.yRotation)
end

function RazorWispAbility:listenForActivation()
    if pd.buttonJustPressed(pd.kButtonUp) and self.channelingStarted == false and self.cd == true then
        self.shade = Shade()
        GAME_OBJECT:stopNormalControls()
        self:executeAbility()
        function activate()
            self.cd = true
            self.isReadyMovement = true
            self.channelingStarted = false
            self:setVisible(true)
        end
        pd.timer.new(self.cdTime, activate)
        self.cd = false
    end
end

function RazorWispAbility:executeAbility()
    self.isReadyMovement = false
    self.currentAnimator = gfx.animator.new(2000, pd.geometry.lineSegment.new(self.x, self.y, 70 , self.hero.y - 35, true))
    self:setAnimator(self.currentAnimator)
    self:startChanneling()
end

function RazorWispAbility:startChanneling()
    walkAnimation.frame = walkAnimation.startFrame
    self.hero.currentAnimation = walkAnimation
    self.channelingStarted = true
    self.ladderUpgrade = LadderUpgrade()
    local heroAnimator = gfx.animator.new(1500, pd.geometry.lineSegment.new(self.hero.x, self.hero.y, self.hero.x + 40, self.hero.y),_, 300)
    self.hero:setAnimator(heroAnimator)
end

class("LadderUpgrade").extends(gfx.sprite)
function LadderUpgrade:init()
    LadderUpgrade.super.init(self)
    self:setZIndex(100)
    self.currentAnimation = ladderAnimation
    self.ladderBackAnimation = ladderBackAnimation
    ladderAnimation.frame = ladderAnimation.startFrame
    self:moveTo(GAME_OBJECT.ladder.x + 16, GAME_OBJECT.ladder.y)
    self:add()
end

function LadderUpgrade:update()
    LadderUpgrade.super.update(self)
    self:setImage(self.currentAnimation:image())
    if self.currentAnimation == self.ladderBackAnimation and self.currentAnimation.frame == self.currentAnimation.endFrame then
        self:remove()
    end
end

class("FireSpin").extends(gfx.sprite)
function FireSpin:init()
    FireSpin.super.init(self)
    self.currentAnimation = fireSpinAnimation
    self:moveTo(GAME_OBJECT.hero.x , GAME_OBJECT.hero.y - 40)
    self:setZIndex(100)
    self:add()
end

function FireSpin:update()
    FireSpin.super.update(self)
    self:setImage(self.currentAnimation:image())
end

class("CrankIndicatorWisp").extends(gfx.sprite)
function CrankIndicatorWisp:init()
    CrankIndicatorWisp.super.init(self)
    self.img = gfx.image.new("images/upgrades/bulletStorm/crankIndicator")
    self:setBounds(0, 0, 700,450)
    self.active = true
    self.currentAnimation = indicatorAnimation
    self:setZIndex(101)
    self:setVisible(false)
    -- self.setAlwaysRedraw(true)
    pd.timer.new(time, remove)
    self:add()
end

function CrankIndicatorWisp:update()
    CrankIndicatorWisp.super.update(self)
    local crankPosition = pd.getCrankPosition()
    self:setVisible(true)
end

function CrankIndicatorWisp:draw()
    gfx.setLineCapStyle(gfx.kLineCapStyleRound)
    gfx.setLineWidth(1)
    gfx.setColor(gfx.kColorWhite)
    local crankPosition = pd.getCrankPosition()
    local a, b = getSinACosB(crankPosition, 45)
    local aL, bL = getSinACosB(crankPosition + 20, 16)
    local aR, bR = getSinACosB(crankPosition - 20, 16)
    gfx.fillTriangle(
        wispLocalization.x + a,
        wispLocalization.y - b,
        wispLocalization.x + aL,
        wispLocalization.y - bL,
        wispLocalization.x + aR,
        wispLocalization.y - bR
    )
    gfx.setLineWidth(2)
    gfx.setColor(gfx.kColorBlack)
    gfx.drawTriangle(
        wispLocalization.x + a,
        wispLocalization.y - b,
        wispLocalization.x + aL,
        wispLocalization.y - bL,
        wispLocalization.x + aR,
        wispLocalization.y - bR
    )
end

function getSinACosB(crankPos, radius)
    local crankRad = math.rad(crankPos)
    local a = math.sin(crankRad) * radius
    local b = math.cos(crankRad) * radius
    return a, b
end

class('RazorLine').extends(gfx.sprite)
function RazorLine:init(sX, sY, x, y)
    RazorLine.super.init(self)
    self:setZIndex(100)
    self:setBounds(0,0,700,800)
    self.sX = sX
    self.sY = sY
    self.x = x
    self.y = y
    self.fireLength = 120
    self.lineThickness = 5
    function selfRemove()
        self:remove()
    end
    pd.timer.new(50, selfRemove)
    self:add()
end

function RazorLine:draw()
    self.lineThickness = self.lineThickness -1
    gfx.setLineCapStyle(gfx.kLineCapStyleButt)
    gfx.setLineWidth(self.lineThickness)
    gfx.setColor(gfx.kColorWhite)
    gfx.drawLine(self.sX, self.sY, self.x, self.y)
end

class("Marker").extends(gfx.sprite)
function Marker:init(x,y)
    Marker.super.init(self)
    self:setZIndex(100)
    self:setSize(1,1)
    self:setTag(HERO_SPECIAL_PROJECTILE_TAG)
    self:setCollideRect(-2,-2,4,4)
    self:setGroups(COLLISION_GROUPS.arrow)
    self:setCollidesWithGroups({COLLISION_GROUPS.enemies})
    self:moveTo(x,y)
    self.hit = false
    local function removeWithDelay()
        self:remove()
    end
    pd.timer.new(50, removeWithDelay)
    self:add()
end
function Marker:removeOnHit()
end