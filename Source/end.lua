import 'CoreLibs/graphics'
import 'CoreLibs/sprites'
import 'CoreLibs/animation'
import 'screen'
import 'CoreLibs/ui'
import 'CoreLibs/timer'

local gfx = playdate.graphics
local pd = playdate
local gridviewEnd = pd.ui.gridview.new(0, 20)
gridviewEnd.backgroundImage = gfx.nineSlice.new("images/ui/menu", 20, 20, 60, 60)
local resultTitles = {"","Waves:", "Score:", "Tower hp:", "Upgrades:"}
local winText = "You Won!"
local gameOverText = "Game Over"
local resultValues = {"", "12", "32", "", ""}
local font = gfx.font.new("fonts/antiquity-print-10")
local smallfont = gfx.font.new("fonts/Mini Sans-table-9-10")
local LOSE_TO_BLACK_DELAY_MS = 5000
local LOSE_BLACK_TO_GAMEOVER_DELAY_MS = 1000

gridviewEnd:setNumberOfColumns(1)
gridviewEnd:setNumberOfRows(5)
gridviewEnd:setCellPadding(5,5,1,1)
gridviewEnd:setContentInset(7,7,7,7)
function gridviewEnd:drawCell(section, row, column, selected, x, y, width, height)
    local titles = resultTitles[row]
    local values = resultValues[row]
    local allignment = kTextAlignment.left
    local yAdd = 0
    if row == 1 then
        allignment = kTextAlignment.center
    end
    gfx.setFont(font)
    gfx.drawTextInRect(titles, x, y+2, width, height, nil, nil, allignment)
    if type(values) == "number" then
        values = tostring(values)
    end
    if type(values) == "table" then
        gfx.setFont(smallfont)
        for _, elm in pairs(values) do
            local slvl = tostring(elm.lvl)
            gfx.drawTextInRect(elm.name .. " lvl:" .. slvl , x+90, y + yAdd, width, height+50, nil, nil, kTextAlignment.left)
            yAdd = yAdd + 9 
        end
        return
    end
    gfx.drawTextInRect(values, x + 80, y+2, width, height, nil, nil, kTextAlignment.left)
end


class('GameOver').extends(gfx.sprite)
function GameOver:init()
    GameOver.super.init(self)
    self:moveTo(200,120)
    self:setImage(endBackGround)
    self:setSize(240,150)
    self:setZIndex(32767)
    resultValues = {"", GAME_OBJECT.currentLvl, GAME_OBJECT.score, GAME_OBJECT.tower.hp, GAME_OBJECT.upgrades.activeList}
    self.upgradesCount = #GAME_OBJECT.upgrades.activeList
    resultTitles[1] = gameOverText
    gridviewEnd.needsDisplay = true
    self.refreshed = false
    self.tableHeight = 9
    self.tabbleHAddition = 0
    self.pos = 0
    self.maxY = (self.upgradesCount -1)  * 9
    self:setIgnoresDrawOffset(true)
    if self.upgradesCount < 4 then
        self.maxY = 20
    end
    function scroll()
        local change = pd.getCrankChange()
        if change == 0 then return end
        if change > 0  then
            self.pos = self.pos + 1
            if self.pos > self.maxY then
                self.pos = self.maxY
            end
        end
        if change < 0 then
            self.pos = self.pos - 1
            if self.pos < 0 then
                self.pos = 0
            end 
        end
        gridviewEnd:setScrollPosition(0, self.pos, false)
        gridviewEnd.needsDisplay = true
    end
    self.timerScroll = pd.timer.keyRepeatTimerWithDelay(5,5,scroll)
    self:add()
end
function GameOver:update()
    GameOver.super.update(self)
    gfx.setLineWidth(5)
    if gridviewEnd.needsDisplay then
        gridviewEnd.needsDisplay = false
        gridviewEnd:addHorizontalDividerAbove(1, 2)
        gridviewEnd:addHorizontalDividerAbove(1, 3)
        gridviewEnd:addHorizontalDividerAbove(1, 4)
        gridviewEnd:addHorizontalDividerAbove(1, 5)
        local gridviewImage = gfx.image.new(240,150)
        gfx.pushContext(gridviewImage)
            gridviewEnd:drawInRect(0,0,240,150) 
        gfx.popContext()
        self:setImage(gridviewImage)
    end
    if pd.buttonJustPressed(pd.kButtonA) then
        if self.timerScroll then
            self.timerScroll:remove()
            self.timerScroll = nil
        end
        self:remove()
        local backToMenu = function()
            MENU_DELAY_ANIM_ON_RETURN = true
            MENU_ANIM_DELAY_MS = 1600
            MENU_INTRO_DELAY_MS = 2800
            screen.refreshScreen(10, MenuGrid)
        end
        if GAME_OBJECT and GAME_OBJECT.tower and GAME_OBJECT.tower.hp <= 0 then
            pd.timer.new(2000, backToMenu)
        else
            backToMenu()
        end
    end
end

class('Win').extends(GameOver)
function Win:init()
    Win.super.init(self)
    resultTitles[1] = winText
end

local function removeAllEnemySpritesNow()
    local enemyClasses = {
        Fly = true,
        Buzzin = true,
        Hopper = true,
        Warlock = true,
        Krobelus = true,
        Dreadlord = true,
        Hellminer = true,
        MetalHead = true,
        Necro = true,
        Ghost = true,
        Azkavosh = true,
        Witch = true,
        SpawnEye = true,
        Marowak = true,
        MarowakBoomerang = true,
        SpawnEyeShield = true,
        SpawnEyeShieldAbsorb = true,
        SpawnEyeCocoon = true,
        SpawnEyeMinion = true,
        SpawnEyeVulnerableSpot = true,
        Boss = true,
        Projectile = true,
        BossProjectile = true,
        GhostsProjectile = true,
        AzkavoshProjectile = true,
        Skull = true,
        FireSkull = true,
        Rose = true,
        AbsorbKrobelus = true,
        WarlockShield = true,
        WarlockAbsorb = true,
    }
    local list = gfx.sprite.getAllSprites()
    for i = 1, #list do
        local sprite = list[i]
        local tag = sprite.getTag and sprite:getTag() or nil
        local isEnemySprite = tag == ENEMY_TAG
            or tag == ENEMY_PROJECTILE_TAG
            or tag == ENEMY_BODY_DMG_TAG
            or tag == ENEMY_DESTROYABLE_PROJECTILE_TAG
            or (sprite.className and enemyClasses[sprite.className] == true)
        if isEnemySprite then
            sprite:remove()
        end
    end
end

function EndGame(hp)
    GAME_OBJECT:endGame()
    GAME_OBJECT:stopNormalControls(true)
    local function delay()
        if hp > 0 then
            Win()
            return
        end
        BlurBlack(1)
        removeAllEnemySpritesNow()
        gfx.clear(gfx.kColorBlack)
        GAME_OBJECT.ladder:fall()
        function printGameover()
            gfx.setDrawOffset(0, 0)
            GameOver()
        end

        pd.timer.new(LOSE_BLACK_TO_GAMEOVER_DELAY_MS, printGameover)
    end
    if hp <= 0 then
        GAME_OBJECT.hero.deathAnimation.frame = 1
        GAME_OBJECT.hero.currentAnimation = GAME_OBJECT.hero.deathAnimation
    end
    pd.timer.new(LOSE_TO_BLACK_DELAY_MS, delay)
end
