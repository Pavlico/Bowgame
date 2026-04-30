import 'CoreLibs/graphics.lua'
import 'CoreLibs/sprites'
import 'CoreLibs/animation'
import 'CoreLibs/animator'
import 'CoreLibs/crank'
import 'CoreLibs/frameTimer'
import 'enemies/default'
import 'enemies/boss'

local gfx = playdate.graphics
local pd = playdate
local idleImageTable, result = gfx.imagetable.new("images/enemies/ghost/ghostidle")
local idleAnimation = gfx.animation.loop.new(180, idleImageTable)
local appearImageTable, result = gfx.imagetable.new("images/enemies/ghost/ghostappears")
local appearAnimation = gfx.animation.loop.new(100, appearImageTable)
local vanishImageTable, result = gfx.imagetable.new("images/enemies/ghost/ghostvanish")
local vanishAnimation = gfx.animation.loop.new(100, vanishImageTable)
local deathImageTable, result = gfx.imagetable.new("images/enemies/ghost/ghostdeath")
local deathAnimation = gfx.animation.loop.new(100, deathImageTable)
local attackImageTable, result = gfx.imagetable.new("images/enemies/ghost/ghostattack")
local attackAnimation = gfx.animation.loop.new(80, attackImageTable)
local projectileImageTable, result = gfx.imagetable.new("images/enemies/ghost/ghostprojectile")
local projectileAnimation = gfx.animation.loop.new(75, projectileImageTable)
local ghostspawnImageTable, result = gfx.imagetable.new("images/enemies/ghost/ghostspawn")
local ghostspawnAnimation = gfx.animation.loop.new(100, ghostspawnImageTable)
local littleGhostImageTable, result = gfx.imagetable.new("images/enemies/ghost/littleghost")
local littleGhostAnimation = gfx.animation.loop.new(125, littleGhostImageTable)
local littleGhostDeathImageTable, result = gfx.imagetable.new("images/enemies/ghost/littleghostdeath")
local littleGhosDeathtAnimation = gfx.animation.loop.new(75, littleGhostDeathImageTable)
vanishAnimation.shouldLoop = false
appearAnimation.shouldLoop = false
deathAnimation.shouldLoop = false
attackAnimation.shouldLoop = false
littleGhosDeathtAnimation.shouldLoop = false
class('Ghost').extends(Boss)
function Ghost:init(speed, y, pattern, health, attackSpeed, attackReload)
    self.startY = y
    self.startX = 150 + math.random(1,100)
    health = 10
    Ghost.super.init(self, speed, self.startX, self.startY, health)
    self.deathAnimation = deathAnimation
    self.appearAnimation = appearAnimation
    self.vanishAnimation = vanishAnimation
    self.idleAnimation = idleAnimation
    appearAnimation.frame = 1
    self.currentAnimation = appearAnimation
    self:setZIndex(100)
    self:moveTo(self.startX, self.startY)
    self.movingPattern = pattern
    self.attackAnimation = attackAnimation
    self.projectileAnimation = projectileAnimation
    self.frameStart = 3
    self.stopped = true
    self.xMod = -1
    self.yMod = -1
    self.dmg = 5
    self.inAbility = false
    self.ghostsProjectileTimer = nil
    self.ghostsSpecialtAttack = nil
    self.vanished = false
    self.lvl = 1
    self.fullhp = health
    self.tptimer = 3000
    self.littleGhostSpeed = 7000
    self.ghostFireTime = 5000
    self.ghostAttackTimer = nil
    self.teleportTimer = nil
    function teleport()
        if self.inAbility == false then
            self.hit = false
            self:teleport()
        end
    end
    function fireGhosts()
        self.inAbility = true
        self:fireGhosts()
    end
    function fireGhostsDelay()
        self.ghostAttackTimer = pd.timer.keyRepeatTimerWithDelay(25000, 25000, fireGhosts)
    end
    function teleportDelay()
        self.teleportTimer = pd.timer.keyRepeatTimerWithDelay(5500, 5500, teleport)
    end

    function idle()
        self.currentAnimation = self.idleAnimation
    end

    pd.timer.new(1000, teleportDelay)
    pd.timer.new(15000, fireGhostsDelay)
    pd.timer.new(self.appearAnimation.endFrame*75, idle)
    
    self:add()
end

function Ghost:triggerDeath()
    Ghost.super.triggerDeath(self)
    self.ghostsProjectileTimer:remove()
    self.ghostsProjectileTimer = nil
    self.ghostAttackTimer:remove()
    self.teleportTimer:remove()
    self.ghostAttackTimer = nil
    self.teleportTimer = nil
end

function Ghost:update()
    Ghost.super.update(self)
    if self.health < self.fullhp/2 then
        self.lvl = 2
        self.tptimer = 2500
        self.littleGhostSpeed = 6500
    end
    if self.health < self.fullhp/3 then
        self.lvl = 3
        self.tptimer = 2000
        self.littleGhostSpeed = 5500
    end
    if self.health < self.fullhp/4 then
        self.lvl = 4
        self.tptimer = 1800
        self.littleGhostSpeed = 5000
    end
    
    if self.ghostsSpecialtAttack ~= nil and self.ghostsSpecialtAttack:ended() then
        self:setVisible(false)
        self:clearCollideRect()
        self:moveTo(200 + math.random(1,100), 100 + math.random(1,200))
        self.inAbility = false
        self.ghostsProjectileTimer:remove()
        self.ghostsProjectileTimer = nil
        self.ghostsSpecialtAttack = nil
    end
end

function Ghost:teleport()
    self:clearCollideRect()
    self.vanishAnimation.frame = 1
    self.moveAnimation = self.vanishAnimation
    self.currentAnimation = self.vanishAnimation
    self.vanished = true
    function appear()
        self.vanished = false
        self:setVisible(true)
        local randx = math.random(-5,5) * 10
        local randy = math.random(-5,5) * 10
        if randx < 0 then
            randx = randx - 50
        end
        if randx > 0 then
            randx = randx + 50
        end
        if randy < 0 then
            randy = randy - 50
        end
        if randy > 0 then
            randy = randy + 50
        end
        if randx == 0 then
            randx = 70
        end
        if randy == 0 then
            randy = 70
        end
        if self.x > 300 then
            randx = -1 * math.abs(randx)
        end
        if self.x < 250 then
            randx = math.abs(randx)
        end
        if self.y > 250 then
            randy = -1 * math.abs(randy)
        end
        if self.y < 150 then
            randy = math.abs(randy)
        end
        self:moveTo(self.x + randx, self.y + randy)
        self.appearAnimation.frame = 1
        self.currentAnimation = self.appearAnimation
        function idle()
            self.currentAnimation = self.idleAnimation
            self:setCollideRect(20, 20, 25, 40)
        end
        pd.timer.new(500, checkAbility, self, idle)
        function fire()
            if self.hit == false then
                self.fire = true
            end
        end
        pd.timer.new(self.tptimer, checkAbility, self, fire)
    end
    pd.timer.new(2000, checkAbility, self, appear)
    if self.inAbility == true then
        self.currentAnimation = self.attackAnimation
    end
end

function checkAbility(ghost, call)
    if ghost.inAbility == true then
        return
    end
    call()
end

function Ghost:fireGhosts()
    self:clearCollideRect()
    if self.vanished == false then
        self.vanishAnimation.frame = 1
        self.moveAnimation = self.vanishAnimation
        self.currentAnimation = self.vanishAnimation
    end
    
    function fire()
        self.currentAnimation = ghostspawnAnimation
        local x = 360 + math.random(0,30)
        local lineSegment = pd.geometry.lineSegment.new(x, 0, x, 350)
        self.ghostsSpecialtAttack = gfx.animator.new(self.ghostFireTime, lineSegment)
        self:setCollideRect(20, 20, 25, 40)
        local count = 0
        function spawn(x)
            if count < 4 then
                GhostsProjectile(self.y, x, self.littleGhostSpeed, self.lvl)
            end
            count = count + 1
        end
        function startSpawning()
            self.ghostsProjectileTimer = pd.timer.keyRepeatTimerWithDelay(1500,1500, spawn, x)
        end
        pd.timer.new(1500, startSpawning)
        self:setAnimator(self.ghostsSpecialtAttack)
    end
    
    pd.timer.new(500, fire)
    
    
end

class('GhostsProjectile').extends(gfx.sprite)
function GhostsProjectile:init(y, x, timeSpeed, lvl)
    GhostsProjectile.super.init(self)
    self.startX = x
    self.startY = y
    self.arc = 25
    self:setTag(ENEMY_DESTROYABLE_PROJECTILE_TAG)
    local lineSegment = pd.geometry.lineSegment.new(x - 25, y, -30, y)
    moveAnimator = gfx.animator.new(timeSpeed, lineSegment)
    if lvl > 2 then
        moveAnimator = self:generateArcMovingPattern()
    end
    self:setAnimator(moveAnimator)
    self:moveTo(100, -100)
    self.currentAnimator = moveAnimator
    self.currentAnimation = littleGhostAnimation
    self.littleGhosDeathtAnimation = littleGhosDeathtAnimation
    self.hit = false
    self:setGroups(COLLISION_GROUPS.destroyable_projectiles)
    self:setCollidesWithGroups({COLLISION_GROUPS.arrow, COLLISION_GROUPS.tower, COLLISION_GROUPS.ladder, COLLISION_GROUPS.aeon_shield})
    self:setCollideRect(6,5,20,23)
    self.dmg = 2
    self.removed = false
    
    self:add()
end

function GhostsProjectile:update()
    GhostsProjectile.super.update(self)
    self:setImage(self.currentAnimation:image())
    local overlappingSprites = self:overlappingSprites()
    for i = 1, #overlappingSprites do
        tag = overlappingSprites[i]:getTag()
        if tag == HERO_SPECIAL_PROJECTILE_TAG or tag == HERO_PROJECTILE_TAG and self.hit == false then
            self.hit = true
            -- overlappingSprites[i]:remove()
        end
    end
    if self.hit == true and self.removed == false then
        self.removed = true 
        self.littleGhosDeathtAnimation.frame = 1
        self.currentAnimation = self.littleGhosDeathtAnimation
        function remove()
            self:remove()
        end
        pd.timer.new(75*self.littleGhosDeathtAnimation.endFrame, remove)
    end
end

function GhostsProjectile:generateArcMovingPattern()
    local durations = {}
    local easingFunctions = {}
    local segments = {}
    local cycles = self.startX / (2*self.arc)
    for i = 0, cycles, 1 do
        local direction = true
        if i%2 == 0 then
            direction = false
        end
        local newX = self.startX - 30 - i * 2*self.arc 
        table.insert(durations, 1000)
        table.insert(easingFunctions, pd.easingFunctions.linear)
        table.insert(segments, pd.geometry.arc.new(newX, self.startY, self.arc, 90, 270, direction))
    end
    local animatorFly = gfx.animator.new(durations, segments, easingFunctions)
    return animatorFly
end