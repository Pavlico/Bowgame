import 'CoreLibs/graphics'
import 'CoreLibs/sprites'
import 'CoreLibs/animation'
import 'screen'
import 'CoreLibs/ui'
import 'CoreLibs/timer'
import "upgradeMenu"

local gfx = playdate.graphics
local pd = playdate
local talkCloud = pd.ui.gridview.new(0, 20)
local linesOfText = {}
local font = gfx.font.new("fonts/antiquity-print-10")
local smallfont = gfx.font.new("fonts/Mini Sans-table-9-10")
talkCloud.backgroundImage = gfx.nineSlice.new("images/ui/cloud", 12, 6, 10, 6)
talkCloud:setNumberOfColumns(1)
talkCloud:setNumberOfRows(1)
talkCloud:setCellPadding(5,5,1,1)
talkCloud:setContentInset(8,4,6,8)
function talkCloud:drawCell(section, row, column, selected, x, y, width, height)
    local yAdd = 0
    gfx.setFont(smallfont)
    for _, line in pairs(linesOfText) do
        gfx.drawTextInRect(line  , x, y + yAdd, width, height, nil, nil, kTextAlignment.left)
        yAdd = yAdd + 9 
    end
end

class('TalkCloud').extends(gfx.sprite)
function TalkCloud:init(type,x ,y ,speach)
    talkCloud.super.init(self)
    self.parts = {}
    linesOfText = self:splitByBreak(speach);
    self.lines = #linesOfText
    self.maxY = self.lines * 13 + 12
    self.maxX = self.tableWidth + 22
    self:setSize(self.maxX,self.maxY)
    self:setCenter(0.0, 0.0)
    self:setZIndex(1000)
    self.refreshed = false
    self.tableHeight = 9
    self.tabbleHAddition = 0
    self.pos = 0
    self.covers = {}
    self.coverStart = {}
    self.once = true
    self.activeCover = 1
    if type == 'hero' then
        x = x + 7
        y = y - 55
    end
    self.x = x
    self.y = y
    self:add()
    function destroy()
        self:remove()
    end
    pd.timer.new(self.lines * 1000 + 3000, destroy)
end

function TalkCloud:update()
    TalkCloud.super.update(self)
    self:moveTo(self.x, self.y)
    local gridviewImage = gfx.image.new(self.maxX, self.maxY)
    gfx.pushContext(gridviewImage)
    talkCloud:drawInRect(0,0,self.maxX, self.maxY)
    if self.once == true then
        self.once = false
        self:initCovers()
    end
    self:coverText()
    gfx.popContext()
    self:setImage(gridviewImage)
end

function TalkCloud:initCovers()
    for i = 1, self.lines do
        table.insert(self.covers, 12)
    end
end

function TalkCloud:coverText()
    for i, val in ipairs(self.covers) do
        print(val,self.maxX, self.activeCover)
        printTable(self.parts)
        gfx.setColor(gfx.kColorWhite)
        if i == self.activeCover then
            if val > self.parts[i]-14 then
                self.activeCover = self.activeCover + 1
            end
            if self.parts[i] - 14 > val then
                self.covers[i] = val + 3
                gfx.fillRect(val, i * 9 - 2, self.parts[i] - 4 - val, 9)
            end
        elseif i < self.activeCover then
        else
            gfx.fillRect(val, i * 9 - 2, self.parts[i] - 4 - val, 9)
        end
    end
end

function TalkCloud:splitByBreak(sentence)
    local resultArray = {}
    local pattern = "(.-)<br>"

    sentence = sentence .. "<br>" -- Append "<br>" at the end to ensure the last part is captured
    self.longestLineValue = 0
    self.longestLine = ""
    for part in sentence:gmatch(pattern) do
        part = part:gsub("^%s*(.-)%s*$", "%1")
        table.insert(resultArray, part)
        if #part > self.longestLineValue then
            self.longestLineValue = #part
            self.longestLine = part
            self.tableWidth, _ = gfx.drawText(part, 0,-100)
        end
        local width, _ = gfx.drawText(part, 0,-100)
        table.insert(self.parts, width)
    end
    gfx.setFont(smallfont)
    
    return resultArray
end