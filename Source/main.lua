import 'CoreLibs/graphics.lua'
import 'CoreLibs/sprites'
import 'CoreLibs/animation'
import 'CoreLibs/crank'
import 'CoreLibs/frameTimer'
import 'CoreLibs/timer'
import "arrow"
import "hero"
import "opening"
import "upgrades/generic/crescentBeams"
import "enemies/buzzin"
import "screen"
import "game"
import "menu"
import "upgradeMenu"
import "end"
import "summary"
import "talk"
import "upgrades/generic/WillowWisp"
import "upgrades/generic/Vanguard"

local gfx = playdate.graphics
local pd = playdate
pd.display.setRefreshRate(30)
local ended = false
local finished = false
local one
local two
local three
local four
function pd.start()
  gfx.setDrawOffset(0, 0)
  ended = false
  finished = false

  -- The intro scene runs before the real game world is created, so the normal
  -- level bootstrapping, camera offset logic, hero/tower/enemy setup, and menu
  -- background are intentionally skipped during the opening sequence.
  local spriteCount = gfx.sprite.spriteCount()
  local startGame = function()
    GAME_OBJECT = Game(_, 0, 0, spriteCount)
    if DEBUG_TEST_LOADOUT_ENABLED then
      GAME_OBJECT.upgrades:applyTestLoadout(DEBUG_TEST_LOADOUT)
    end
  end

  -- Opening scenes are skipped for now (OpeningScene / OpeningScene2 still exist).
  startGame()
end

-- class('Memory').extends()
-- function Memory:init()
-- 		self.memoryInit = collectgarbage("count")*1024
-- 		self.memoryUsed = self.memoryInit

-- 		print( string.format("initial memory usage (%d bytes)", self.memoryInit) )
-- end

function pd.menuOn()
  gfx.setDrawOffset(0, 0)
  GAME_OBJECT = nil
  menu = MenuGrid()
end

pd.menuOn()

function pd.update()
  gfx.sprite.update()
  pd.timer.updateTimers()
  gfx.animation.blinker.updateAll()
  pd.frameTimer.updateTimers()
  if OPENING_SCENE ~= nil then
    OPENING_SCENE:update()
  end
  pd.drawFPS(380, 200)
  gfx.setBackgroundColor(gfx.kColorBlack)
  if GAME_OBJECT ~= nil then
    if ended == false and GAME_OBJECT.currentLvl > GAME_OBJECT.lastLvl or ended == false and GAME_OBJECT.tower.hp <= 0 then
      ended = true
      EndGame(GAME_OBJECT.tower.hp)
    end
    GAME_OBJECT:watchGameEvents()
    if GAME_OBJECT.spawningStopped and GAME_OBJECT.spawnedEnemiesCount == 0 then
      GAME_OBJECT:endLvl()
      
    end
    -- FOR TESTING ABILITES
    if pd.buttonJustPressed(pd.kButtonDown) then
      -- Manually trigger the equipped Aeon Shield button without needing to shoot an
      -- arrow at it -- fast iteration for DEBUG_TEST_LOADOUT (game.lua).
      if DEBUG_TEST_LOADOUT_ENABLED and GAME_OBJECT.upgrades.activeList['as']
          and GAME_OBJECT.upgrades.activeList['as'].aeonButton then
        GAME_OBJECT.upgrades.activeList['as'].aeonButton:trigger()
      end
      -- one = OakWisp(true, 1)
      -- one:apply()
      -- two = RazorWisp(true, 1)
      -- two:apply()
      -- three = CrescentBeams(true, 1)
      -- three:apply()
      -- four = Vanguard(true, 1)
      -- four:apply()
      
      -- GAME_OBJECT.enemiesStop = true;
      -- UpgradesGridFacade()
    end
    -- FOR TESTING ABILITES
    if pd.buttonJustPressed(pd.kButtonUp) then

    end
    if pd.buttonJustPressed(pd.kButtonB) then
      -- TalkCloud('hero', GAME_OBJECT.hero.x ,GAME_OBJECT.hero.y, "Hi there <br> whats up ?")
      -- one:enable()
      -- two:enable()
      -- three:enable()
      -- four:enable()
      -- UpgradesGridFacade()
    end
    if pd.buttonJustPressed(pd.kButtonA) then
      -- UpgradeMenuGrid()
      -- AddCloud('hero', 'motivating')
      -- one:disable()
      -- two:disable()
      -- three:disable()
      -- four:disable()
      -- UpgradesGridFacade()
      
    end

  end
  if BLACKOUT_UNTIL ~= nil then
    if pd.getCurrentTimeMilliseconds() < BLACKOUT_UNTIL then
      local offsetX, offsetY = gfx.getDrawOffset()
      gfx.setDrawOffset(0, 0)
      gfx.setColor(gfx.kColorBlack)
      gfx.fillRect(0, 0, 400, 240)
      gfx.setDrawOffset(offsetX, offsetY)
    else
      BLACKOUT_UNTIL = nil
    end
  end
end
