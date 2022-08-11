import 'CoreLibs/graphics.lua'
import 'CoreLibs/sprites'
import 'CoreLibs/animation'
import 'CoreLibs/crank'

local gfx = playdate.graphics
local pd = playdate
-- local ladderSprite = Ladder()

class('Ladder').extends(gfx.sprite)
function Ladder:init()
    Ladder.super.init(self)
    local ladderImg = gfx.image.new("images/buildings/ladder.png")
    self:setImage(ladderImg)
    self:moveTo(10, 120)
    self:add()
    self.canMove = true
    self.position = 120
    self.maxUp = 30
    self.maxDown = 230
    
end
function Ladder:update()
    Ladder.super.update(self)
    self:moveLadder()

end
function Ladder:moveLadder()
if self.canMove == true then
    local ladderCrank = pd.getCrankTicks(90)
    self.position = self.position + ladderCrank
    if self.position <= self.maxUp then
        self.position = self.maxUp
    end
    if self.position >= self.maxDown then
        self.position = self.maxDown
    end 
    self:moveTo(10, self.position)
    end
end
