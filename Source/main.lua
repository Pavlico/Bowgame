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
import "screen"
import "game"
import "menu"
import "upgradeMenu"

local gfx = playdate.graphics
local pd = playdate
pd.display.setRefreshRate(40)


function pd.start()
  local spriteCount = gfx.sprite.spriteCount()
  GAME_CLASS = Game(_, 0, 10, spriteCount)
  initBg()
end

function pd.menuOn()
  GAME_CLASS = nil
  menu = MenuGrid()
end

pd.menuOn()

function pd.update()
  gfx.sprite.update()
  pd.timer.updateTimers()
  gfx.animation.blinker.updateAll()
  pd.frameTimer.updateTimers()
  if GAME_CLASS ~= nil then
    GAME_CLASS:manageSharedContent()
    if GAME_CLASS.spawningStopped and GAME_CLASS.spawnedEnemiesCount == 0 then
      GAME_CLASS.spawningStopped = false
      if GAME_CLASS.currentLvl == GAME_CLASS.lastLvl then
        --endgame
      end
      if GAME_CLASS.pause == false then
        UpgradeMenuGrid()
        GAME_CLASS:startLvl()
      end
    end
  end
end
