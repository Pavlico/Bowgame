import 'CoreLibs/graphics.lua'
import 'CoreLibs/sprites'
import 'CoreLibs/animation'
import 'CoreLibs/crank'

local gfx = playdate.graphics
local pd = playdate
local rotorImageTable, result = gfx.imagetable.new("images/buildings/rotor")
local rotorAnimator = gfx.animation.loop.new(100, rotorImageTable)
local lineX = 29
local startY = 20
class('Rotor').extends(gfx.sprite)
function Rotor:init()
    Rotor.super.init(self)
    self:moveTo(15, 15)
    self:add()
    self:setImage(rotorAnimator:image())
    self:setZIndex(-11)
    self.active = true
    
end
function Rotor:update()
    Rotor.super.update(self)
    if pd.getCrankChange() ~= 0 and self.active == true then
        self:setImage(rotorAnimator:image())
    end
end

class('Ladder').extends(gfx.sprite)
function Ladder:init()
    Ladder.super.init(self)
    local ladderImg = gfx.image.new("images/buildings/ladder.png")
    self:setImage(ladderImg)
    self:moveTo(30, 240)
    local width, height = self:getSize()
    self:setCollideRect(0, 5, width, height - 5)
    self:setGroups(COLLISION_GROUPS.ladder)
    self:setCollidesWithGroups({COLLISION_GROUPS.projectiles, COLLISION_GROUPS.enemies, COLLISION_GROUPS.destroyable_projectiles})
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
    self.stage = 'midtop'
    self.targetStage = 'top'
    self.fullStageMaxDown = 650
    self.fullStageMaxUp = -240
    self.fromTop = true
    self.fromBot = false
    self:setTag(LADDER_TAG)
    self:setZIndex(-10)
    self:moveCamera()
    
end
function Ladder:update()
    Ladder.super.update(self)
    self:manageStages()
    if self.canMove == true then
        self:moveLadder()
    end
    self:moveTo(self.positionX, self.position)
    if GAME_OBJECT.hero.inAbility == false then
        self:moveCamera()
    end
    self:onHit()

end

function Ladder:manageStages()
    function unsetStage()
        print('unset')
        self.targetStage = nil
        self.stage = nil
    end
    if self.position <= -160 and self.stage =='midtop' and self.targetStage == 'top' then
        self.maxUp = -210
        self.maxDown = -30
        self.offsetYMax = 240
        self.offsetYMin = 240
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
        unsetStage()
    end
end

function Ladder:moveLadder()
    local ladderCrank = pd.getCrankTicks(90)
    if math.abs(ladderCrank) > self.maxSpeed then
        if math.abs(ladderCrank) ~= ladderCrank then
            ladderCrank =  -self.maxSpeed
        else 
            ladderCrank = self.maxSpeed
        end  
    end
    self.position = self.position + ladderCrank
    if self.position <= self.maxUp then
        self.position = self.maxUp
    end
    if self.position >= self.maxDown then
        self.position = self.maxDown
    end
end
function Ladder:moveCamera()
    local x , y = gfx.getDrawOffset()
    local offsetY = -self.position + 80
    if offsetY <= self.offsetYMax and offsetY >= self.offsetYMin then
        print(offsetY)
        gfx.setDrawOffset(x, offsetY)
    end
end

function Ladder:onHit()
    local function reverseBackImage()
        self:setImage(self:getImage():invertedImage())
    end
    local overlappingSprites =  self:overlappingSprites()
    for i = 1, #overlappingSprites do
        local tag = overlappingSprites[i]:getTag()
        if tag == ENEMY_PROJECTILE_TAG and overlappingSprites[i].hit == false and GAME_OBJECT.gameEnded == false or 
           tag == ENEMY_BODY_DMG_TAG and overlappingSprites[i].hit == false and GAME_OBJECT.gameEnded == false or 
           tag == ENEMY_DESTROYABLE_PROJECTILE_TAG and overlappingSprites[i].hit == false and GAME_OBJECT.gameEnded == false then
            pd.timer.new(150, reverseBackImage)
            self:setImage(self:getImage():invertedImage())
            GAME_OBJECT.tower:dealDmg(overlappingSprites[i].dmg)
            overlappingSprites[i].hit = true
        end
    end
end

class('Line').extends(gfx.sprite)
function Line:init()
    Line.super.init(self)
    self:setBounds(0,0,60,740)
    self:moveTo(59, 390)
    self:setZIndex(-12)
    self.positionY = nil
    self:add()
end

function Line:draw()
    gfx.setColor(gfx.kColorWhite)
    gfx.setLineWidth(1)
    gfx.drawLine(0, 0, 0, GAME_OBJECT.ladder.y - 40)
end