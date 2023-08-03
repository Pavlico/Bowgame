import 'CoreLibs/graphics.lua'
import 'CoreLibs/sprites'
import 'CoreLibs/animation'
import 'CoreLibs/crank'
import 'CoreLibs/frameTimer'
import 'CoreLibs/timer'
import 'Stage'

local gfx = playdate.graphics
local pd = playdate

local pickTable = pd.graphics.imagetable.new('images/pick')
local pickAnimation = gfx.animation.loop.new(200, pickTable)

class('Logic').extends()
function Logic:init()
end

class('Pick').extends(gfx.sprite)
function Pick:init(x,y)
    Pick.super.init(self)
    self:setImage(pickAnimation:image())
    self:moveTo(x,y)
    self:add()
end

function Pick:update()
    Pick.super.update(self)
    local indicator = PICK_MAP[math.floor(self.x) .. math.floor(self.y)]
    self:setImage(pickAnimation:image())
    if pd.buttonJustPressed(pd.kButtonUp) and indicator[2] ~= 1 then
        self:moveBy(0, -26)
    elseif pd.buttonJustPressed(pd.kButtonDown) and indicator[2] ~= 7 then
        self:moveBy(0, 26)
    elseif pd.buttonJustPressed(pd.kButtonLeft) and indicator[1] ~= 1 then
        self:moveBy(-26, 0)
    elseif pd.buttonJustPressed(pd.kButtonRight) and indicator[1] ~= 7 then
        self:moveBy(26, 0)
    end
    local tick = pd.getCrankTicks(1)
    if tick == 1 then
        self:rotate(true, indicator)
    end
    if tick == -1 then
        self:rotate(false, indicator)
    end
    

end

function Pick:rotate(isClockwise)
    
    printTable(indicator)
end

function Pick:canMove()
end

function CheckMatches()
end