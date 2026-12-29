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

local moonTable, result = gfx.imagetable.new("images/upgrades/generic/crescentBeams/moon")
local moonAnimation = gfx.animation.loop.new(100, moonTable)
local crescentTable, result = gfx.imagetable.new("images/upgrades/generic/crescentBeams/crescent")
local crescentAnimation = gfx.animation.loop.new(100, crescentTable)
local castTable, result = gfx.imagetable.new("images/upgrades/generic/crescentBeams/cast")
local castAnimation = gfx.animation.loop.new(100, castTable)
local channelTable, result = gfx.imagetable.new("images/upgrades/generic/crescentBeams/channel")
local channelAnimation = gfx.animation.loop.new(100, channelTable)
local starTable, result = gfx.imagetable.new("images/upgrades/generic/crescentBeams/star")
local starAnimation = gfx.animation.loop.new(100, starTable)
local checkTable, result = gfx.imagetable.new("images/upgrades/generic/crescentBeams/check")
local checkAnimation = gfx.animation.loop.new(100, checkTable)
local beamExplosionFullTable, result = gfx.imagetable.new("images/upgrades/generic/crescentBeams/beamExplosionFull")
local beamExplosionFullAnimation = gfx.animation.loop.new(30, beamExplosionFullTable)
local beamExplosionHalfTable, result = gfx.imagetable.new("images/upgrades/generic/crescentBeams/beamExplosionHalf")
local beamExplosionHalfAnimation = gfx.animation.loop.new(30, beamExplosionHalfTable)
castAnimation.shouldLoop = false

class('CrescentBeams').extends(Upgrade)
function CrescentBeams:init(active, lvl)
    self.id = "eb"
    self.upgradeType = "generic"
    self.lvl = lvl or 1
    self.lvlShop = lvl or 1
    self.name = "Eclipse Beams"
    self.longDescription = "Invoke beams from sky, that deals damage to each enemy it goes through. Activates with UP button."
    self.descriptionLvlOne = "Invoke 2 beams from sky, that deals damage to each enemy it goes through. Activates with UP button."
    self.descriptionLvlTwo = "Invoke 3 beams from sky, that deals damage to each enemy it goes through. Activates with UP button."
    self.descriptionLvlThree = "Invoke 4 beams from sky, that deals damage to each enemy it goes through. Activates with UP button."
    self.description = self.descriptionLvlOne
    self.image = "images/upgrades/generic/crescentBeams/crescenticon.png"
    self.ability = nil
    self.modifiers = {2, 3, 4}
    self.cooldowns = {35 * 1000, 30 * 1000, 25 * 1000}
    self.cost = {2, 3, 4}
    self.active = active or false
end

function CrescentBeams:apply()
    if self.ability == nil then
        self.ability = CrescentBeamsAbility()
    end
    self.ability.checks = self.modifiers[self.lvl]
    self.ability.cdTime = self.cooldowns[self.lvl]
    self.ability.fullTime = self.ability.castTime + self.ability.checks * self.ability.checkTime 
end

function CrescentBeams:disable()
    self.ability.disable = true
    self.ability:setVisible(false)
end

function CrescentBeams:enable()
    self.ability.disable = false
    self.ability:setVisible(true)
end

class("CrescentBeamsAbility").extends(gfx.sprite)
function CrescentBeamsAbility:init()
    CrescentBeamsAbility.super.init(self)
    self.currentAnimation = crescentAnimation
    self.idleAnimation = moonAnimation
    self.crescentAnimation = crescentAnimation
    self.crescentFrame = 13
    self.cdTime = cdTime
    self.cd = true
    self.checks = 2
    self.currentCheck = 0
    self.maxXRotation = 350
    self.xRotation = 101
    self.xRotationAddition = 0.7
    self.yRotation = 31
    self.yRotationAddition = 0.1
    self.zeroXValue = 100
    self.zeroYValue = 30
    self.maxYRotation = 33
    self.channelingStarted = false
    self.castTime = 1700
    self.checkTime = 1000
    self.moonCheckObject = nil
    self.success = 0
    self.area = 140
    self.fullTime = self.castTime + self.checks * self.checkTime
    self.disable = false
    self:setImage(self.currentAnimation:image())
    self:moveTo(300,90)
    self:add()
end


function CrescentBeamsAbility:update()
    CrescentBeamsAbility.super.update(self)
    if self.disable == true or GAME_OBJECT.pause == true then
        return
    end
    if self.crescentAnimation.frame == self.crescentAnimation.endFrame then
        self.crescentAnimation.frame = 13
    end
    if self.channelingStarted == false then
        self:readyMovement()
    end
    if GAME_OBJECT.pause == false and self.cd == true and GAME_OBJECT.hero.inAbility == false then
        self:listenForActivation()
    end
    self:setImage(self.currentAnimation:image())
end

function CrescentBeamsAbility:readyMovement()
    self.xRotation = self.xRotation + self.xRotationAddition
    self.yRotation = self.yRotation + self.yRotationAddition
    if self.xRotation > self.maxXRotation or self.xRotation < self.zeroXValue then
        self.xRotationAddition = -self.xRotationAddition
    end
    if self.yRotation > self.maxYRotation or self.yRotation < self.zeroYValue then
        self.yRotationAddition = -self.yRotationAddition
    end
    self:moveTo(self.xRotation, 10 + self.yRotation)
end


function CrescentBeamsAbility:listenForActivation()
    if pd.buttonJustPressed(pd.kButtonDown) and self.channelingStarted == false and self.cd == true then
        GAME_OBJECT:stopNormalControls()
        self.shade = Shade()
        self.star = Star()
        local x , y = gfx.getDrawOffset()
        self.moonCircle = MoonCircle(y)
        self.planet = MoonIndicator(y)
        function addChecks(y)
            self:addCheck(y)
        end
        function checkWrapper()
            self.checkTimer = pd.timer.keyRepeatTimerWithDelay(self.checkTime,self.checkTime, addChecks, y)
        end
        pd.timer.new(self.checkTime, checkWrapper)
        self:executeAbility()
        self.channelingStarted = true
        function enable()
            self.crescentAnimation.frame = self.crescentAnimation.startFrame
            self.currentAnimation = self.crescentAnimation
            self.cd = true
            self.isReadyMovement = true
            self.success = 0
            GAME_OBJECT.hero.inAbility = false
        end
        function endAbility()
            self.shade:remove()
            GAME_OBJECT:startNormalControls()
            GAME_OBJECT.hero.currentAnimation = GAME_OBJECT.hero.standAnimation
            self.currentCheck = 0
            self.planet:remove()
            self.moonCircle:remove()
            self.star:remove()
            self.checkTimer:remove()
            self.currentAnimation = self.idleAnimation
            self.channelingStarted = false
        end
        pd.timer.new(self.cdTime, enable)
        pd.timer.new(self.fullTime, endAbility)
        self.cd = false
    end
end

function CrescentBeamsAbility:executeAbility()
    castAnimation.frame = castAnimation.startFrame
    function changeHeroAnimation()
        GAME_OBJECT.hero.currentAnimation = channelAnimation
    end
    pd.timer.new(self.castTime, changeHeroAnimation)
    GAME_OBJECT.hero.currentAnimation = castAnimation
end

class("Star").extends(gfx.sprite)
function Star:init()
    Star.super.init(self)
    self:setZIndex(300)
    self.currentAnimation = starAnimation
    local starAnimator = gfx.animator.new(1700, pd.geometry.lineSegment.new(GAME_OBJECT.hero.x + 20, GAME_OBJECT.hero.y + 50, GAME_OBJECT.hero.x +20, GAME_OBJECT.hero.y))
    self:setAnimator(starAnimator)
    self.fadedAlpha = 0.05
    self:add()
end

function Star:update()
    Star.super.update(self)
    local image = self.currentAnimation:image():fadedImage(self.fadedAlpha, 1)
    if self.fadedAlpha <= 1 then
        self.fadedAlpha = self.fadedAlpha + 0.05
    end
    self:setImage(image)
end

class("MoonIndicator").extends(gfx.sprite)
function MoonIndicator:init(y)
    MoonIndicator.super.init(self)
    self.currentAnimation = starAnimation
    self.yOffest = -y
    self:setZIndex(302)
    self:setImage(gfx.image.new("images/upgrades/generic/crescentBeams/planet.png"))
    self:add()
end

function MoonIndicator:update()
    MoonIndicator.super.update(self)
    local crankPosition = pd.getCrankPosition()
    local crankRad = math.rad(crankPosition)
    local a = math.sin(crankRad) * 60
    local b = math.cos(crankRad) * 60
    self:moveTo(200 + a, self.yOffest + 130 - b)
end

class("MoonCircle").extends(gfx.sprite)
function MoonCircle:init(y)
    MoonCircle.super.init(self)
    self:setImage(gfx.image.new("images/upgrades/generic/crescentBeams/moonCircle.png"))
    self.yOffest = y
    self:moveTo(200,-y + 130)
    self:setZIndex(300)
    self:add()
end

function MoonCircle:update()
    MoonCircle.super.update(self)
    self:moveTo(200,-self.yOffest + 130)
end

class("MoonCheck").extends(gfx.sprite)
function MoonCheck:init(y, angle)
    MoonCheck.super.init(self)
    if angle > 360 then
        angle = angle - 360
    end
    local positionRad = math.rad(angle)
    local a = math.sin(positionRad) * 53
    local b = math.cos(positionRad) * 53
    self:moveTo(200 + a, -y + 130 - b)
    self:setZIndex(301)
    self:setImage(gfx.image.new("images/upgrades/generic/crescentBeams/fullmoon.png"))
    self:add()
end

function MoonCheck:update()
    MoonCheck.super.update(self)
end
function CrescentBeamsAbility:addCheck(y)
    function checkSuccess()
        if self.moonCheckObject ~= nil then
            if self.moonCheckObject.x - 15 < self.planet.x and 
            self.moonCheckObject.x + 15 > self.planet.x and
            self.moonCheckObject.y - 15 < self.planet.y and 
            self.moonCheckObject.y + 15 > self.planet.y then
                self.success = self.success + 1
            end
            self.moonCheckObject:remove()
        end
    end
    local randomAngle = self:generateRandomAngle(randomAngle)
    self.currentCheck = self.currentCheck + 1
    if self.currentCheck > self.checks then
        local space = self.area / self.success
        for i=1, self.success do
            function createBeam(i)
                Beam(i, space, self.x - self.area/2 - 2*space/3)
            end
            pd.timer.new(300 * i, createBeam, i)
        end
        return
    end
    pd.timer.new(self.checkTime - 100, checkSuccess)
    self.randomAngle = randomAngle
    self.moonCheckObject = MoonCheck(y, randomAngle)
end

function CrescentBeamsAbility:generateRandomAngle(randomAngle)
    if self.randomAngle ~= nil then
        return self.randomAngle + 80 + math.random(1, 120)
    end
    position = pd.getCrankPosition() 
    return position + 90 + math.random(1, 120)
end

class("Beam").extends(gfx.sprite)
function Beam:init(x, space, moonPos)
    Beam.super.init(self)
    self:setGroups(COLLISION_GROUPS.arrow)
    self:setCollidesWithGroups({COLLISION_GROUPS.enemies})
    self.hit = false
    self.bang = false
    self:setTag(HERO_SPECIAL_PROJECTILE_TAG)
    self:setSize(2,2)
    self:setZIndex(100)
    self:setCollideRect(-3.5,-3.5,7,7)
    self.randomEnd = math.floor(tonumber(space/2))
    self.pos = moonPos + space * x + math.random(1, self.randomEnd)
    self.currentAnimation = nil
    local lineSegment = pd.geometry.lineSegment.new(self.pos, 0, self.pos, 380)
    local overlappingSprites = gfx.sprite.querySpritesAlongLine(lineSegment)
    for i = 1, #overlappingSprites do
        if overlappingSprites[i]:getTag() == ENEMY_TAG and self.bang == false then
            self.bang = true
            self:moveTo(overlappingSprites[i].x, overlappingSprites[i].y)
            BeamLine(self.pos, 0, self.pos, overlappingSprites[i].y, 6)
        end
    end
    if self.bang == false then
        self:moveTo(self.pos, 367)
        BeamLine(self.pos, 0, self.pos, 380, 6)
    end
    self.explode = false
    self.currentAnimation = gfx.animation.loop.new(30, beamExplosionFullTable)
    if self.y == 367 then
        self.currentAnimation = gfx.animation.loop.new(30, beamExplosionHalfTable)
    end
    self:add()
end

function Beam:update()
    Beam.super.update(self)
    if self.explode == false then
        self.explode = true
        self.currentAnimation.frame = self.currentAnimation.startFrame
    end
    if self.currentAnimation.frame == self.currentAnimation.endFrame then
        self:remove()
    end
    self:setImage(self.currentAnimation:image())
    
    
end
function Beam:removeOnHit()
    local function removeWithDelay()
        self:remove()
    end
    self.hit = true
    pd.timer.new(400, removeWithDelay)
end

class('BeamLine').extends(gfx.sprite)
function BeamLine:init(sX, sY, x, y, thick)
    BeamLine.super.init(self)
    self:setBounds(0,0,450,400)
    self:setZIndex(100)
    self.sX = sX
    self.sY = sY
    self.x = x
    self.y = y
    self.lineThickness = thick
    function selfRemove()
        self:remove()
    end
    pd.timer.new(200, selfRemove)
    self:add()
end

function BeamLine:draw()
    self.lineThickness = self.lineThickness - 0.3
    gfx.setLineCapStyle(gfx.kLineCapStyleButt)
    gfx.setLineWidth(self.lineThickness)
    gfx.setColor(gfx.kColorWhite)
    gfx.drawLine(self.sX, self.sY, self.x, self.y)
end