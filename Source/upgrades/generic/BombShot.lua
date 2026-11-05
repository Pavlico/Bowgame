import 'CoreLibs/graphics.lua'
import 'CoreLibs/sprites'
import 'upgrades/upgrades'

local gfx = playdate.graphics
local pd = playdate

class('BombShot').extends(Upgrade)
function BombShot:init(active, lvl)
    self.id = "bm"
    self.upgradeType = "generic"
    self.lvl = lvl
    self.lvlShop = lvl
    self.maxLvl = 2
    self.longDescription = "Special arrows explode on impact, damaging everything nearby."
    self.active = active
    self.name = "Bomb Shot"
    self.descriptionLvlOne = "Special arrow explodes on impact. Radius 35."
    self.descriptionLvlTwo = "Special arrow explodes on impact. Radius 50."
    self.description = self.descriptionLvlOne
    self.image = "images/upgrades/generic/bombShot/bombShot.png"
    self.modifiers = {35, 50}
    self.cost = {1, 2}
end

function BombShot:apply()
    local hero = GAME_OBJECT.hero
    local firstTime = hero.defaultQuiverKind == nil
    hero.defaultQuiverKind = "bomb"
    hero.bombRadius = self.modifiers[self.lvl]
    if firstTime then
        hero:fillQuiver("bomb")
    end
end

local EXPLOSION_GROW_MS = 500
local EXPLOSION_START_RADIUS = 4

-- The ring starts small and grows (ease-out) to the full radius over EXPLOSION_GROW_MS.
class('BombExplosion').extends(gfx.sprite)
function BombExplosion:init(x, y, radius)
    BombExplosion.super.init(self)
    self.fullRadius = radius
    self.startTime = pd.getCurrentTimeMilliseconds()
    self:moveTo(x, y)
    self:setZIndex(150)
    self:drawRing(EXPLOSION_START_RADIUS)
    self:add()
end

function BombExplosion:drawRing(radius)
    local size = radius * 2 + 4
    local img = gfx.image.new(size, size)
    local c = size / 2
    gfx.pushContext(img)
    gfx.setColor(gfx.kColorBlack)
    gfx.fillCircleAtPoint(c, c, radius)
    gfx.setColor(gfx.kColorWhite)
    gfx.fillCircleAtPoint(c, c, math.max(0, radius - 2))
    gfx.setColor(gfx.kColorClear)
    gfx.fillCircleAtPoint(c, c, math.max(0, radius - 4))
    gfx.popContext()
    self:setImage(img)
end

function BombExplosion:update()
    BombExplosion.super.update(self)
    local t = (pd.getCurrentTimeMilliseconds() - self.startTime) / EXPLOSION_GROW_MS
    if t >= 1 then
        self:remove()
        return
    end
    local eased = 1 - (1 - t) * (1 - t)
    local radius = EXPLOSION_START_RADIUS + (self.fullRadius - EXPLOSION_START_RADIUS) * eased
    self:drawRing(math.floor(radius))
end

-- Short-lived invisible projectile that lets the enemies' normal damage code
-- (manageDamage) apply one hit to the enemy it is placed on.
class('BombSplash').extends(gfx.sprite)
function BombSplash:init(x, y)
    BombSplash.super.init(self)
    self.hit = false
    self.isGoldArrow = false
    self:setSize(4, 4)
    self:setCollideRect(0, 0, 4, 4)
    self:moveTo(x, y)
    self:setTag(HERO_SPECIAL_PROJECTILE_TAG)
    self:setGroups(COLLISION_GROUPS.arrow)
    self:setCollidesWithGroups({COLLISION_GROUPS.enemies})
    self:add()
    pd.timer.new(120, function() self:remove() end)
end

function BombSplash:removeOnHit()
end

-- Damages every enemy whose collision box center is within `radius` of (x, y).
-- Enemies that were just hit by the arrow itself are already immune (canBeDamaged).
function BombShot.explode(x, y, radius)
    BombExplosion(x, y, radius)
    local sprites = gfx.sprite.querySpritesInRect(x - radius - 40, y - radius - 40, radius * 2 + 80, radius * 2 + 80)
    for i = 1, #sprites do
        local s = sprites[i]
        if s.health ~= nil and s.health > 0 and s.canBeDamaged == true then
            local r = s:getCollideRect()
            if r ~= nil then
                local sx, sy = s:getBounds()
                local cx, cy = sx + r.x + r.width / 2, sy + r.y + r.height / 2
                local dx, dy = cx - x, cy - y
                if dx * dx + dy * dy <= radius * radius then
                    BombSplash(cx, cy)
                end
            end
        end
    end
end
