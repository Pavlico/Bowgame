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
    self.defaultImage = towerImg
    self:setImage(towerImg)
    self.hit = false
    self.blinking = false
    self.hp = 100
    self:setCollideRect(0, 30, 17, 355)
    self:moveTo(15, 200)
    self:setTag(TOWER_TAG)
    self:setGroups(COLLISION_GROUPS.tower)
    -- Tower no longer reacts to hits (damage moved to the ladder/hero), so it must not
    -- keep testing every enemy/projectile overlap each frame just to discard the result.
    -- It still belongs to COLLISION_GROUPS.tower so other sprites (e.g. Hopper) can detect it.
    self:setCollidesWithGroups({})
    self:setVisible(false)
    self:setZIndex(-5)
    self.prevHp = 100;
    self:add()
end

function Tower:dealDmg(dmg, suppressFlash)
    local incomingDmg = dmg or 0
    if incomingDmg <= 0 or self.hp <= 0 then
        return
    end

    local previousHp = self.hp
    self.hp = self.hp - incomingDmg
    if self.hp <= 0 then
        self.hp = 0
    end

    if self.hp < previousHp and suppressFlash ~= true then
        self:flashHit()
    end
end

function Tower:flashHit()
    if self.blinkTimer then
        self.blinkTimer:remove()
    end
    self.blinking = true
    self:setVisible(true)
    self:setImage(self.defaultImage)
    self.blinkTimer = gfx.animation.blinker.new(pd.frameTimer.new(20))
    self.blinkTimer = pd.timer.new(80, function()
        self:setVisible(false)
        self.blinking = false
    end)
end

function Tower:update()
    Tower.super.update(self)
    -- The tower is a visual stage piece; enemy damage is intended for the ladder/hero only.
    -- Keep the sprite hidden except while briefly blinking to show a hit.
    if not self.blinking then
        self:setVisible(false)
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

