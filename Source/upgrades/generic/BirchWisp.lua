import 'CoreLibs/graphics.lua'
import 'CoreLibs/sprites'
import 'CoreLibs/animation'
import 'CoreLibs/animator'
import 'CoreLibs/crank'
import 'CoreLibs/frameTimer'
import 'CoreLibs/timer'
import 'upgrades/upgrades'
import 'upgrades/generic/GenericWisp'

local gfx = playdate.graphics
local pd = playdate

local wispTable, result = gfx.imagetable.new("images/upgrades/generic/birchWisp/birchWisp")
local wispTableAnimation = gfx.animation.loop.new(100, wispTable)
local WISP_MARGIN = 14

local existingButtonSprite = nil

class('BirchWisp').extends(Upgrade)
function BirchWisp:init(active, lvl)
    self.id = "bw"
    self.upgradeType = "abilites"
    self.lvl = lvl
    self.lvlShop  = lvl
    self.longDescription = "Destroy Birch Wisp to fire the current special arrow without using quiver ammo for 10 sec."
    self.active = active
    self.name = "Birch Wisp"
    self.descriptionLvlOne = "Current special arrow is unlimited for 10 sec. Cd 60 sec."
    self.descriptionLvlTwo = "Current special arrow is unlimited for 10 sec. Cd 45 sec."
    self.descriptionLvlThree = "Current special arrow is unlimited for 10 sec. Cd 30 sec."
    self.description = self.descriptionLvlOne
    self.image = "images/upgrades/generic/birchWisp/BirchWispIcon.png"
    self.modifiers = {60,45,30}
    self.modifiersActive = {5,7,10}
    self.defaultCooldown = 40
    self.cooldown = self.defaultCooldown - COOLDOWN_MODIFIER * self.defaultCooldown
    self.cost = {1, 2, 3}
end

function BirchWisp:apply()
    if existingButtonSprite == nil then
        existingButtonSprite = BirchWispAbility(self.cooldown)
    end
    existingButtonSprite.cd = self.modifiers[self.lvl]
end

function BirchWisp:onLevelStart()
    if existingButtonSprite then
        existingButtonSprite:scheduleLevelSpawn()
    end
end

class('BirchWispAbility').extends(GenericWispAbility)
function BirchWispAbility:init(cd)
    BirchWispAbility.super.init(self)
    self.currentAnimation = wispTableAnimation
    self.cd = cd
    self.active = 10
    self.isFlying = false
    self:setVisible(false)
    self:moveTo(-100, -100)
    self:add()
end

function BirchWispAbility:update()
    BirchWispAbility.super.update(self)
    self:setImage(self.currentAnimation:image())
    if self.isFlying and not self.touched and not GAME_OBJECT.pause then
        self:moveTowardTarget()
    end
end

function BirchWispAbility:scheduleLevelSpawn()
    if self.levelSpawnTimer then
        self.levelSpawnTimer:remove()
        self.levelSpawnTimer = nil
    end
    self:hide()
    if GAME_OBJECT:isBossLevel() then
        return
    end

    self.levelSpawnTimer = pd.timer.new(math.random(30, 60) * 1000, function()
        self.levelSpawnTimer = nil
        if not GAME_OBJECT.gameEnded and not GAME_OBJECT.lvlEnded
            and not GAME_OBJECT:isBossLevel() then
            local screenWidth, screenHeight = pd.display.getSize()
            local offsetX, offsetY = gfx.getDrawOffset()
            self.touched = false
            self.isFlying = true
            self.currentAnimation = wispTableAnimation
            self:moveTo(
                math.random(WISP_MARGIN, screenWidth - WISP_MARGIN) - offsetX,
                math.random(WISP_MARGIN, screenHeight - WISP_MARGIN) - offsetY
            )
            self:chooseTarget()
            self:setVisible(true)
        end
    end)
end

function BirchWispAbility:chooseTarget()
    local screenWidth, screenHeight = pd.display.getSize()
    self.targetX = math.random(WISP_MARGIN, screenWidth - WISP_MARGIN)
    self.targetY = math.random(WISP_MARGIN, screenHeight - WISP_MARGIN)
    self.moveSpeed = math.random(8, 14) / 10
end

function BirchWispAbility:moveTowardTarget()
    local offsetX, offsetY = gfx.getDrawOffset()
    local screenX, screenY = self.x + offsetX, self.y + offsetY
    local dx, dy = self.targetX - screenX, self.targetY - screenY
    local distance = math.sqrt(dx * dx + dy * dy)
    if distance <= self.moveSpeed then
        self:moveBy(dx, dy)
        self:chooseTarget()
        return
    end
    self:moveBy(dx / distance * self.moveSpeed, dy / distance * self.moveSpeed)
end

function BirchWispAbility:onDestroyed()
    self:hide()
end

function BirchWispAbility:hide()
    self.touched = false
    self.isFlying = false
    self:setVisible(false)
    self:moveTo(-100, -100)
end

function BirchWispAbility:applyUpgrade()
    GAME_OBJECT.hero.quiverBirch = true
    local function stop()
        GAME_OBJECT.hero.quiverBirch = false
    end 
    pd.timer.new(self.active * 1000, stop)
end