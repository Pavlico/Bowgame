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
    self:setZIndex(3000)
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
        screen.refreshScreen(10, MenuGrid)
    end
end

class('Win').extends(GameOver)
function Win:init()
    Win.super.init(self)
    resultTitles[1] = winText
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
        GAME_OBJECT.ladder:fall()
        function printGameover()
            GameOver()
        end
        
        pd.timer.new(5000, printGameover)
    end
    if hp <= 0 then
        GAME_OBJECT.hero.deathAnimation.frame = 1
        GAME_OBJECT.hero.currentAnimation = GAME_OBJECT.hero.deathAnimation
    end
    pd.timer.new(5000, delay)
end
