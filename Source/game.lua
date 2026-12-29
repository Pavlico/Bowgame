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
import "enemies/witch"
import "enemies/spawneye"
import "enemies/marowak"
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

-- DEBUG/TEST AID: set to Buzzin, Hopper, Warlock, Krobelus, Fly, SpawnEye, or Marowak
-- to make every enemy in every wave spawn as that single type (same total enemy count as
-- the level's plan would normally produce), to isolate which enemy type causes an FPS drop.
-- Buzzin has a special debug wave below that spawns 5 at a time. nil = normal play.
DEBUG_FORCE_ENEMY_TYPE = nil

-- TEST AEON SHIELD: debug-only loadout used for manual Aeon Shield testing.
-- Keep this disabled during normal gameplay.
-- DEBUG/TEST AID: instantly equips a giga ability plus chosen shield/generic upgrades at
-- chosen levels when the game starts, skipping the shop grind entirely, so a specific
-- ability/upgrade combo can be tested right away. Applied in main.lua's pd.start().
-- Giga ability ids: "as" Aeon Shield, "bs" Bullet Storm, "rw" Razor Wisp.
-- Eclipse Beams ("eb") was moved to normal upgrades and can be tested via `generic` below.
-- Shield upgrade ids (only relevant when ability == "as"): "aa" Aeon Arrow, "ad" Aeon Device,
-- "ar" Aeon Replenish, "ats" Aeon Time Stone, "ag" Aeon Gold Arrow. Generic upgrade ids: see Source/upgrades/generic.
DEBUG_TEST_LOADOUT_ENABLED = false
DEBUG_TEST_STARTING_WISP_SHOP = true
DEBUG_TEST_SOUL_VALUE = 9
-- DEBUG/TEST AID: force-open the primary ability picker shortly after each level starts.
-- Useful to quickly verify the 3-choice ability layout after moving Eclipse Beams out.
DEBUG_TEST_SHOW_ABILITY_MENU_ON_LEVEL_START = false
DEBUG_TEST_SHOW_ABILITY_MENU_ONLY_ONCE = true
DEBUG_TEST_LOADOUT = {
  shield = {},
  generic = {
    aw = 1, -- Elven Window
    eq = 1, -- Elven Quiver
    -- eb = 1,
    -- sm = 1,
  },
}

-- Maps each enemy class table to its name, since Game only ever sees the class table
-- (e.g. from a level plan entry) but the alive-count tracking in DefaultEnemy keys off
-- self.className (a string) on the instances themselves.
ENEMY_NAME = { [Fly] = "Fly", [Buzzin] = "Buzzin", [Hopper] = "Hopper", [Warlock] = "Warlock", [Krobelus] = "Krobelus", [Witch] = "Witch", [SpawnEye] = "SpawnEye", [Marowak] = "Marowak" }

-- How many of each enemy type may be alive at the same time. Spawning simply waits
-- (retries next tick) instead of skipping the enemy once a type is at its cap.
ENEMY_MAX_ALIVE = {
  Fly = 10,
  Buzzin = 10,
  Hopper = 30,
  Warlock = 5,
  Krobelus = 3,
  Witch = 1,
  SpawnEye = 1,
  Marowak = 2,
}

-- Enemies that actually fire projectiles (as opposed to Hopper's body-slam or Warlock's
-- shield). Keeping the number of simultaneous shooters capped keeps projectile-related
-- collision/animator cost bounded regardless of how many enemies are alive overall.
ENEMY_FIRES_PROJECTILES = { Fly = true, Buzzin = true, Krobelus = true, Witch = true, Marowak = true }
MAX_PROJECTILE_ENEMIES_ALIVE = 10

-- Fly waves feel good bunched up, so only Fly spawns quickly back-to-back (a real "wave").
-- Every other enemy type trickles in one at a time instead of flooding in together.
WAVE_ENEMY_TYPES = { Fly = true }
FAST_SPAWN_INTERVAL = 150
TRICKLE_SPAWN_INTERVAL = 900

-- Levels now run 5x longer (more total enemies over the level) since enemies mostly
-- trickle in one at a time rather than all spawning together.
LEVEL_LENGTH_MULTIPLIER = 5

-- Per-level enemy composition: introduce one new type at a time, then lean into heavy
-- Warlock/Hopper waves later. Falls back to the last defined level for anything beyond
-- this list (matches Game.lastLvl = 16). Ordinary enemy counts are pre-multiplier;
-- boss plans spawn their listed count.
LEVEL_ENEMY_PLANS = {
  [1]  = { { Fly, 3, true } }, -- TEST: exactly 3 flies (third field = skip LEVEL_LENGTH_MULTIPLIER)
  [2]  = { { Buzzin, 6 }, { Warlock, 2 } },
  [3]  = { { Krobelus, 2 }, { Warlock, 3 } },
  [4]  = { { Fly, 6 }, { Buzzin, 6 }, { Warlock, 2 } },
  [5]  = { { Buzzin, 6 }, { Hopper, 10 } },
  [6]  = { { Hopper, 20 }, { Buzzin, 4 } },
  [7]  = { { Warlock, 5 }, { Krobelus, 3 }, { Fly, 4 } },
  [8]  = { { Fly, 8 }, { Buzzin, 8 }, { Warlock, 3 } },
  [9]  = { { Hopper, 25 }, { Warlock, 3 } },
  [10] = { { Krobelus, 3 }, { Warlock, 5 }, { Buzzin, 6 } },
  [11] = { { Fly, 8 }, { Buzzin, 8 }, { Hopper, 15 } },
  [12] = { { Warlock, 5 }, { Hopper, 20 }, { Krobelus, 2 } },
  [13] = { { Buzzin, 10 }, { Krobelus, 3 }, { Fly, 6 } },
  [14] = { { Hopper, 5 }, { Fly, 8 },{ Warlock, 2 } },
  [15] = { { Fly, 8 }, { Buzzin, 10 }, { Hopper, 20 }, { Warlock, 5 }, { Krobelus, 3 } },
  [16] = { { Azkavosh, 1 } },
}

class('Game').extends()
function Game:init(difficulty, lvl, score, spriteCount)
  self.state = "Menu"
  self.patterns = DIFFICULTY_MED_PATTERNS
  self.currentLvl = lvl
  self.score = score
  initBg()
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
  self.spawnQueue = {}
  self.spawnQueueIndex = 1
  self.spawnTimer = nil
  self.lvlEnded = false
  self.pause = false
  self.upgradeMenuActive = false
  self.lastLvl = 16
  self.streakValue = DEBUG_TEST_SOUL_VALUE or 0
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
  self.debugAbilityMenuShown = false
  self:startIntro()
  self:startLvl()
end

-- Level 1 intro: the ladder (with the hero) descends from above the screen and the
-- player gets control only once it reaches the starting position.
function Game:startIntro()
  self.introActive = true
  self.introStartPosition = -80
  self.introTargetPosition = self.ladder.position
  self.ladder.position = self.introStartPosition
  self.hero.canMove = false
  self.hero.canShoot = false
  self.ladder.canMove = false
  -- Keep the camera at the final starting framing while the hero descends.
  local x = gfx.getDrawOffset()
  local offsetY = math.max(self.ladder.offsetYMin, math.min(self.ladder.offsetYMax, -self.introTargetPosition + 80))
  gfx.setDrawOffset(x, offsetY)
end

function Game:updateIntro()
  local ladder = self.ladder
  local remaining = self.introTargetPosition - ladder.position
  local speed = math.max(1, math.min(6, remaining * 0.08))
  if remaining <= speed then
    ladder.position = self.introTargetPosition
    self:finishIntro()
    return
  end
  ladder.position = ladder.position + speed
end

function Game:finishIntro()
  self.introActive = false
  self:startCrankMovement()
  self:startHeroArrowShoot()
  -- TEST: open the regular upgrade shop with the three wisp upgrades before level 1 begins.
  -- Exiting it with B calls startLvl, which then starts level 1 as usual.
  if DEBUG_TEST_STARTING_WISP_SHOP and not self.debugWispShopShown then
    self.debugWispShopShown = true
    self.currentLvl = self.currentLvl - 1
    self.currentCoins = math.max(self.currentCoins, 10)
    self.upgrades:setCurrentMenuUpgrades({
      self.upgrades:getById("bw"),
      self.upgrades:getById("ow"),
      self.upgrades:getById("ww")
    })
    self.pause = true
    self.upgradeMenuActive = true
    UpgradesGridFacade()
    return
  end
  self:spawnEnemies()
end

function Game:startLvl()
  if self.gameEnded == true then
    return
  end
    self.currentLvl = self.currentLvl+1
    if self.currentLvl > self.lastLvl then
      return
    end
    self.lvlEnded = false
    self.pause = false
    self.upgradeMenuActive = false
    self.spawningStopped = false
    self.spawnQueue = {}
    self.spawnQueueIndex = 1
    self.lvlSpawnTime = self.lvlSpawnTime + self.lvlTimeAddition

    if DEBUG_TEST_LOADOUT_ENABLED then
      self.upgrades:setCurrentMenuUpgrades({
        self.upgrades:getById("ar"),
        self.upgrades:getById("ats"),
        self.upgrades:getById("ag")
      })
    end

    -- TEST PRIMARY ABILITY MENU: open it right after level start to verify the
    -- 3-choice layout and quickly pick an ability while iterating on balance/UI.
    if DEBUG_TEST_SHOW_ABILITY_MENU_ON_LEVEL_START and
      ((not DEBUG_TEST_SHOW_ABILITY_MENU_ONLY_ONCE) or (not self.debugAbilityMenuShown)) then
      local function openAbilityMenuForTesting()
        if self.gameEnded or self.lvlEnded or self.upgradeMenuActive then return end
        self.pause = true
        self.upgradeMenuActive = true
        UpgradesGridFacade(true)
        self.debugAbilityMenuShown = true
      end
      pd.timer.new(800, openAbilityMenuForTesting)
    end

    if self.introActive then
      return
    end
    local willowWisp = self.upgrades.activeList["ww"]
    if willowWisp and willowWisp.onLevelStart then
      willowWisp:onLevelStart()
    end
    local birchWisp = self.upgrades.activeList["bw"]
    if birchWisp and birchWisp.onLevelStart then
      birchWisp:onLevelStart()
    end
    self:spawnEnemies()
end

function Game:isBossLevel()
  local plan = LEVEL_ENEMY_PLANS[self.currentLvl]
  if not plan then
    return false
  end
  for _, group in ipairs(plan) do
    if group[1] == Azkavosh or group[1] == Ghost then
      return true
    end
  end
  return false
end

function Game:endLvl()
    if self.lvlEnded or self.gameEnded then return end
    self.lvlEnded = true
    RicochetAimIndicator.removeAll()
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
  -- Explicit per-level composition (LEVEL_ENEMY_PLANS above), introducing enemy types
  -- gradually and leaning into heavy Warlock/Hopper waves later on. Counts are scaled up
  -- by LEVEL_LENGTH_MULTIPLIER since enemies now mostly trickle in instead of all at once.
  self.spawnQueue = {}
  self.spawnQueueIndex = 1
  self.spawningStopped = false

  local plan = LEVEL_ENEMY_PLANS[self.currentLvl] or LEVEL_ENEMY_PLANS[#LEVEL_ENEMY_PLANS]

  if DEBUG_FORCE_ENEMY_TYPE then
    if DEBUG_FORCE_ENEMY_TYPE == Buzzin then
      self:spawnDebugBuzzinWave()
      return
    end
    if DEBUG_FORCE_ENEMY_TYPE == Witch or DEBUG_FORCE_ENEMY_TYPE == SpawnEye then
      self:generateEnemies(DEBUG_FORCE_ENEMY_TYPE, 1)
      return
    end
    local total = 0
    for _, group in ipairs(plan) do total = total + group[2] * (group[3] and 1 or LEVEL_LENGTH_MULTIPLIER) end
    self:generateEnemies(DEBUG_FORCE_ENEMY_TYPE, total)
    return
  end

  for _, group in ipairs(plan) do
    local spawnAmount = group[2]
    if group[1] ~= Azkavosh and not group[3] then
      spawnAmount = spawnAmount * LEVEL_LENGTH_MULTIPLIER
    end
    self:generateEnemies(group[1], spawnAmount)
  end
end

function Game:spawnDebugBuzzinWave()
  self.spawnQueue = {}
  self.spawnQueueIndex = 1
  self.spawningStopped = false
  self.spawnTimer = nil

  local buzzinCount = 5
  local sharedY = 320 -- 40px above the aeon device at y=360
  local pattern = self.patterns[math.random(1, #self.patterns)]
  for i = 1, buzzinCount do
    local buzzin = Buzzin(4, sharedY, pattern, 1, 2, 6)
    if buzzin then
      buzzin:moveTo(playdate.display.getSize() + (i - 1) * (1 + math.random(0, 29)), sharedY)
    end
  end
end

-- Gate for the spawn queue: returns false (spawn should wait, not skip) if the enemy's
-- type is already at its alive cap, if too many projectile-firing enemies are alive at
-- once, or if it's a Hopper and enemies are currently held (e.g. during an ability).
function Game:canSpawnEnemy(name)
  if not name then return true end
  if name == "Hopper" and self.enemiesStop then
    return false
  end
  local maxAlive = ENEMY_MAX_ALIVE[name]
  if maxAlive then
    local alive = (self.enemyAliveCounts and self.enemyAliveCounts[name]) or 0
    if alive >= maxAlive then return false end
  end
  if ENEMY_FIRES_PROJECTILES[name] and (self.projectileEnemiesAlive or 0) >= MAX_PROJECTILE_ENEMIES_ALIVE then
    return false
  end
  return true
end

function Game:generateEnemies(enemy, spawnAmount)
    -- One queue and one self-rescheduling timer avoid dozens of overlapping spawn timers
    -- (which previously marked the wave finished while other groups still spawned).
    if not enemy or not spawnAmount or spawnAmount < 1 then return end
    local name = ENEMY_NAME[enemy]
    for i = 1, math.floor(spawnAmount) do
      self.spawnQueue[#self.spawnQueue + 1] = { type = enemy, name = name }
    end
    if self.spawnTimer then return end

    local spawnNext
    local function scheduleNext(delay)
      self.spawnTimer = pd.timer.new(delay, spawnNext)
    end
    spawnNext = function()
      if self.gameEnded then
        self.spawnTimer = nil
        return
      end
      local entry = self.spawnQueue[self.spawnQueueIndex]
      if not entry then
        self.spawningStopped = true
        self.spawnTimer = nil
        return
      end
      if not self:canSpawnEnemy(entry.name) then
        scheduleNext(200) -- capped out or held: check again shortly instead of skipping it
        return
      end
      self.spawnQueueIndex = self.spawnQueueIndex + 1
      self.spawnedEnemiesCount = self.spawnedEnemiesCount + 1
      local y = (entry.type == SpawnEye) and (200 + math.random(-40, 40)) or (80 + math.random(0, 26) * 10)
      local pattern = self.patterns[math.random(1, #self.patterns)]
      entry.type(4, y, pattern, 1, 2, 6)
      -- Fly bunches up into a wave (feels good); every other type trickles in one at a time.
      local delay = (WAVE_ENEMY_TYPES[entry.name] and FAST_SPAWN_INTERVAL) or TRICKLE_SPAWN_INTERVAL
      scheduleNext(delay)
    end

    self.spawningStopped = false
    scheduleNext(250)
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
  RicochetAimIndicator.removeAll()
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
