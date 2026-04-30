local gfx = playdate.graphics
local pd = playdate

function initBg()
    local bgsprite = gfx.sprite.new()
    bgsprite:setSize(playdate.display.getSize())
    bgsprite:setZIndex(-32768)
    local backgroundImage = gfx.image.new("images/background/background")
    bgsprite:setCenter(0, 0)
    bgsprite:setImage(backgroundImage)
    bgsprite:moveTo(0, -240)
    local offsetX, offsetY  = gfx.getDrawOffset()
    backgroundImage:draw(offsetX, offsetY)
    bgsprite:add()
end

class('Tower').extends(gfx.sprite)
function Tower:init()
    Tower.super.init(self)
    local towerImg = gfx.image.new("images/buildings/dmg_tower.png")
    self:setImage(towerImg)
    self.hit = false
    self.hp = 100
    self:setCollideRect(0, 30, 17, 355)
    self:moveTo(15, 200)
    self:setTag(TOWER_TAG)
    self:setGroups(COLLISION_GROUPS.tower)
    self:setCollidesWithGroups({COLLISION_GROUPS.projectiles, COLLISION_GROUPS.enemies, COLLISION_GROUPS.destroyable_projectiles})
    self:setVisible(false)
    self:setZIndex(-5)
    self.prevHp = 100;
    self:add()
end

function Tower:dealDmg(dmg)
    self.hp = self.hp - dmg
    if self.hp <= 0 then
        self.hp = 0
    end
end

function Tower:update()
    Tower.super.update(self)
    local function reverseBackImage()
        self:setVisible(false)
    end
    local overlappingSprites =  self:overlappingSprites()
    for i = 1, #overlappingSprites do
        local tag = overlappingSprites[i]:getTag()
        if tag == ENEMY_PROJECTILE_TAG and overlappingSprites[i].hit == false and GAME_OBJECT.gameEnded == false or 
        tag == ENEMY_BODY_DMG_TAG and overlappingSprites[i].hit == false and GAME_OBJECT.gameEnded == false or
        tag == ENEMY_DESTROYABLE_PROJECTILE_TAG and overlappingSprites[i].hit == false and GAME_OBJECT.gameEnded == false then
            pd.timer.new(80, reverseBackImage)
            self:setVisible(true)
            self:dealDmg(overlappingSprites[i].dmg)
            overlappingSprites[i].hit = true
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

