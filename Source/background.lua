local gfx = playdate.graphics
local pd = playdate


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
        print(currentClass)
        if currentClass == PROJECTILE_CLASS and self.hit == false then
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