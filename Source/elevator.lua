import 'CoreLibs/graphics.lua'
import 'CoreLibs/sprites'
import 'CoreLibs/animation'
import 'CoreLibs/crank'

local gfx = playdate.graphics
local pd = playdate
local rotorImageTable, result = gfx.imagetable.new("images/buildings/rotor")
local rotorAnimator = gfx.animation.loop.new(100, rotorImageTable)
local helicopterShowImageTable, result = gfx.imagetable.new("images/buildings/helicoptershow")
local helicopterShowAnimator = gfx.animation.loop.new(100, helicopterShowImageTable)
local helicopterHideImageTable, result = gfx.imagetable.new("images/buildings/helicopterhide")
local helicopterHideAnimator = gfx.animation.loop.new(100, helicopterHideImageTable)
local helicopterIdleImageTable, result = gfx.imagetable.new("images/buildings/helicopter")
local helicopterIdleAnimator = gfx.animation.loop.new(40, helicopterIdleImageTable)
helicopterShowAnimator.shouldLoop = false
helicopterHideAnimator.shouldLoop = false
local lineX = 29
local startY = 20
class('Rotor').extends(gfx.sprite)
function Rotor:init()
    Rotor.super.init(self)
    print('rotor')
    self:moveTo(15, 15)
    self:add()
    self:setImage(rotorAnimator:image())
    self:setZIndex(5)
    self.active = true
    
end
function Rotor:update()
    Rotor.super.update(self)
    if pd.getCrankChange() ~= 0 and self.active == true and GAME_OBJECT.line:isVisible() == true then
        self:setImage(rotorAnimator:image())
    end
end

class('Ladder').extends(gfx.sprite)
function Ladder:init()
    Ladder.super.init(self)
    print('ladder')
    local ladderImg = gfx.image.new("images/buildings/ladder.png")
    self.defaultImage = ladderImg
    self:setImage(ladderImg)
    self:moveTo(30, 240)
    local width, height = self:getSize()
    self:setCollideRect(0, 20, width, height - 20)
    self:setGroups(COLLISION_GROUPS.ladder)
    -- Ladder:onHit() only ever reacts to ENEMY_BODY_DMG_TAG and ENEMY_DESTROYABLE_PROJECTILE_TAG
    -- (regular ranged Projectiles are handled separately via manual math checks in default.lua).
    -- Including COLLISION_GROUPS.projectiles here made the collision engine test the ladder
    -- against every single enemy projectile on screen each frame for a result nobody reads.
    self:setCollidesWithGroups({COLLISION_GROUPS.enemies, COLLISION_GROUPS.destroyable_projectiles})
    self:add()
    self.canMove = true
    self.position = 240
    self.maxUp = 45
    self.maxDown = 355
    self.maxSpeed = 5
    self.offsetYMax = 0
    self.offsetYMin = -160
    self.positionX = 30
    self.hit = false
    self.inAbility = true
    self.stage = 'mid'
    self.targetStage = 'mid'
    self.fromTop = true
    self.fromBot = false
    self.hideHelicopter = false
    self.showHelicopter = false
    self.helicopter = nil
    self.correct = false
    self.upgraded = false
    self.fallSpeed = 0
    self.vanguard = false
    self.hp = 0
    self.hitLogicPhase = 0
    self:setTag(LADDER_TAG)
    self:setZIndex(5)
    self:moveCamera()
    
end

function Ladder:update()
    Ladder.super.update(self)
    self:manageStages()
    if GAME_OBJECT.introActive then
        GAME_OBJECT:updateIntro()
    elseif self.canMove == true and GAME_OBJECT.pause == false or GAME_OBJECT.tower.hp <= 0 then
        self:moveLadder()
    else
        -- Discard crank movement made while locked, otherwise it is applied as a jump on unlock.
        pd.getCrankTicks(90)
    end
    self:moveTo(self.positionX, self.position)
    if GAME_OBJECT.introActive ~= true and (GAME_OBJECT.hero.inAbility == false or GAME_OBJECT.tower.hp <= 0) then
        self:moveCamera()
    end
    -- Overlap tests against every enemy/destroyable-projectile don't need to run every single
    -- frame; halving the rate is imperceptible at 30fps and cuts collision work in half.
    self.hitLogicPhase = (self.hitLogicPhase + 1) % 2
    if self.hitLogicPhase == 0 then
        self:onHit()
    end
    if self.stage == 'midtop' and self.targetStage == 'top' and self.position <= 140 and self.showHelicopter == false then
        self.showHelicopter = true
        self.helicopter = Helicopter(self.y)
    end
    if self.stage == 'midtop' and self.targetStage == 'mid' and self.position >= 10 and self.hideHelicopter == false then
        self.hideHelicopter = true
        if self.helicopter ~= nil then
            self.helicopter:removeWithDelay()
        end
    end
    if self.upgraded == false and self.vanguard == true then
        self.upgraded = true
        local ladderImg = gfx.image.new("images/upgrades/generic/vanguard/ladder.png")
        self:setImage(ladderImg)
    end
end

function Ladder:setStage(currentStage, target)
    self.stage = currentStage
    self.targetStage = target
end

function Ladder:manageStages()
    function unsetStage()
        self.targetStage = nil
        self.stage = nil
        self.showHelicopter = false
        self.hideHelicopter = false
    end
    if self.position <= -160 and self.stage =='midtop' and self.targetStage == 'top' then
        self.maxUp = -210
        self.maxDown = -30
        self.offsetYMax = 240
        self.offsetYMin = 240
        self.edge = true
        unsetStage()
    end
    if self.stage =='midtop' then
        self.maxUp = -210
        self.maxDown = 355
        self.offsetYMin = -160
        self.offsetYMax = 240
    end
    if ((self.position >= 80 and self.stage =='midtop') or (self.position <= 370 and self.stage =='midbot')) and self.targetStage == 'mid' then
        self.maxUp = 45
        self.maxDown = 355
        self.offsetYMax = 0
        self.offsetYMin = -160
        self.hideHelicopter = true
        unsetStage()
    end
    if self.stage =='midbot' then
        self.maxUp = 45
        self.maxDown = 600
        self.offsetYMax = 0
        self.offsetYMin = -400
    end
    if self.position >= 480 and self.stage =='midbot' and self.targetStage == 'bot' then
        self.maxUp = 425
        self.maxDown = 600
        self.offsetYMax = -400
        self.offsetYMin = -400
        self.edge = true
        unsetStage()
    end
end

function Ladder:moveLadder()
    if GAME_OBJECT.tower.hp > 0 then
        local ladderCrank = pd.getCrankTicks(90)
        if math.abs(ladderCrank) > self.maxSpeed then
            if math.abs(ladderCrank) ~= ladderCrank then
                ladderCrank =  -self.maxSpeed
            else 
                ladderCrank = self.maxSpeed
            end  
        end
        self.position = self.position + ladderCrank
    end
    
    if self.position <= self.maxUp then
        self.position = self.maxUp
    end
    if self.position >= self.maxDown then
        self.position = self.maxDown
    end
    if self.position < self.maxDown then
        self.position = self.position + self.fallSpeed
    end
end
function Ladder:moveCamera()
    local x , y = gfx.getDrawOffset()
    local offsetY = -self.position + 80
    local diff = y - offsetY
    if math.abs(diff) > 10 and (self.stage == 'midtop' or self.stage == 'midbot') then
        if diff < 0 then
            absOffsetY = y + 12
        else
            absOffsetY = y - 12
        end
        offsetY = absOffsetY

    end
    if offsetY <= self.offsetYMax and offsetY >= self.offsetYMin then
        gfx.setDrawOffset(x, offsetY)
    elseif self.edge == true then
        self.edge = false
        gfx.setDrawOffset(x, self.offsetYMax)
    end
end

function Ladder:fall()
    self.fallSpeed = -1
    local function speedUp()
        self.fallSpeed = self.fallSpeed + 1
    end
    pd.timer.keyRepeatTimer(speedUp)
end

function Ladder:flashHit()
    if self.hitFlashTimer then
        self.hitFlashTimer:remove()
    end
    self:setImage(self.defaultImage:invertedImage())
    self.hitFlashTimer = pd.timer.new(80, function()
        self:setImage(self.defaultImage)
    end)
end

function Ladder:applyHit(dmg)
    self:flashHit()
    if self.hp > 0 then
        self.hp = self.hp - 1
    else
        GAME_OBJECT.tower:dealDmg(dmg, true)
    end
end

function Ladder:onHit()
    local overlappingSprites = self:overlappingSprites()
    for i = 1, #overlappingSprites do
        local currentSprite = overlappingSprites[i]
        local tag = currentSprite:getTag()
        local isBuzzin = currentSprite.className == "Buzzin"
        local nearHitWindow = currentSprite.x ~= nil and currentSprite.x <= self.x + 5 and currentSprite.x >= self.x - 12
        local isDamageSource = (tag == ENEMY_BODY_DMG_TAG and currentSprite.hit == false and GAME_OBJECT.gameEnded == false)
            or (tag == ENEMY_DESTROYABLE_PROJECTILE_TAG and currentSprite.hit == false and GAME_OBJECT.gameEnded == false)

        if isDamageSource and (not isBuzzin or nearHitWindow) then
            self:applyHit(currentSprite.dmg)
            currentSprite.hit = true
        end
    end
end

class('Line').extends(gfx.sprite)
function Line:init()
    Line.super.init(self)
    self:setBounds(0,0,60,740)
    self:moveTo(59, 390)
    self:setZIndex(5)
    self.positionY = nil
    self:add()
end

function Line:draw()
    gfx.setColor(gfx.kColorWhite)
    gfx.setLineWidth(1)
    gfx.drawLine(0, 0, 0, GAME_OBJECT.ladder.y - 40)
end

class('Helicopter').extends(gfx.sprite)
function Helicopter:init(y)
    Helicopter.super.init(self)
    self.showAnimation = helicopterShowAnimator
    self.hideAnimation = helicopterHideAnimator
    self.showAnimation.frame = 1
    self.currentAnimation = self.showAnimation
    self.idleAnimation = helicopterIdleAnimator
    self:moveTo(30,y - 31)
    self:add()
end

function Helicopter:update()
    Helicopter.super.update(self)
    if self.currentAnimation == self.showAnimation and self.currentAnimation.frame == self.currentAnimation.endFrame then
        self.currentAnimation = self.idleAnimation
        GAME_OBJECT.line:setVisible(false)
    end
    self:setImage(self.currentAnimation:image())
    self:moveTo(30, GAME_OBJECT.ladder.y - 31)
end

function Helicopter:removeWithDelay()
    self.hideAnimation.frame = 1
    self.currentAnimation = self.hideAnimation
    function remove()
        self:remove()
    end
    GAME_OBJECT.line:setVisible(true)
    pd.timer.new(100 * self.currentAnimation.endFrame, remove)
end