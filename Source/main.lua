import 'CoreLibs/graphics.lua'
import 'CoreLibs/sprites'
import 'CoreLibs/animation'
import 'CoreLibs/crank'
import 'CoreLibs/frameTimer'
import 'CoreLibs/timer'
import "arrow"
import "hero"
import "upgrades/abilities/razorWisp"
import "upgrades/abilities/crescentBeams"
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
  GAME_OBJECT = Game(_, 0, 0, spriteCount)
  initBg()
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
    GAME_OBJECT:manageSharedContent()
    if GAME_OBJECT.spawningStopped and GAME_OBJECT.spawnedEnemiesCount == 0 then
      GAME_OBJECT.spawningStopped = false
      if GAME_OBJECT.currentLvl == GAME_OBJECT.lastLvl then
        --endgame
      end
      if GAME_OBJECT.pause == false then
        UpgradeMenuGrid()
        GAME_OBJECT:startLvl()
      end
    end
    if pd.buttonJustPressed(pd.kButtonUp) then
      local razr = CrescentBeams(true, 1)
      razr:apply()
    end
  end
end
