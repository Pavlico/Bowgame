local gfx = playdate.graphics
local pd = playdate

function initBg()
    gfx.sprite.setBackgroundDrawingCallback(
        function( x, y, width, height )
            backgroundImage:draw( 0, 0 )
        end
    )

end
function playdate.graphics.sprite.setBackgroundDrawingCallback(drawCallback)
        local bgsprite = gfx.sprite.new()
        bgsprite:setSize(playdate.display.getSize())
        backgroundImage = gfx.image.new("images/background/background")
        bgsprite:setCenter(0, 0)
        bgsprite:setImage(backgroundImage)
        bgsprite:moveTo(0, 0)
        bgsprite:setZIndex(-32768)
        local offsetX, offsetY  = gfx.getDrawOffset()
        backgroundImage:draw(offsetX, offsetY)
        bgsprite:add()
        return bgsprite
end

class('Tower').extends(gfx.sprite)
function Tower:init()
    Tower.super.init(self)
    local towerImg = gfx.image.new("images/buildings/dmg_tower.png")
    self:setImage(towerImg)
    self.hit = false
    self:setCollideRect(0, 30, 17, 355)
    self:moveTo(15, 200)
    self:setGroups(COLLISION_GROUPS.tower)
    self:setCollidesWithGroups(COLLISION_GROUPS.projectiles)
    self:setVisible(false)
    self:setZIndex(-100)
    self:add()
end

function Tower:update()
    Tower.super.update(self)
    local function reverseBackImage()
        self:setVisible(false)
        self.hit = false
    end
    local overlappingSprites =  self:overlappingSprites()
    for i = 1, #overlappingSprites do
        local currentClass = overlappingSprites[i].className
        if currentClass == PROJECTILE_CLASS or currentClass == BOMB_BODY and self.hit == false then
            pd.timer.new(30, reverseBackImage)
            self:setVisible(true)
            self.hit = true
        end
    end
end

class('Ground').extends(gfx.sprite)
function Ground:init()
    Ground.super.init(self)
    self:setCollideRect(0, 0, 700, 20)
    self:moveTo(0, 385)
    self:setGroups(COLLISION_GROUPS.ground)
    self:setCollidesWithGroups(1)
    self:add()
end


class('TopPanel').extends(gfx.sprite)
function TopPanel:init()
    TopPanel.super.init(self)
    self:moveTo(0, 0)
    local towerImg = gfx.image.new("images/ui/panel.png")
    self:setImage(towerImg)
    self:setIgnoresDrawOffset(flag)
    self:add()
end