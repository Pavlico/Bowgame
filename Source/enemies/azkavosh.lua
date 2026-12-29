import 'CoreLibs/graphics.lua'
import 'CoreLibs/sprites'
import 'CoreLibs/animation'
import 'CoreLibs/animator'
import 'CoreLibs/crank'
import 'CoreLibs/frameTimer'
import 'enemies/default'
import 'enemies/boss'
import 'enemies/fly'

local gfx = playdate.graphics
local pd = playdate
local idleImageTable, result = gfx.imagetable.new("images/enemies/azkavosh/azkavosh-idle")
local idleAnimation = gfx.animation.loop.new(125, idleImageTable)
local flyupImageTable, result = gfx.imagetable.new("images/enemies/azkavosh/azkavosh-idle")
local flyupAnimation = gfx.animation.loop.new(75, flyupImageTable)
local deathImageTable, result = gfx.imagetable.new("images/enemies/azkavosh/azkavosh-death")
local deathAnimation = gfx.animation.loop.new(100, deathImageTable)
local attackImageTable, result = gfx.imagetable.new("images/enemies/azkavosh/azkavosh-attack")
local attackAnimation = gfx.animation.loop.new(125, attackImageTable)
local projectileImageTable, result = gfx.imagetable.new("images/enemies/azkavosh/icepick")
local projectileAnimation = gfx.animation.loop.new(75, projectileImageTable)
local fireSkullImageTable, result = gfx.imagetable.new("images/enemies/azkavosh/fireskull")
local fireSkullAnimation = gfx.animation.loop.new(100, fireSkullImageTable)
local spawnImageTable, result = gfx.imagetable.new("images/enemies/azkavosh/azkavosh-idle")
local spawnAnimation = gfx.animation.loop.new(125, spawnImageTable)
local toggleImageTable, result = gfx.imagetable.new("images/enemies/azkavosh/azkavosh-toggle")
local toggleAnimation = gfx.animation.loop.new(100, toggleImageTable)
toggleAnimation.shouldLoop = false
local showImageTable, result = gfx.imagetable.new("images/enemies/azkavosh/azkavosh-show")
local showAnimation = gfx.animation.loop.new(100, showImageTable)
showAnimation.shouldLoop = false
-- The skull form is simply the last frame of the toggle animation, held still.
local skullAnimation = { image = function() return toggleImageTable[#toggleImageTable] end }
deathAnimation.shouldLoop = false
attackAnimation.shouldLoop = false
class('Azkavosh').extends(Boss)
function Azkavosh:init(speed, y, pattern, health, attackSpeed, attackReload)
    self.startY = 200
    self.startX = 900
    health = 20
    self.fullhp = health
    Azkavosh.super.init(self, speed, self.startX, self.startY, health)
    self.deathAnimation = deathAnimation
    self.idleAnimation = idleAnimation
    self.attackAnimation = attackAnimation
    self.currentAnimation = idleAnimation
    self:setImage(self.currentAnimation:image())
    self.flyupAnimation = flyupAnimation
    self.fadedAlpha = 1
    self.skull = 5
    self.inAbility = false
    self.disappear = false
    self.scoreValue = 1000
    self.fireSkullModifier = -1
    self.fireSkullCount = 0
    self.abilityTimer = nil
    self.currentSequence = math.random(1,5)
    self.randomSequences = {
        {1,2,3,2,1,3,2,3,1,2,1,3,2},
        {2,3,1,3,1,2,1,3,2,3,1,2,1},
        {2,1,3,2,3,1,2,1,3,2,1,3,2},
        {3,1,2,1,3,2,2,3,1,2,1,3,2},
        {1,3,1,2,3,2,1,3,1,2,1,3,1}
    }
    self.currentSpell = 0
    self:setCollideRect(31,61,18,18)
    self:setZIndex(100)
    self:moveTo(self.startX, self.startY)
    local segment = pd.geometry.lineSegment.new(self.startX, self.startY, 250, self.startY)
    local travelTime = 1000 -- docelowo wiekszy
    local easingFunc = pd.easingFunctions.outQuad
    local animatorFly = gfx.animator.new(travelTime, segment, easingFunc)
    self:setAnimator(animatorFly)
    self.spawnFireSkullTravelTime = 7000
    self.flySpawn = 2500
    self.breathAnimator = nil
    self.flyies = {}
    GAME_OBJECT.ladder:setStage('midtop', 'top')
    -- Level 16 starts with a boss dialogue; "first blood" lines don't belong in this fight.
    GAME_OBJECT.talks.firstblood = false
    function moveToTopArena()
        local segment = pd.geometry.lineSegment.new(250, self.startY, 250, -140)
        local travelTime = 3000 -- docelowo wiekszy
        local easingFunc = pd.easingFunctions.linear
        local animatorFly = gfx.animator.new(travelTime, segment, easingFunc)
        self:setAnimator(animatorFly)
    end
    pd.timer.new(2000, moveToTopArena)
    self.heroLocked = false
    self.introLock = true
    self.talking = false
    self.speechCloud = nil
    self.firstSpellDelay = 1000
    self:lockHero()
    pd.timer.new(1000, function()
        self:heroSay("Huh, and what the hell is that!?")
    end)
    pd.timer.new(3000, function()
        self:heroSay("Hey! You think I will let<br> just you go!?")
    end)
    self.abilityEnded = true
    self.initNewAttack = true
    self.timeBetweenSpells = 4000
    self.battleGroundEdited = false
    self.nextSpellTimer = nil
    self.fightStarted = false
    self:add()
end

function Azkavosh:lvlManage()
    if self.health < self.fullhp/2 then
        self.lvl = 2
        self.skull = 6
        self.flySpawn = 2000
        self.timeBetweenSpells = self.timeBetweenSpells - 250
    end
    if self.health < self.fullhp/3 then
        self.lvl = 3
        self.skull = 7
        self.flySpawn = 1700
        self.timeBetweenSpells = self.timeBetweenSpells - 500
    end
    if self.health < self.fullhp/4 then
        self.lvl = 4
        self.skull = 8
        self.flySpawn = 1500
        self.timeBetweenSpells = self.timeBetweenSpells - 1000
    end
    -- safety removal in case
    if self.health == 0 then
        function removeWithDelay()
            -- print("Check if this ever triggered")
            self:remove()
        end
        pd.timer.new(self.deathAnimation.endFrame * 100, removeWithDelay)
    end
end

function Azkavosh:triggerDeath()
    Azkavosh.super.triggerDeath(self)
    GAME_OBJECT.ladder:setStage('midtop', 'mid')
end

function Azkavosh:remove()
    if self.abilityTimer ~= nil then
        self.abilityTimer:remove()
        self.nextSpellTimer:remove()
    end
    Azkavosh.super.remove(self)
end

function Azkavosh:lockHero()
    self.heroLocked = true
    GAME_OBJECT:stopCrankMovement()
    GAME_OBJECT:stopHeroArrowShoot()
end

function Azkavosh:unlockHero()
    self.heroLocked = false
    GAME_OBJECT:startCrankMovement()
    GAME_OBJECT:startHeroArrowShoot()
end

-- Only one speech bubble at a time so lines never overlap.
function Azkavosh:heroSay(text)
    if self.speechCloud ~= nil then
        self.speechCloud:remove()
    end
    self.speechCloud = TalkCloud('hero', text)
end

function Azkavosh:say(text)
    if self.speechCloud ~= nil then
        self.speechCloud:remove()
    end
    self.speechCloud = TalkCloud('azkavosh', text, self.x - 25, self.y - 55, { pointerDirection = "right" })
end

function Azkavosh:startFightDialogue()
    self.talking = true
    self:lockHero()
    self:say("mmm funny<br>little human...")
    pd.timer.new(2000, function()
        self:say("die....")
    end)
    pd.timer.new(4000, function()
        self:heroSay("Who? Me?<br>Don't think so!")
    end)
    pd.timer.new(8000, function()
        self.talking = false
        self:unlockHero()
    end)
end

function Azkavosh:update()
    Azkavosh.super.update(self)
    if self.heroLocked == true then
        -- Game code can re-enable controls (e.g. after the intro), so keep them off.
        self:lockHero()
        if self.introLock == true and self.y <= 100 and not GAME_OBJECT.introActive then
            self.introLock = false
            self:unlockHero()
        end
    end
    if self.fightStarted == false then
        local ladder = GAME_OBJECT.ladder
        -- Once the helicopter is attached, the ladder carries the hero up to the arena by itself.
        if ladder.helicopter ~= nil and self.introLock == false and GAME_OBJECT.hero.position >= -161 then
            if self.heroLocked == false then
                self:lockHero()
            end
            ladder.position = math.max(-175, ladder.position - 3)
        end
        if GAME_OBJECT.hero.position < -161 then
            self.fightStarted = true
            self:startFightDialogue()
        end
        return
    end
    if self.talking == true then
        return
    end
    self:lvlManage()
    if self.health > 0 then
        self:manageSpecialAttackAnimations()
    end
    if self.currentAnimation == self.deathAnimation then
        for i = 1, #self.flyies do
            self.flyies[i]:triggerDeath()
            self.flyies[i].health = 0
        end
        if self.abilityTimer ~= nil then
            self.abilityTimer:remove()
        end
        if self.skullSprite ~= nil and self.skullSprite.abilityTimer ~= nil then
            self.skullSprite.abilityTimer:remove()
        end
    end
    if self.disappear == false and self.fadedAlpha <= 1 then
        local image = self.currentAnimation:image():fadedImage(self.fadedAlpha, 1)
        self:setImage(image)
        if self.fadedAlpha <= 1 then
            self.fadedAlpha = self.fadedAlpha + 0.1
        end
    end
    if self.disappear == true then
        local image = self.currentAnimation:image():fadedImage(self.fadedAlpha, 1)
        self:setImage(image)
        if self.fadedAlpha >= 0 then
            self.fadedAlpha = self.fadedAlpha - 0.1
        end
    end
    if self.fireSkullCount >= self.skull then
        self.abilityTimer:remove()
        self.inAbility = false
        self.currentAnimation = self.idleAnimation
        self.fireSkullCount = 0
    end
    if self.breathAnimator ~= nil and self.breathAnimator:ended() then
        self.inAbility = false
        self.currentAnimation = self.idleAnimation
        self.breathAnimator = nil
        self:setCollideRect(31,61,18,18)
        self.abilityTimer:remove()
    end
    if self.initNewAttack == true and self.abilityEnded == true then
        self.abilityEnded = false
        self.initNewAttack = false
        self.currentSpell = self.currentSpell + 1
        function initAttack()
            if self.health <= 0 then
                return
            end
            local spellNum
            if self.currentSpell <= 13 then
                spellNum = self.randomSequences[self.currentSequence][self.currentSpell]
            else
                spellNum = math.random(1,3)
            end
            -- Too many flies alive: replace the skull special with icepeak or fire skulls.
            if spellNum == 3 and self:aliveFlyCount() > 12 then
                spellNum = math.random(1, 2)
            end
            if spellNum == 1 then
                self:initBreath()
            end
            if spellNum == 2 then
                self:initSkullAttack()
            end
            if spellNum == 3 then
                self:initSpecialAttack()
            end
        end
        local spellDelay = self.firstSpellDelay or self.timeBetweenSpells
        self.firstSpellDelay = nil
        self.nextSpellTimer = pd.timer.new(spellDelay, initAttack)
    end
end

function Azkavosh:aliveFlyCount()
    local alive = {}
    for i = 1, #self.flyies do
        local fly = self.flyies[i]
        if fly.dead ~= true and fly.health > 0 then
            table.insert(alive, fly)
        end
    end
    self.flyies = alive
    return #alive
end

function Azkavosh:initBreath()
    self.inAbility = true
    self:flyUp()
    function breath()
        self:setCollideRect(17,51,27,18)
        local segment = pd.geometry.lineSegment.new(350, -410, 350, -7)
        local travelTime = 7467
        local easingFunc = pd.easingFunctions.linear
        local animatorFly = gfx.animator.new(travelTime, segment, easingFunc)
        self:setAnimator(animatorFly)
        self.breathAnimator = animatorFly
        self:breath()
        function endAttack()
            self.initNewAttack = true
            self.abilityEnded = true
        end
        pd.timer.new(travelTime, endAttack)
    end
    self.startFire = pd.timer.new(2000, breath)
end
function Azkavosh:initSkullAttack()
    self.inAbility = true
    self:flyUp()
    function spawn()
        self.currentAnimation = spawnAnimation
        local segment = pd.geometry.lineSegment.new(350, -290, 350, -40)
        local travelTime = 5385
        local easingFunc = pd.easingFunctions.linear
        local animatorFly = gfx.animator.new(travelTime, segment, easingFunc)
        function endAttack()
            self.initNewAttack = true
            self.abilityEnded = true
        end
        pd.timer.new(travelTime, endAttack)
        self:setAnimator(animatorFly)
        function spawnFireSkull()
            local skullX = self.x - 15
            local skullY = self.y + 53
            if self.fireSkullModifier == -1 then
                FireSkull(skullX, skullY, self, -1)
            else 
                FireSkull(skullX, skullY, self, 1)
            end
            self.fireSkullCount = self.fireSkullCount + 1
            self.fireSkullModifier = self.fireSkullModifier * -1
        end
        function fireWithDelay()
            self.abilityTimer = pd.timer.keyRepeatTimerWithDelay(5385 / self.skull,5385 / self.skull, spawnFireSkull)
        end
        pd.timer.new(1000, fireWithDelay)
        end
    self.startFire = pd.timer.new(2000,spawn)
end

function Azkavosh:initSpecialAttack()
    self.inAbility = true
    self:clearCollideRect()
    self.toggling = true
    toggleAnimation.frame = toggleAnimation.startFrame
    self.currentAnimation = toggleAnimation
end

function Azkavosh:manageSpecialAttackAnimations()
    if self.toggling == true and self.currentAnimation:isValid() == false then
        self.toggling = false
        self:setVisible(false)
        self.skullSprite = Skull(self.x, self.y, self)
    end
    if self.showing == true and self.currentAnimation:isValid() == false then
        self.showing = false
        self.inAbility = false
        self.currentAnimation = self.idleAnimation
        self:setCollideRect(31,61,18,18)
    end
end

function Azkavosh:showFromSkull(x, y)
    self:moveTo(x, y)
    self:setVisible(true)
    self.showing = true
    showAnimation.frame = showAnimation.startFrame
    self.currentAnimation = showAnimation
end

function Azkavosh:flyUp()
    self.currentAnimation = self.flyupAnimation
    local animator = self:generateUpLinePattern()
    self:setAnimator(animator)
end

function Azkavosh:breath()
    function fire()
        self.attackAnimation.frame = 1
        self.currentAnimation = self.attackAnimation
        AzkavoshProjectile(self.x - 30, self.y, projectileAnimation, 2, 5, 1)
    end
    function startFireing()
        self.abilityTimer = pd.timer.keyRepeatTimerWithDelay(800, 800, fire)
    end
    pd.timer.new(300, startFireing)

end

function Azkavosh:death()
end

class("AzkavoshProjectile").extends(BossProjectile)
function AzkavoshProjectile:init(x, y, animation, attackProjectileSpeed, dmg, frameStart)
    AzkavoshProjectile.super.init(self, x, y, animation, attackProjectileSpeed, dmg, frameStart)
    self.attackProjectileSpeed = 210
    self:setCollideRect(0, 19, 30, 2)
    self.hitOffsetX, self.hitOffsetY, self.hitWidth, self.hitHeight = 0, 19, 30, 2
    self:add()

end

-- Flies in a horizontal line toward the hero's side (the ladder)
function AzkavoshProjectile:generateProjectilePattern(x, y)
    local ladder = GAME_OBJECT and GAME_OBJECT.ladder
    local targetX = (ladder and ladder.x or (x - 350)) - 50
    local startX = x - 15
    local startY = y - 10
    local segment = pd.geometry.lineSegment.new(startX, startY, targetX, startY)
    local travelTime = math.max(700, (segment:length() / 216) * 1000)
    return gfx.animator.new(travelTime, segment, pd.easingFunctions.linear)
end

function AzkavoshProjectile:update()
    -- Not calling BossProjectile:update: it removes projectiles on tower contact without dealing damage.
    self:setImage(self.currentAnimation:image())
    self:moveTo(self.currentAnimator:currentValue())
    if self.currentAnimator:ended() then
        self:remove()
        return
    end
    applyHitToLadder(self)
end

function applyHitToLadder(projectile)
    local ladder = GAME_OBJECT and GAME_OBJECT.ladder
    if projectile.hit == true or ladder == nil or GAME_OBJECT.gameEnded then
        return
    end
    -- World-space boxes from sprite bounds plus the known collide offsets (collide APIs are sprite-relative).
    local bx, by = projectile:getBounds()
    local px, py, pw, ph = bx + (projectile.hitOffsetX or 0), by + (projectile.hitOffsetY or 0),
        projectile.hitWidth or 30, projectile.hitHeight or 10
    -- The ladder's collide box excludes its top 20px (the helicopter attachment area).
    local lbx, lby, lw, lfullH = ladder:getBounds()
    local lx, ly, lh = lbx, lby + 20, lfullH - 20
    if px < lx + lw and px + pw > lx and py < ly + lh and py + ph > ly then
        projectile.hit = true
        ladder:applyHit(projectile.dmg)
        projectile:remove()
    end
end

function Azkavosh:generateUpLinePattern()
    local x = self.x 
    local y = self.y
    local segment = pd.geometry.lineSegment.new(x, y, x, y - 500)
    local travelTime = 2000
    local easingFunc = pd.easingFunctions.linear
    local animatorFly = gfx.animator.new(travelTime, segment, easingFunc)
    return animatorFly
end

class("Skull").extends(gfx.sprite)
function Skull:init(x, y, azkavosh)
    Skull.super.init(self)
    self:moveTo(x - 20, y)
    local animator = self:generateChaoticPattern(self.x, self.y)
    self.animator = animator
    self:setAnimator(animator)
    self.currentAnimation = skullAnimation
    self:setCollideRect(26,56,24,24)
    self:setGroups(COLLISION_GROUPS.enemies)
    self:setCollidesWithGroups(COLLISION_GROUPS.arrow)
    self:setTag(ENEMY_TAG)
    self.demon = azkavosh
    self.damaged = false
    self.canUpdateDamage = true
    self.attackTime = 12000
    self.flyies = {}
    self.blinkStart = pd.getCurrentTimeMilliseconds()
    function initSpawn()
        function spawnFly()
            if self.demon.health <= 0 or self.demon:aliveFlyCount() >= 12 then
                return
            end
            -- The skull wanders past the screen edges and above/below the hero's shooting range;
            -- clamp so flies only appear where arrows can actually reach them.
            local flyX = math.max(60, math.min(380, self.x)) - 20
            local flyY = math.max(-190, math.min(-30, self.y))
            local fly = Fly(1, flyY, "line", 1, 2, 2)
            fly.readyToFire = true
            fly:moveTo(flyX, flyY)
            fly.countForEnd = false
            table.insert(self.demon.flyies, fly) 
        end
        self.abilityTimer = pd.timer.keyRepeatTimerWithDelay(self.demon.flySpawn,self.demon.flySpawn, spawnFly)
        
    end
    pd.timer.new(self.demon.flySpawn, initSpawn)
    function endAttack()
        azkavosh.initNewAttack = true
        azkavosh.abilityEnded = true
    end
    pd.timer.new(self.attackTime, endAttack)
    self:add()
end

function Skull:manageDamage()
    local overlappingSprites = self:overlappingSprites()
    for i = 1, #overlappingSprites do
        local other = overlappingSprites[i]
        tag = other:getTag()
        local isGoldKill = (tag == HERO_PROJECTILE_TAG or tag == HERO_SPECIAL_PROJECTILE_TAG) and other.isGoldArrow
        local canHit = not other.hit
        if other.canDamageEnemy then canHit = other:canDamageEnemy(self) end
        if tag == HERO_SPECIAL_PROJECTILE_TAG or (tag == HERO_PROJECTILE_TAG and canHit and self.demon.health > 0) then
            if tag == HERO_PROJECTILE_TAG then
                other:removeOnHit(self)
            end
            other.hit = true
            self.demon.health = self.demon.health - 1
            self.hit = true
            if self.demon.health <= 0 and self.demon.dead == false then
                self.demon.dead = true
                self.demon:triggerDeath()
                self.damaged = false
                GAME_OBJECT.score = GAME_OBJECT.score + self.demon.scoreValue * GAME_OBJECT.streakValue
                if isGoldKill then
                    GAME_OBJECT.currentCoins = (GAME_OBJECT.currentCoins or 0) + (other.goldCoinValue or 0)
                end
            elseif self.demon.health > 0 and self.demon.dead == false then
                self.damaged = true
            end
            if other.className == ARROW_CLASS then
                GAME_OBJECT:updateCombo()
            end
            
        end
    end
    -- Only invert the image (and schedule the revert timer) once per hit, instead of every
    -- frame -- and previously once per overlapping sprite inside the loop above, which could
    -- fire multiple times in a single frame.
    if self.damaged and self.canUpdateDamage then
        self.canUpdateDamage = false
        self:setImage(self.currentAnimation:image():invertedImage())
        local function reverseBackImage()
            self:setImage(self:getImage():invertedImage())
            self.damaged = false
            self.canUpdateDamage = true
        end
        pd.timer.new(150, reverseBackImage)
    end
end

function Skull:update()
    Skull.super.update(self)
    if self.demon.health <= 0 then
        self.demon:moveTo(self.x, self.y)
        self.demon:setVisible(true)
        if self.abilityTimer~= nil then
            self.abilityTimer:remove()
        end
        self:remove()
    end
    -- The skull form blinks: normal and inverted colors, switching every second.
    local blinkInverted = math.floor((pd.getCurrentTimeMilliseconds() - self.blinkStart) / 1000) % 2 == 1
    local skullImage = self.currentAnimation:image()
    if blinkInverted then
        self.invertedSkullImage = self.invertedSkullImage or skullImage:invertedImage()
        skullImage = self.invertedSkullImage
    end
    self:setImage(skullImage)
    if self.animator:ended() then
        self.demon:showFromSkull(self.x, self.y)
        if self.abilityTimer~= nil then
            self.abilityTimer:remove()
        end
        self:remove()
    end
    self:manageDamage()
end

function Skull:generateChaoticPattern(x,y)
    local durations = {}
    local easingFunctions = {}
    local segments = {}
    local cycles = 7
    local randomNum = math.random(1,60)
    local points = {
        pd.geometry.point.new(x, y),
        pd.geometry.point.new(150 + randomNum, -30),
        pd.geometry.point.new(150 + math.random(10,90), -math.random(20,90)),
        pd.geometry.point.new(150 - math.random(10,80), -math.random(110,210)),
        pd.geometry.point.new(250 + randomNum, -200),
        pd.geometry.point.new(350 + randomNum, -190),
        pd.geometry.point.new(350 - math.random(10,90), -math.random(110,210)),
        pd.geometry.point.new(350 + math.random(10,80), -math.random(20,90)),
        pd.geometry.point.new(350 + randomNum, -30),
        pd.geometry.point.new(math.random(200,300), -math.random(20,180)),
    }
    table.insert(durations, 12000)
    table.insert(easingFunctions, pd.easingFunctions.linear)
    table.insert(segments, pd.geometry.polygon.new(points))
    
    local animatorFly = gfx.animator.new(durations, segments, easingFunctions)
    return animatorFly
end

class("FireSkull").extends(gfx.sprite)
function FireSkull:init(x, y, azkavosh, modifier)
    FireSkull.super.init(self)
    self:moveTo(x,y)
    local animator = self:generateLinePattern(modifier)
    self.animator = animator
    self:setAnimator(animator)
    self.currentAnimation = fireSkullAnimation
    self:setCollideRect(5,15,25,25)
    self.hitOffsetX, self.hitOffsetY, self.hitWidth, self.hitHeight = 5, 15, 25, 25
    self:setGroups(COLLISION_GROUPS.projectiles)
    self:setCollidesWithGroups({COLLISION_GROUPS.ladder})
    self:setTag(ENEMY_PROJECTILE_TAG)
    self.demon = azkavosh
    self.damaged = false
    self.dmg = 5
    self.hit = false
    function remove()
        self:remove()
    end
    pd.timer.new(4500, remove)
    self:add()
end

function FireSkull:update()
    FireSkull.super.update(self)
    self:setImage(self.currentAnimation:image())
    applyHitToLadder(self)
end

function FireSkull:generateLinePattern(modifier)
    local x = self.x
    local y = self.y
    local ladder = GAME_OBJECT and GAME_OBJECT.ladder
    local targetX = ladder and ladder.x or -50
    local targetY = ladder and ladder.y or (GAME_OBJECT and GAME_OBJECT.hero and GAME_OBJECT.hero.y or y)
    local dx, dy = targetX - x, targetY - y
    local len = math.sqrt(dx * dx + dy * dy)
    if len > 0 then
        targetX = targetX + dx / len * 50
        targetY = targetY + dy / len * 50
    end
    local segment = pd.geometry.lineSegment.new(x, y, targetX, targetY)
    local travelTime = 4385
    local easingFunc = pd.easingFunctions.inSine
    local animatorFly = gfx.animator.new(travelTime, segment, easingFunc)
    return animatorFly
end