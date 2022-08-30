







class('Tower').extends(gfx.sprite)
function Tower:init()
    Tower.super.init(self)
    local ladderImg = gfx.image.new("images/buildings/ladder.png")
    self:setImage(ladderImg)
    self:moveTo(29, 240)
    self:add()
    self.canMove = true
    self.position = 240
    self.maxUp = 35
    self.maxDown = 355
    self.maxSpeed = 5
    self.positionX = 29
    self.crank = 0
    self:setZIndex(-10)
    
end


class('Ground').extends(gfx.sprite)
function Ground:init()
    Ground.super.init(self)
    self:setIgnoresDrawOffset(true)
    self:setCollideRect(0, 0, self:getSize())
    self:moveTo(x, y)
    self:setGroups(4)
    self:setCollidesWithGroups(1)
    
end