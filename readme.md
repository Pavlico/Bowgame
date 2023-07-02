 
After each lvl player will be presented with 2-3 choices for upgrade, possible ideas
- sky support, something with line that you can cut and thing falls onto enemies dealing dmg lvl1 once every 20 seconds appear lvl2 once every 10 seconds?
- arrow rain (2lvls) 3 arrows fall, 5 arrows fall from sky , upper arrow to shoot
- spin shoot deals 1 dmg down button has 50% to deal 1 extra dmg, flying down then up (arc way) lvl2 deals 2extra dmg
- tower heals 1 hp after each lvl, heals 2hp
- tower has 20% to block dmg from enemy lvl1 20% to block and deal 1 dmg back
- fire window, hit once 5 second from tower random power between 20-50 lvl3secibds
- activate shield 3 sec no dmg for tower lvl shield 5 second
- flying sprite in random places between 200 - 400, when hit stops time spawns every lvl1 40 - lvl2 30 sec
- heavens grace - in area from top to down (width 40?) when enemies are in this place get -1 hp lvl2 bigget width
- show power bar, reload faster 10% lvl2reload faster 20%
- double arrow - when hit casual arrow, creates also arrow that will will fly with 75% power lvl2 second arrow gets upgrade and mb extra arrow (frost, stone)
- frost arrow - when enemies hit - slows them by 15%, lvl2 slows by 30%
- arrow when fatal hit will change to stone, instead of popping it will fall and do dmg
- shoot down to create sling that you can jump into and then shoot 3 arrows fast paced


Enemies ideas
- jumping flash - jumpes on ground has more hp, when hit the tower it will explode and deal dmg
- vampirc fly - when you kill enemies near him it gets +2hp
- warlock of hell - walks, creates unpenetrable wall agains arrows
- hammerhead demon - has metal head that blocks (has 10hp) arrows from front, his body has 2 hp,  hit from top or down
- casual fly
- hellbuzzin
- prohpet of hell - +1 hp for all enemies
- poleminer - big one has 3 spots that you can do dmg to him
- pit lord portal-
- main bos that digs underground


Possible performance issues
a lot of sprites, mb do without inheriting sprites?

Dziennik pokladowy
#0
Nie trafiona strzala odejmuje 1 z licznika dusz
Licznik dusz pozwala uzywac umiejetnosci
Pudlo odeujmuje jedna dusze (nie resetuje do 0)
Zmiana y 0 dla strzal w podziemiach
Ogarnac upgrady
 - 4 glowne potem po 3 zwykle
 - dodawanie do zwyklych w zaleznosci od wybranego upgrada
 - dodanie upgradeow
Ogarnac poziomowanie

do ruszania 
function gotop()
        self.stage = 'midtop'
        self.targetStage = 'top'
    end
    function gomid()
        self.stage = 'midtop'
        self.targetStage = 'mid'
    end
    function gobot()
        self.stage = 'midbot'
        self.targetStage = 'bot'
    end
    pd.timer.new(7000, gotop)
    pd.timer.new(15000, gomid)
    pd.timer.new(20000, gobot)