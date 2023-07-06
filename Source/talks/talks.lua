local talks = {}
local motivating = {
    "We can still do it!<br>",
    "Together, we can<br>conquer any foe!",
    "Let them know the<br> taste of defeat!",
    "Victory shall be ours!",
    "This fight's in the bag!",
    "Whatever they brought,<br>it won't be enough!",
    "Bring it on!",
    "Catch one!",
    "How do you like<br> my arrows?",
    "You had no place here!",
    "To battle!",
    "My bow is drawn!",
    "Arrow, fly!",
    "Your fate is sealed.",
    "Arrow, find your target!",
    "My bow is strung!",
    "Let me get my arrows back,<br>and then you can die.",
    "I'm a straight shooter.",
    "My next arrow will<br> find its mark.",
    "Is it raining arrows?",
    "Here, have an arrow.",
    "Taste my arrow.",
    "Good shot, right?",
    "That's got to hurt!",
    "Easy breezy!",
    "I'm getting better<br> at this!",
    "Hey, I'm a predator.",
    "Catch!",
    "This will hurt.",
    "Death approaches.",
    "Heads up!",
    "Come and get me!",
    "The moon smiles<br> upon me!",
    "Quick strike!",
    "I'm soft on the eye."
}

local afterSpree = {
    "Bullseye!",
    "An easy shot.",
    "Another put down!",
    "It was not luck<br> but skill!",
    "They have learned nothing",
    "Buh-bye!",
    "Gotcha!",
    "You deserved it.",
    "Good shot,<br> right?",
    "Yep,<br> yer dead.",
    "Better luck next time.",
    "No mercy!",
    "Lost in the woods,<br> are you?",
    "I'm done being<br> merciful!",
    "They will fear me.",
    "Now you're tree food.",
    "Food for the worms.",
    "Mercy comes easy.<br>Grace demands more.",
    "It looks like<br> justice to me.",
    "I'll not hesitate!",
    "That went well,<br> I think.",
    "Something in your eye?",
    "I gave your death<br> some thought, believe me...",
    "He he he he ha ha ha!",
    "Oh dear,<br> you had plenty of warning.",
    "Howyeah!",
    "Hardly a challenge."
}

local death = {
    "Am I forsaken?",
    "I go willingly…",
    "Not… now…",
    "I'm better than… this.",
    "You'll regret that…",
    "Can't see the forest…",
    "Green turns to grey…",
    "A cold wind blows…",
    "Can't hear<br> myself think.",
    "My heart<br> beats no more.",
    "I'll never hear<br> the end of this.",
    "Killing me...<br>earns you nothing.",
    "We'll meet again...",
    "I'll find justice...<br>in another life.",
    "I see my mistakes...",
    "I return to<br> my beloved...",
    "My arrow lies… <br>broken.",
    "Bury me beneath<br> a tree.",
    "I missed the mark...",
    "My quiver is empty...",
    "I'll shake this off...<br>ugh...",
    "I beat the odds... <br>lasting this long...",
    "Before I die...<br>I just need you to know...<br>you suck.",
    "We'll get you...<br>in the end...",
    "No! Agh!",
    "A mortal wound…",
    "Damn it!",
    "It can't be!",
    "That didn't happen!",
    "It was worth it...",
    "The light falls.",
    "I do not fear...",
    "Nooo!",
    "My bow... <br> failed me...",
    "Don't forget me...",
    "Death comes... embrace your fear.",
    "I fought the darkness...<br> may others carry the light.",
    "My sacrifice...<br> fuels the fire of resistance.",
    "In darkness, heroes rise...<br> and monsters fall.",
    "Tell my tale...<br> of courage in the face of darkness.",
    "Savor this moment...<br> it's your only victory.",
    "I fall... <br>but vengeance awakens.",
    "My soul is ready<br> to be seen.",
    "A minor setback...",
    "We had a good run."
}

local win = {
    "Now that's what I call <br> short work.",
    "Victory!",
    "A bright future awaits.",
    "A predictable outcome.",
    "Another triumph!",
    "Yes!",
    "There's still work<br> to be done.",
    "One victory here.<br> But another lies ahead.",
    "Our victory was <br>written in the stars!",
    "Wa-hooo!",
    "We did it!",
    "One step closer!",
    "Incredible victory!",
    "Yes! We're unstoppable!",
    "Champions once again!",
    "Nothing can bring<br> us down!",
    "Unbeatable!",
    "That's how it's done!",
    "Victory is ours!",
    "A triumphant moment!",
    "Wa-ha-ha-hoo!",
    "Cheers to our success!",
    "We came, we saw,<br> we conquered!",
    "No one can match us!",
    "Dominating the<br> competition!",
    "Pure excellence!",
    "Unleashing greatness!",
    "Wa-pow! Victory!",
    "Ez clap",
    "This is how I roll",
    "I've won many battles.<br> This is certainly one of them.",
    "Do I tire of endless<br> victories? Never."
}

local afterBoss = {
    "You were too<br>noisy to live.",
    "Now that you're dead,<br> I find it<br> easy to respect you.",
    "You met your<br> match today.",
    "If you weren't<br> so damned dead,<br>I'd shoot you again.",
    "Take my advice,<br> stay dead.",
    "Aww, better <br>luck next life!",
    "Could be worse.<br> Oh... wait...<br>no it couldn't.",
    "That all you got?",
    "Could I have killed<br> you any deader?",
    "I guess you're<br> mortal then.",
    "Your death<br> was a secret<br> I can no longer hide.",
    "Aww. Are you not<br> going to beg?",
    "...stare your death<br>in the face.",
    "Wha…don't <br> think ill of me."
}

local firstBlood = {
    "First blood!<br>It was ours all along.",
    "One less enemy now.",
    "First blood.<br> Always the sweetest.",
    "First blood.<br> Well that sets a tone.",
    "First blood!<br> And it's still pulsing.",
    "First blood! It's just the beginning.",
    "One down,<br> many more to go.",
    "The first strike<br> sets the tone!",
    "First blood!<br> The battle has begun.",
    "The first taste<br> of victory!",
    "Drawing first<br> blood is satisfying.",
    "First blood!<br> They never saw it coming.",
    "One less obstacle<br> in our path.",
    "Establishing dominance<br> from the start!",
    "First blood!<br> The journey starts here.",
    "The first step<br> towards triumph!",
    "Witness the beginning<br> of our legend!",
    "The first victory<br> belongs to us.",
    "First blood!<br> Our reign starts now.",
    "The first kill<br> is always memorable.",
    "Strike first<br> and strike hard!",
    "First blood! A sign<br> of things to come.",
    "Claiming the first<br> victory of many!",
    "First blood! We're off<br> to a great start.",
    "The first blood,<br> but not the last.",
    "Our path <br>to victory has begun!",
    "What a shot!",
    "Bet that hurt!",
    "Where do you think<br> you're going?"
}


-- Function to get a random string from the specified array
function GetRandomString(textType)
    local textArray

    -- Determine the array based on the specified text type
    if textType == "motivating" then
        textArray = motivating
    elseif textType == "afterSpree" then
        textArray = afterSpree
    elseif textType == "death" then
        textArray = death
    elseif textType == "win" then
        textArray = win
    elseif textType == "afterBoss" then
        textArray = afterBoss
    elseif textType == "firstBlood" then
        textArray = firstBlood
    else
        -- Invalid text type, return nil
        return nil
    end

    -- Get a random string from the specified array
    local randomIndex = math.random(1, #textArray)
    return textArray[randomIndex]
end