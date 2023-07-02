import 'CoreLibs/graphics.lua'
import 'CoreLibs/sprites'
import 'CoreLibs/animation'
import 'CoreLibs/crank'
import 'CoreLibs/frameTimer'
import 'CoreLibs/timer'
import "arrow"
import "hero"
import "upgrades/abilities/crescentBeams"
import "enemies/buzzin"
import "screen"
import "game"
import "menu"
import "upgradeMenu"
import "end"
import "summary"
import "talk"
import "upgrades/generic/ElvenWindow"

local gfx = playdate.graphics
local pd = playdate
pd.display.setRefreshRate(40)
local ended = false
local finished = false
local one
local two
local three
local four
function pd.start()
  local spriteCount = gfx.sprite.spriteCount()
  GAME_OBJECT = Game(_, 0, 0, spriteCount)
  ended = false
  finished = false

  initBg()
end

class('Memory').extends()
function Memory:init()
		self.memoryInit = collectgarbage("count")*1024
		self.memoryUsed = self.memoryInit

		print( string.format("initial memory usage (%d bytes)", self.memoryInit) )
end

function pd.menuOn()
  GAME_OBJECT = nil
  menu = MenuGrid()
end

pd.menuOn()

function pd.update()
  gfx.sprite.update()
  pd.timer.updateTimers()
  gfx.animation.blinker.updateAll()
  pd.frameTimer.updateTimers()

  if GAME_OBJECT ~= nil then
    screen.manageOffset()
    if ended == false and GAME_OBJECT.currentLvl == GAME_OBJECT.lastLvl or ended == false and GAME_OBJECT.tower.hp == 0 then
      ended = true
      EndGame(GAME_OBJECT.tower.hp)
    end
    if GAME_OBJECT.spawningStopped and GAME_OBJECT.spawnedEnemiesCount == 0 then
      GAME_OBJECT.spawningStopped = false
      if GAME_OBJECT.pause == false then
        LvlSummary()
        -- GAME_OBJECT:startLvl()
      end
    end
    -- FOR TESTING ABILITES
    if pd.buttonJustPressed(pd.kButtonDown) then
      one = BulletStorm(true, 1)
      one:apply()
      two = RazorWisp(true, 1)
      two:apply()
      three = CrescentBeams(true, 1)
      three:apply()
      four = AeonShield(true, 1)
      four:apply()
      -- GAME_OBJECT.enemiesStop = true;
      -- UpgradesGridFacade()
    end
    -- FOR TESTING ABILITES
    if pd.buttonJustPressed(pd.kButtonUp) then

    end
    if pd.buttonJustPressed(pd.kButtonB) then
      TalkCloud('hero', GAME_OBJECT.hero.x ,GAME_OBJECT.hero.y, "asasas <br> bring it on losers!")
      -- one:enable()
      -- two:enable()
      -- three:enable()
      -- four:enable()
      -- UpgradesGridFacade()
    end
    if pd.buttonJustPressed(pd.kButtonA) then
      TalkCloud('hero', GAME_OBJECT.hero.x ,GAME_OBJECT.hero.y, "Easy shts<br> brerdawdwadwadwadwadwadwas!<br> brins! <br> bsdawdwadwaers!")
      -- one:disable()
      -- two:disable()
      -- three:disable()
      -- four:disable()
      -- UpgradesGridFacade()
    end
  end
end
