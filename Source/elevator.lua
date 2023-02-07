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
    
end
function Rotor:update()
    Rotor.super.update(self)
    if pd.getCrankChange() ~= 0  then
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
    self.positionX = 30
    self.hit = false
    self.inAbility = false
    -- gfx.setDrawOffset(0, -160)
    self:setTag(LADDER_TAG)
    self:setZIndex(-10)
    self:moveCamera()
    
end
function Ladder:update()
    Ladder.super.update(self)
    if self.canMove == true then
        self:moveLadder()
    end
    self:moveTo(self.positionX, self.position)
    if GAME_OBJECT.hero.inAbility == false then
        self:moveCamera()
    end
    self:onHit()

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
    if offsetY <= 0.0 and offsetY >= -160 then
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
    self:setBounds(0,0,60,370)
    self:moveTo(59, 200)
    self:setZIndex(-12)
    self.positionY = nil
    self:add()
end

function Line:draw()
    gfx.setColor(gfx.kColorWhite)
    gfx.setLineWidth(1)
    gfx.drawLine(0, 0, 0, GAME_OBJECT.ladder.y - 40)
end