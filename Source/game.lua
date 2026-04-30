import "env"
import 'CoreLibs/graphics.lua'
import 'CoreLibs/sprites'
import 'CoreLibs/animation'
import 'CoreLibs/crank'
import 'CoreLibs/frameTimer'
import 'CoreLibs/timer'
import "arrow"
import "hero"
import "enemies/fly"
import "enemies/buzzin"
import "enemies/hopper"
import "enemies/warlock"
import "enemies/ghost"
import "enemies/azkavosh"
import "enemies/krobelus"
import "enemies/dreadlord"
import "screen"
import "scenerio"
import "elevator"
import "panel"
import "upgrades/upgrades"
import "upgrades/abilities/aeonShield"
import "talk"
import "summary"

local gfx = playdate.graphics
local pd = playdate

class('Game').extends()
function Game:init(difficulty, lvl, score, spriteCount)
  self.state = "Menu"
  self.patterns = DIFFICULTY_MED_PATTERNS
  self.currentLvl = lvl
  self.score = score
  self.hero = Hero()
  self.heroIndicator = HeroIndicator(self.hero)
  self.ladder = Ladder()
  self.ground = Ground()
  self.tower = Tower()
  self.rotor = Rotor()
  self.line = Line()
  self.panel = TopPanel(self)
  self.upgrades = Upgrades()
  self.spawnBasic = 40
  self.lvlSpawnTime = 3
  self.lvlTimeAddition = 0
  self.flyCount = 1
  self.buzzinCount = 1
  self.hopperCount = 1
  self.metalHeadCount = 1
  self.necroCount = 1
  self.phantomCount = 1
  self.warlockCount = 1
  self.dreadlordCount = 1
  self.hellminerCount = 1
  self.enemyPool = {}
  self.spriteCount = spriteCount
  self.spawnedEnemiesCount = 0
  self.spawningStopped = false
  self.lvlEnded = false
  self.pause = false
  self.upgradeMenuActive = false
  self.lastLvl = 15
  self.streakValue = 0
  self.endStreakValue = 15
  self.currentCoins = 0
  self.enemiesStop = false
  self.enemiesDontAttack = false
  self.gameEnded = false
  self.soulAddition = 5
  self.activateSpree = false
  self.talks = {
    firstblood = true,
    afterSpree = true,
    motivating = true,
    afterBoss = true,
    win = true,
    death = true,
  }
  self.freeReroll = 0
  self.canTalk = true
  self.heroTalk = nil
  self.motivate = false
  self.reRollCost = 3
  self.aeonShieldActivated = false
  self.bulletStormActivated = false
  self.crescentBeamActivated = false
  self.razorWispActivated = false
  self:startLvl()
end

function Game:startLvl()
  if self.gameEnded == true then
    return
  end
    self.currentLvl = self.currentLvl+1
    self.lvlEnded = false
    self.pause = false
    self.upgradeMenuActive = false
    self.lvlSpawnTime = self.lvlSpawnTime + self.lvlTimeAddition
    self:spawnEnemies()
end

function Game:endLvl()
    self.lvlEnded = true
    self.pause = true
    self.upgradeMenuActive = true
    self.spawningStopped = false
    local function reset()
        self.lvlEnded = false
    end

    pd.timer.new(1000,reset)
    LvlSummary()
    -- GAME_OBJECT:startLvl()
end

function Game:updateCombo()
  if self.streakValue < self.endStreakValue then
    self.streakValue = self.streakValue + self.soulAddition
    if self.streakValue >= self.endStreakValue then
        self.streakValue = self.endStreakValue
        self.activateSpree = true
        local function reset()
            self.activateSpree = false
        end
        pd.timer.new(1000, reset)
    end
  end
end

function Game:endCombo()
    self.motivate = true
    self.streakValue = 0
    local function reset()
        self.motivate = false
    end
    pd.timer.new(1000, reset)
end

function Game:spawnEnemies()

  --BOSS LVLS COME FIRST 
  -- if self.currentLvl == 1 then
  --   self:generateEnemies(Azkavosh, self.warlockCount)
  --   self.ladder:setStage('midtop', 'top')
  --   -- return --skips small monsters
  --   -- GO up
  -- end
  if self.currentLvl >= 0 then
      self:generateEnemies(Fly, self.flyCount)
      self:generateEnemies(Buzzin, self.flyCount)
      self:generateEnemies(Buzzin, self.flyCount)
      self:generateEnemies(Buzzin, self.flyCount)
      self:generateEnemies(Buzzin, self.flyCount)
      self:generateEnemies(Buzzin, self.flyCount)
      self:generateEnemies(Buzzin, self.flyCount)
      self:generateEnemies(Hopper, self.flyCount)
      self:generateEnemies(Warlock, self.flyCount)
      self:generateEnemies(Krobelus, self.flyCount)
      self:generateEnemies(Fly, self.flyCount)
      self.flyCount = self.flyCount + math.random(0,1)
      self:generateEnemies(Fly, self.flyCount)
      self:generateEnemies(Buzzin, self.flyCount)
      self:generateEnemies(Buzzin, self.flyCount)
      self:generateEnemies(Buzzin, self.flyCount)
      self:generateEnemies(Buzzin, self.flyCount)
      self:generateEnemies(Buzzin, self.flyCount)
      self:generateEnemies(Buzzin, self.flyCount)
      self:generateEnemies(Hopper, self.flyCount)
      self:generateEnemies(Warlock, self.flyCount)
      self:generateEnemies(Krobelus, self.flyCount)
      self:generateEnemies(Fly, self.flyCount)
      self.flyCount = self.flyCount + math.random(0,1)
  end
  -- if 0 < self.currentLvl then
  --     self:generateEnemies(Buzzin, self.buzzinCount)
  --     if math.random(0,1) == 1 then
  --       self.buzzinCount = self.buzzinCount + 1
  --     end
  -- end
  -- if 0 < self.currentLvl then
  --   self:generateEnemies(Hopper, self.hopperCount)
  --   if math.random(0,2) == 1 then
  --     self.hopperCount = self.hopperCount + 1
  --   end
  -- end
  -- if 5 < self.currentLvl then
  --   self:generateEnemies(Metalhead, self.metalHeadCount)
  --   if self.currentLvl%2 == 0 then
  --     self.metalHeadCount = self.metalHeadCount + 1
  --   end
  -- end
  -- if 7 < self.currentLvl then
  --   self:generateEnemies(Necro, self.necroCount)
  --   if math.random(0,2) == 1 then
  --     self.necroCount = self.necroCount + 1
  --   end
  -- end
  -- if 9 < self.currentLvl then
  --   self:generateEnemies(Phantom, self.phantomCount)
  --   if self.currentLvl%3 == 0 then
  --     self.phantomCount = self.phantomCount + 1
  --   end
  -- end
  -- if 0 < self.currentLvl then
  --   self:generateEnemies(Ghost, self.warlockCount)
  --   if math.random(0,3) == 1 then
  --     self.warlockCount = self.warlockCount + 1
  --   end
  -- end
  
  -- if 13 < self.currentLvl then
  --   self:generateEnemies(Dreadlord, self.dreadlordCount)
  --   if math.random(0,3) == 1 then
  --     self.dreadlordCount = self.dreadlordCount + 1
  --   end
  -- end
  -- if 15 < self.currentLvl then
  --   self:generateEnemies(Hellminer, self.hellminerCount)
  --   if math.random(0,3) == 1 then
  --     self.hellminerCount = self.hellminerCount + 1
  --   end
  -- end
  -- if self.currentLvl == 18 then
  --   self:generateEnemies(ENEMIES_LVL_THREE[math.random(1,3)], 1)
  -- end
  -- if self.currentLvl == 19 then
  --   self:generateEnemies(ENEMIES_LVL_THREE[math.random(1,3)], 1)
  -- end
  -- if self.currentLvl == 20 then
  --   self:generateEnemies(ENEMIES_LVL_THREE[math.random(1,3)], 1)
  -- end
end

function Game:spawnFlyies(count)
end

function Game:generateEnemies(enemy, spawnAmount)
    local randDelay = math.random(1,60) * 100
    local interval = self.lvlSpawnTime / spawnAmount * 1000
    local count = 0
    if randDelay >= interval then
      randDelay = interval
    end
    local function stopSpawning(timer)
      self.spawningStopped = true
      timer:remove()
    end
    local function spawn()
      if self.gameEnded == true then
        return
      end
      count = count + 1
      if count <= spawnAmount then
        local randY = math.random(1,24)
        local randPatterns = math.random(1,5)
        self.spawnedEnemiesCount = self.spawnedEnemiesCount + 1
        -- enemy(4,330 - randY * 10, "line", 1, 2, 6) --self.patterns[randPatterns], 1, 2, 6)
        enemy(4,200, "line", 1, 2, 6)
      end
    end
    local function startSpawning()
      local timer = pd.timer.keyRepeatTimerWithDelay(interval, interval, spawn)
      pd.timer.new(self.lvlSpawnTime * 1000, stopSpawning, timer)
    end
    pd.timer.new(randDelay, startSpawning)
end

function Game:stopCrankMovement()
  self.hero.canMove = false
  self.ladder.canMove = false
end

function Game:startCrankMovement()
  self.hero.canMove = true
  self.ladder.canMove = true
end

function Game:startHeroArrowShoot()
  self.hero.canShoot = true
end

function Game:stopHeroArrowShoot()
  self.hero.canShoot = false
end

function Game:stopNormalControls(skipEnemies)
  self:stopCrankMovement()
  self:stopHeroArrowShoot()
  self.hero.inAbility = true
  if skipEnemies then
    return
  end
  self.enemiesStop = true

end

function Game:startNormalControls()
  self:startCrankMovement()
  self:startHeroArrowShoot()
  self.hero.inAbility = false
  self.enemiesStop = false
end

function Game:endGame()
  self.gameEnded = true
end

function Game:watchGameEvents()
    if self.hero.talks == false then
        if self.tower.hp >= 0 and self.canTalk and self.score > 0 and self.talks.firstblood == true then
            self.talks.firstblood = false
            self:resetTalk()
            self.heroTalk = AddCloud('hero', 'firstBlood')
        end
        if self.tower.hp >= 0 and self.canTalk and self.activateSpree and self.talks.afterSpree == true then
            self.talks.afterSpree = false
            self:resetTalk()
            self.heroTalk = AddCloud('hero', 'afterSpree')
        end
        if self.tower.hp >= 0 and self.canTalk and self.lvlEnded == true and 
            (self.lvl == 6 or self.lvl == 12 or self.lvl == 16) and 
            self.talks.afterBoss == true then
            self.talks.afterBoss = false
            self:resetTalk()
            self.heroTalk = AddCloud('hero', 'afterBoss')
        end
        if self.tower.hp >= 0 and self.canTalk and self.lvlEnded == true and self.talks.win == true then
            self.talks.win = false
            self:resetTalk()
            self.heroTalk = AddCloud('hero', 'win')
        end
        
        if self.tower.hp >= 0 and self.currentLvl > 5 and self.canTalk and self.motivate == true and self.talks.motivating == true
            or self.canTalk and self.tower.hp == 70 and self.talks.motivating == true
            or self.canTalk and self.tower.hp == 50 and self.talks.motivating == true
            or self.canTalk and self.tower.hp == 20 and self.talks.motivating == true
        then
            self.talks.motivating = false
            self:resetTalk()
            self.heroTalk = AddCloud('hero', 'motivating')
        end
    end
    if self.gameEnded == true and self.tower.hp <= 0 and self.talks.death == true then
        self.talks.death = false
        self:resetTalk()
        if self.heroTalk ~=nil then
            self.heroTalk:remove()
        end
        AddCloud('hero', 'death')
    end
end

function Game:resetTalk(reset)
  local timerS = 30
  self.canTalk = false
  self.hero.talks = true
  local function resetTalk()
    self.canTalk = true
    self.talks.afterBoss = true
    self.talks.win = true
  end
  local function resetTalkLonger()
    self.canTalk = true
    self.talks.motivating = true
    self.talks.afterSpree = true
  end
  local function finishTalking()
    self.hero.talks = false
  end
  pd.timer.new(6000, finishTalking)
  pd.timer.new(timerS * 1000, resetTalk)
  pd.timer.new(timerS * 5000, resetTalkLonger)
end
