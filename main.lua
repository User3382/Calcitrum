local playerscale = 2
local chaptehscale = 4

local Player = { w = 59 * playerscale , h = 56 *playerscale, speed = 700, velocity = 0, gravity = 1500, 
                    energy = 100 , edrain = 10, MaxEnergy = 100, slidetime = 0, lastfacing = 0, hearts = 3}

local chapteh = {w = 10* 3, h = 10* 3, velocity = 0, gravity = 700, kicked1 = false, flashtime = 0.2,
                    time = 0}

local kickparticles = {}
local windparticles = {}

local wall1 = {touched = false, blingtime = 0.3, time = 0, change = false}
local wall2 = {touched = false, blingtime = 0.3, time = 0, change = false}

local textbackground = {}

local bands = {}

local gravityaffected = {Player, chapteh}
local collisionaffected = {Player, chapteh, wall1, wall2}
local ground = {}

local platforms = {ground}

local energybar = {time = 0, visible = false, dissapeartime = 2}
local powerbar = {time = 0, visible = false, dissapeartime = 2}

local bars = {energybar, powerbar}

local highscore = 0

local timeminigame = {}

local monkeyupgrade = {active = false, jumpboost = 1.1, weight = 100}
local peel = {}
local upgrades = { monkeyupgrade, }

local choices = {}

function love.load()

    timeminigame.requiredpoint = 15
    timeminigame.settime = math.random(14,15)
    timeminigame.start = true
    timeminigame.ended = false
    timeminigame.showtime = 1
    timeminigame.result = ""
    timeminigame.round = 1

    love.graphics.setDefaultFilter("nearest", "nearest")
    Player.normal = love.graphics.newImage("Ryoshu/normal.png")
    Player.walkleft = love.graphics.newImage("Ryoshu/walkleft.png")
    Player.walkright = love.graphics.newImage("Ryoshu/walkright.png")

    Player.jumping = love.graphics.newImage("Ryoshu/jump.png")

    Player.tired = love.graphics.newImage("Ryoshu/tired1.png")
    Player.tiredleft = love.graphics.newImage("Ryoshu/tiredleft.png")
    Player.tiredright = love.graphics.newImage("Ryoshu/tiredright.png")

    Player.power1 = love.graphics.newImage("Ryoshu/power1.png")
    Player.power1left = love.graphics.newImage("Ryoshu/power1left.png")
    Player.power1right = love.graphics.newImage("Ryoshu/power1right.png")

    Player.power2 = love.graphics.newImage("Ryoshu/power2.png")
    Player.power2left = love.graphics.newImage("Ryoshu/power2left.png")
    Player.power2right = love.graphics.newImage("Ryoshu/power2right.png")

    Player.power3 = love.graphics.newImage("Ryoshu/power3.png")
    Player.power3left = love.graphics.newImage("Ryoshu/power3left.png")
    Player.power3right = love.graphics.newImage("Ryoshu/power3right.png")

    chapteh.upimg = love.graphics.newImage("chaptehup.png")
    chapteh.downimg = love.graphics.newImage("chaptehdown.png")
    chapteh.flashwhite = love.graphics.newImage("flashwhite2.png")
    chapteh.flashwhiteunused = love.graphics.newImage("flashwhite1.png")

    monkeyupgrade.monkey = love.graphics.newImage("monkey.png")
    monkeyupgrade.monkeyeat1 = love.graphics.newImage("monkeyeat1.png")
    monkeyupgrade.monkeyeat2 = love.graphics.newImage("monkeyeat2.png")
    monkeyupgrade.monkeythrow = love.graphics.newImage("monkeythrow.png")
    monkeyupgrade.icon = love.graphics.newImage("monkeyitem.png")
    monkeyupgrade.bananapeel = love.graphics.newImage("bananapeel.png")
    monkeyupgrade.bwait = 0

    logo = love.graphics.newImage("logo.png")

    screenW = love.graphics.getWidth()
    screenH = love.graphics.getHeight()

    ground.h = 80
    ground.y = screenH - ground.h
    ground.x = 0
    ground.w = screenW

    chapteh.x = screenW/2
    chapteh.y = 100
    chapteh.hidden = false
    chapteh.overhang = (10*chaptehscale - chapteh.w)/2
    highesty = chapteh.y

    windspeed = math.random(-250, 250)
    heightwind = 0

    chargetime = 0
    power = false
    kickpower = 0
    chargepower = 30
    maxcharge = 5
    scoring = false

    Player.x = screenW/2
    Player.y = screenH - 180
    Player.hidden = false
    Player.restime = 0
    Player.slackspeed = 0
    Player.startslacking = 20
    Player.slacking = false


    wall1.w = 50
    wall1.x = screenW*2/10 - wall1.w
    wall1.h = screenH 
    wall1.y = ground.y - wall1.h
    wall1.anchored = true 

    wall2.x = screenW*8/10
    wall2.h = screenH
    wall2.w = 50
    wall2.y = ground.y - wall1.h
    wall2.anchored = true

    textbackground.x = screenW/2
    textbackground.y = screenH/2
    textbackground.w = 100
    textbackground.h = 125
    textbackground.delay = 0.05
    textbackground.finisheddrawing = true
    textbackground.blink = 0.5
    textbackground.blinked = false

    heart1 = love.graphics.newImage("heartfull.png")
    heart0 = love.graphics.newImage("heartempty.png")

    playbtnscale = 4
    playbtn1 = makebutton("play.png", screenH/2)
    playbtn2 = makebutton("play2.png", screenH/2)

    timer = love.graphics.newImage("timer.png")
    clockscale = 3

    kickcount = 0
    gamerestart = false

    font1size = 96
    font1 = love.graphics.newFont("PressStart2P-Regular.ttf",font1size)

    font2size = 48
    font2 = love.graphics.newFont("PressStart2P-Regular.ttf",font2size)

    font3size = 32
    font3 = love.graphics.newFont("PressStart2P-Regular.ttf", font3size)
    showcounter = true

    love.graphics.setFont(font1)
    borderlineweight = 2.5
    love.graphics.setLineWidth(borderlineweight)

    bandh = screenH/5
    bands = {

        {y = 0, colour = {0.04, 0.06, 0.13}, point = 4   },
        {y = bandh, colour = {0.10, 0.11, 0.29}, point = 3},
        {y = bandh*2, colour = {0.24, 0.12, 0.43}, point = 2},
        {y = bandh*3, colour = {0.42, 0.15, 0.45}, point = 1},
        {y = bandh*4, colour = {0.65, 0.22, 0.38}, point = 1},

    } 

    inmenu  = true
    gameover = false
    gamepause = false
    picking = false
    
    beforeroundtimer = 0
end

function love.update(dt)

    if gameover == true then 
        inmenu = true
        gameover = false
        if kickcount > highscore then
            highscore = kickcount
        end
        timeminigame.round = 0

        for i, p in ipairs(upgrades) do
            p.active = false
        end
        
        startround()
    end

    if timeminigame.ended == true and not inmenu then
        if timeminigame.finisheddrawing then
            timeminigame.showtime = timeminigame.showtime - dt
        end

        if timeminigame.showtime <= 0 then
            if kickcount < timeminigame.requiredpoint then
                gameover = true
            else
                gamepause = true
            end
        end
    end

    if beforeroundtimer > 0 then
        beforeroundtimer = beforeroundtimer - dt
        return
    end

    if gamepause then
        textbackground.blink = textbackground.blink - dt
        if textbackground.blink <= 0 then
            textbackground.blinked = not textbackground.blinked
            textbackground.blink = 1
        end
    end

    if timeminigame.start == true and not inmenu then
        if timeminigame.settime > 0 then
            timeminigame.settime = timeminigame.settime - dt
        else
            timeminigame.settime = 0
            timeminigame.start = false
            timeminigame.ended = true

            Player.x = screenW/2
            chapteh.hidden = true

        end
    end

    if timeminigame.settime <= 0 then
        textbackground.delay = textbackground.delay - dt
        if textbackground.delay <= 0 then
            if textbackground.w < screenW then
                textbackground.w = textbackground.w + (1500*dt)
            else
                timeminigame.finisheddrawing = true
            end
        end
    end

    for i, p in ipairs(bars) do
        p.time = p.time + dt
        if p.time >= p.dissapeartime then
            p.visible = false
        end
    end

    for i = #kickparticles, 1, -1 do
        local part = kickparticles[i]
        part.x = part.x + part.vx*dt
        part.y = part.y + part.vy*dt
        part.vy = part.vy + 800*dt
        part.life = part.life - dt
        if part.life <= 0 then
            table.remove(kickparticles, i)
        end
    end

    if Player.energy <= Player.startslacking then
        Player.slackspeed = Player.startslacking - Player.energy
        Player.slacking = true
    else
        Player.slacking = false
        Player.slackspeed = 0
    end

    if Player.energy < 100 and not love.keyboard.isDown("d") and not love.keyboard.isDown("a") and not love.keyboard.isDown("space") then
        Player.restime = Player.restime + dt
        Player.energy  = Player.energy + (20 + Player.restime)*dt 
    else
        Player.restime = 0
    end

    --#region controls
        if love.keyboard.isDown("d") and not love.keyboard.isDown("s") then
            showbar(energybar)
            Player.x  = Player.x + ((Player.speed - (Player.slackspeed * 7)) * dt)
            Player.energy = Player.energy - dt*Player.edrain
        end

        if love.keyboard.isDown("a") and not love.keyboard.isDown("s") then
            showbar(energybar)
            Player.x  = Player.x - ((Player.speed - (Player.slackspeed*7)) * dt)
            Player.energy = Player.energy - dt*Player.edrain
        end

        if love.keyboard.isDown("s") and not inmenu and not gamepause then
            showbar(powerbar)
             chargetime = chargetime + dt
             if chargetime >= maxcharge then
                chargetime = maxcharge
             end
        end

        if Player.energy < 0 then
            Player.energy = 0
        end
        
        if Player.energy > Player.MaxEnergy then
            Player.energy = Player.MaxEnergy
        end

        if Player.slidetime > 0 then
            Player.slidetime = Player.slidetime - dt
            Player.x = Player.x + Player.lastfacing*(275*dt)
        end
    --#endregion
    
    --#region gravity
    for i, p in ipairs(gravityaffected) do
        p.y = p.y + p.velocity*dt

        local g = p.gravity
        if p.zoom then
            g = p.gravity*4
        end
        p.velocity = p.velocity + g*dt

        if p.velocity >= 0 then
            p.zoom = false
        end

        if p.y + p.h >= ground.y then
            p.y = ground.y - p.h
            p.velocity = 0
            p.onground = true
            
            if not inmenu and p == chapteh and not timeminigame.ended then
                timeminigame.showtime = timeminigame.showtime - dt
                if timeminigame.showtime <= 0 then
                    gameover = true
                end
            end
        else
            p.onground = false
        end
    end

    if chapteh.y < highesty then
        highesty = chapteh.y
    end
    
    
    --#endregion
    
    --#region collison
    if inmenu then return end

    if monkeyupgrade.active then
        if timeminigame.start and not inmenu then

            monkeyupgrade.bwait = monkeyupgrade.bwait +dt

            if monkeyupgrade.bwait >=3 then
                if #peel <= 5 then
                    local peelinfo = {x = love.math.random(wall1.x + wall1.w + monkeyupgrade.bananapeel:getWidth(), wall2.x - monkeyupgrade.bananapeel:getWidth()),
                                scale = 3,
                                y = ground.y - monkeyupgrade.bananapeel:getHeight()*3,
                                life = 3,

                                }

                    table.insert(peel,peelinfo)
                    monkeyupgrade.bwait = 0
                end
            end

            for i = #peel, 1, -1 do
                local banana = peel[i]
                if Player.x < banana.x + monkeyupgrade.bananapeel:getWidth()*banana.scale  and
                Player.w + Player.x > banana.x and
                Player.y < banana.y + monkeyupgrade.bananapeel:getHeight()*banana.scale and
                Player.y + Player.h >banana.y then

                    
                    local pick = love.math.random(1,9)
                    if pick > 1 then
                        Player.slidetime = 1
                    end
                    table.remove(peel,i)
                end
            end
        end
    end

    if love.math.random() < math.abs(windspeed)/250*15*dt then
        local line = {x = love.math.random(screenW*2/10 - 100, screenW*8/10 + 100),
                    y = love.math.random(100,ground.y - 50),
                    w = 50,
                    h = 3,
                    life = 1}
        table.insert(windparticles, line)
    end

    for i = #windparticles, 1, -1 do
        local line = windparticles[i]
        line.x = line.x - (windspeed*3*dt)
        line.life = line.life - dt
        if line.life <= 0  then
            table.remove(windparticles, i)
        end
    end

    if chapteh.x - chapteh.overhang <= screenW*2/10 + 1 and windspeed > 0 then
        windspeed = -(windspeed)
        wall1.touched = true
        for n = 1, 8 do
            local part = {x = chapteh.x, y = chapteh.y - 10, w = 6, h = 6,
                vx = love.math.random(-300, 300),
                vy = love.math.random(-400, -100),
                life = 0.5  }

            table.insert(kickparticles, part)
         end

    elseif chapteh.x + chapteh.w + chapteh.overhang>= screenW*8/10 - 1 and windspeed < 0 then
        windspeed = -(windspeed)
        wall2.touched = true
    
        for n = 1, 8 do
            local part = {x = chapteh.x, y = chapteh.y - 10, w = 6, h = 6,
                vx = love.math.random(-300, 300),
                vy = love.math.random(-400, -100),
                life = 0.5  }

            table.insert(kickparticles, part)
         end
    end

    if chapteh.y + chapteh.h < ground.y then
        local height = (ground.y - chapteh.y - Player.h - chapteh.h)/ground.y
        heightwind = windspeed * (0.5 + 0.5*height)
        chapteh.x = chapteh.x - heightwind*dt
    end

    for doublecheck = 1, 4 do
        for i, p in ipairs(collisionaffected) do
            for x, y in ipairs(collisionaffected) do
                if p ~= y and not y.anchored then
                    if p.x < y.x + y.w and
                        p.x + p.w > y.x and
                        p.y < y.y + y.h and
                        p.y + p.h > y.y then

                        if y.y + y.h < p.y +25 then
                            y.y = p.y - y.h

                            

                            if p == Player and y == chapteh and p.velocity < 0 then
                                if kickpower > 0 then
                                    y.velocity = (-700 - kickpower)*2 -----------------------chapteh
                                    y.zoom = true
                                    y.kicked1 = true
                                else
                                    y.velocity = -700 + Player.slackspeed * 10
                                    y.kicked1 = true
                                end

                                y.resting = false


                                if scoring then
                                    for i, band in ipairs(bands) do
                                        if highesty < band.y +bandh then
                                            kickcount = kickcount + band.point
                                            break
                                        end
                                    end

                                else
                                    kickcount = kickcount + 1
                                end

                                scoring = true
                                highesty = chapteh.y

                                if chapteh.x <= screenW/3 then
                                    windspeed = love.math.random(-250, -1)
                                elseif chapteh.x >= screenW*2/3 then
                                    windspeed = love.math.random(1, 250)
                                else
                                    windspeed = love.math.random(-250, 250)
                                end
                                
                                windspeed = windspeed * (1 + math.abs((heightwind)/250))

                                for n = 1, 8 do
                                    local part = {x = chapteh.x, y = chapteh.y - 10, w = 6, h = 6,
                                    vx = love.math.random(-300, 300),
                                    vy = love.math.random(-400, -100),
                                    life = 0.5  }

                                    table.insert(kickparticles, part)
                                end
                            else
                                y.velocity = 0
                                y.resting = true
                            end
                        else
                            
                            local overlap
                            if p.x + p.w/2 < y.x + y.w/2 then
                                overlap = (p.x + p.w) - y.x
                            else 
                                overlap = -((y.x + y.w) - p.x)
                            end

                            if p.anchored then
                                y.x = y.x + overlap
                            else 
                                y.x = y.x + overlap/2
                                p.x = p.x - overlap/2
                            end
                        end
                    end
                end
            end
        end
    end
    --#endregion

    if gamerestart then
        chapteh.x = screenW/2
        chapteh.y = 100
        chapteh.velocity = 0
        gamerestart = false
    end

    if wall1.touched == true then
        wall1.time = wall1.time + dt
            wall1.change = true
    end

    if wall2.touched == true then
        wall2.time = wall2.time + dt
        wall2.change = true
    end

    if chapteh.kicked1 == true then
        chapteh.time = chapteh.time + dt
        chapteh.kicked2 = true
    end
end

function pickupgrade()
    local totalweight = 0
    for i, p in ipairs(upgrades) do
        totalweight = totalweight + p.weight
    end

    local picked = love.math.random(totalweight)

    local currentsum = 0
    local found = false

    for i, p in ipairs(upgrades) do

        currentsum = currentsum + p.weight
        
        if currentsum >= picked then
            return p
        end
    end
end

function makechoices()
    choices = {}
    
    local find = math.min(3, #upgrades)

    while #choices < find do
        local pick = pickupgrade()
        local found = false
        for i,p in ipairs(choices) do
            if p == pick then
                found = true 
            end
        end

         if not found then
            table.insert(choices, pick)
        end

    end

    for i,p in ipairs(choices) do
        p.x = screenW*i/4 - p.icon:getWidth()
        p.y = screenH/2 - p.icon:getHeight()/2
    end
end

function love.keypressed(key)
    if inmenu or beforeroundtimer > 0 then
        return
    else

        if inmenu and key == "return" then
            inmenu = false
        end

        if key == "space" and Player.velocity == 0 then
            if monkeyupgrade.active == true then
                Player.velocity = (-700 + Player.slackspeed * 10)*monkeyupgrade.jumpboost
            else
                Player.velocity = -700 + Player.slackspeed * 10
            end
            kickpower = 0
            Player.energy = Player.energy - 25

            showbar(energybar)
                
        elseif key == "return" and Player.onground and chargetime > 0 then

            showbar(energybar)
            showbar(powerbar)
            if monkeyupgrade.active then
                Player.velocity = (-750)*monkeyupgrade.jumpboost
            else
                Player.velocity = -750
            end
            kickpower = chargetime * chargepower
            chargetime = 0
            Player.energy = Player.energy -30

        elseif key == "q" then
            if kickcount> highscore then
                highscore = kickcount
            end
            gamerestart = true
            kickcount = 0
            scoring = false

        elseif key == "m" then
            gameover = true

        elseif key == "e" and gamepause and not picking then
            makechoices()
            picking = true
        end
    end
end

function startround()
    kickcount = 0
    timeminigame.round = timeminigame.round + 1
    timeminigame.requiredpoint = 15 + 2*(timeminigame.round - 1)
    timeminigame.settime = love.math.random(14,15)
    timeminigame.start = true
    timeminigame.ended = false
    timeminigame.showtime = 2
    timeminigame.finisheddrawing = false
    textbackground.w = 100
    textbackground.delay = 0.05
    chapteh.x = screenW/2
    chapteh.y = 100
    chapteh.velocity = 0
    chapteh.hidden = false
    peel = {}
    gamepause = false
    
end

function love.keyreleased(key)
    if key == "space" then
        power = true
    end
    
end


function makebutton(file, y)
    local b = {}
    b.img = love.graphics.newImage(file)
    b.img:setFilter("nearest", "nearest")
    b.w = b.img:getWidth()*playbtnscale
    b.h = b.img:getHeight()*playbtnscale
    b.x = screenW/2 - b.w/2
    b.y = y
    return b
end

function showbar(bar)
    bar.time = 0 
    bar.visible = true
end


function draw(obj, mode, r, g, b)
    love.graphics.setColor(r, g, b)
    love.graphics.rectangle(mode, obj.x, obj.y, obj.w, obj.h)
end

function love.mousepressed(mx, my, btn)
    if inmenu and btn == 1 and
        mx > playbtn1.x and mx < playbtn1.x + playbtn1.w and
        my> playbtn1.y and my < playbtn1.y + playbtn1.h then

        chapteh.y = 100
        inmenu = false
        beforeroundtimer = 3

    elseif picking and btn ==1 then
        for i, p in ipairs(choices) do
            if mx > p.x and mx < p.x + p.icon:getWidth()*7 and my > p.y and my< p.y+ p.icon:getHeight()*7 then
               p.active = true
               picking = false
               gamepause = false
               startround()
               beforeroundtimer = 3
               break
            end
        end
    end
end




function love.draw()
    
    for i, band in ipairs(bands) do
        local text = band.point
        local gap = 10
        local textx = screenW*2/10 - wall1.w*2 - gap
        local texty = band.y + bandh/2 - font1:getHeight()/2

        love.graphics.setFont(font2)

        love.graphics.setColor(bands[i].colour)
        love.graphics.rectangle("fill", 0 , band.y, screenW, bandh)

        if not inmenu then
            love.graphics.setColor(1,1,1)
            love.graphics.print(text, textx, texty)
        end
    end

     love.graphics.setColor(0.20, 0.10, 0.28)

        if wall1.change == true then
            if wall1.time <= wall1.blingtime then
                local t = wall1.time/wall1.blingtime
                love.graphics.setColor(1*(1-t) + 0.20*t, 0.8*(1-t) + 0.10*t, 0*(1-t) + 0.28*t)
            else
                love.graphics.setColor(0.20, 0.10, 0.28)
                wall1.time = 0
                wall1.change = false
                wall1.touched = false
            end
        end

        love.graphics.rectangle("fill", wall1.x, wall1.y, wall1.w, wall1.h)

        love.graphics.setColor(0.20, 0.10, 0.28)

        if wall2.change == true then
            if wall2.time <= wall2.blingtime then
                local t2 = wall2.time/wall2.blingtime
                 love.graphics.setColor(1*(1-t2) + 0.20*t2, 0.8*(1-t2) + 0.10*t2, 0*(1-t2) + 0.28*t2)
            else
                love.graphics.setColor(0.20, 0.10, 0.28)
                wall2.time = 0
                wall2.change = false
                wall2.touched = false
            end
        end

        love.graphics.rectangle("fill", wall2.x, wall2.y, wall2.w, wall2.h)
        draw(wall1, 'line', 0,0,0)
        draw(wall2, 'line', 0,0,0)

    love.graphics.setFont(font1)

    if beforeroundtimer >0 then
        love.graphics.setColor(1,1,1)
        love.graphics.setFont(font3)
        love.graphics.printf(math.ceil(beforeroundtimer), 0, screenH/2 - font3:getHeight()/2, screenW, "center")
    end
    
    if not Player.hidden then
        local img = Player.normal

        if Player.velocity ~= 0 then
            img = Player.jumping
        
        elseif love.keyboard.isDown("d") then
            if not Player.slacking then
                img = Player.walkright
            else
                img = Player.tiredright
            end
            Player.lastfacing = 1

        elseif love.keyboard.isDown("a") then
            if not Player.slacking then
                img = Player.walkleft
            else
                img = Player.tiredleft
            end
            Player.lastfacing = -1
        end

        love.graphics.setColor(1,1,1)
        love.graphics.draw(img, Player.x - 12 * playerscale, Player.y - 2 *playerscale, 0,playerscale, playerscale)
    end
    

    love.graphics.setColor(0.12, 0.06, 0.18)
    love.graphics.rectangle("fill",0, ground.y, screenW, ground.h)
    draw(ground, 'line', 0,0,0)

    if inmenu then

        love.graphics.setColor(1,1,1)
        love.graphics.draw(logo, screenW/2, 300, 0, 2,2, logo:getWidth()/2, logo:getHeight()/2)

        local mx, my = love.mouse.getPosition()
        local hovering = mx > playbtn1.x and mx < playbtn1.x + playbtn1.w and
                         my> playbtn1.y and my < playbtn1.y + playbtn1.h

        if hovering then
            love.graphics.setColor(1,1,1)
            love.graphics.draw(playbtn1.img, playbtn2.x, playbtn2.y + 10, 0, playbtnscale, playbtnscale)

        else
            love.graphics.setColor(1,1,1)
            love.graphics.draw(playbtn2.img, playbtn2.x, playbtn2.y, 0, playbtnscale, playbtnscale)
        end

    else

        if timeminigame.start then
            local clockw = timer:getWidth() * clockscale
            local clockx = (screenW*8/10 + wall2.w + screenW)/2 - clockw/2
            local clocky = 50

            love.graphics.setColor(1,1,1)
            love.graphics.draw(timer, clockx, clocky, 0, clockscale, clockscale)

            love.graphics.setFont(font3)
            if timeminigame.settime <= 5 then
                love.graphics.setColor(1,0,0)
            else
                love.graphics.setColor(0,0,0)
            end
            love.graphics.printf(string.format("%.1f", timeminigame.settime),clockx, clocky + 22*clockscale - font3:getHeight()/2, clockw, 'center')
            love.graphics.setFont(font1)
        end

        if timeminigame.ended then
            if not picking then
                love.graphics.setColor(0,0,0, 0.6)
                love.graphics.rectangle('fill', textbackground.x - textbackground.w/2, textbackground.y - textbackground.h/2, textbackground.w, textbackground.h)
                draw(textbackground, 'line', 0,0,0)
                
                if timeminigame.finisheddrawing == true then
                    if timeminigame.showtime >= 0 or gamepause then
                        local sign = ""
                        if kickcount > timeminigame.requiredpoint then
                            sign = ">"
                        elseif kickcount < timeminigame.requiredpoint then
                            sign = "<"
                        elseif kickcount == timeminigame.requiredpoint then
                            sign = "="
                        end

                        love.graphics.setColor(1,0.8,0)
                        love.graphics.printf(kickcount .. " " .. sign .. " " .. timeminigame.requiredpoint, 0, screenH/2 - font1:getHeight()/2, screenW, 'center')
                    end
                end
            end
        end

        if gamepause then
            if not picking then
                local blinki = 1
                if textbackground.blinked then
                    blinki = 0
                else
                    blinki = 1
                end
                love.graphics.setColor(1,1,1, blinki)
                love.graphics.setFont(font3)
                love.graphics.printf("Press E to continue", 0, screenH/2 + 180 - font1:getHeight()/2, screenW, 'center')
                love.graphics.setFont(font1)
            end
        end

        if monkeyupgrade.active then
            love.graphics.setColor(1,1,1)
            for i,p in ipairs(peel) do
                if not gamepause then
                    love.graphics.draw(monkeyupgrade.bananapeel,p.x, p.y,0, p.scale, p.scale)
                end
            end
        end
        
        for i, p in ipairs(choices) do
            if picking == true then
                love.graphics.setColor(1,1,1)
                love.graphics.draw(p.icon, p.x , p.y, 0,7,7)
            end
        end

        love.graphics.setColor(1,1,1)
        love.graphics.print(timeminigame.requiredpoint, 10, 10)
        love.graphics.print(timeminigame.round, 10, 150)

        love.graphics.setColor(1,0,0)

        for i, part in ipairs(kickparticles) do
            love.graphics.setColor(1,0,0)
            love.graphics.rectangle("fill", part.x, part.y, part.w, part.h)
        end

        for i in ipairs(windparticles) do
            local line = windparticles[i]
            love.graphics.setColor(1,1,1, line.life*0.5)
            love.graphics.rectangle("fill",line.x, line.y, line.w, line.h)
        end

        if not chapteh.hidden then
            local img = chapteh.upimg
            if chapteh.velocity >= 0 then
                img = chapteh.downimg
            else
                img = chapteh.upimg
            end

            if chapteh.kicked2 then
                if chapteh.time <= chapteh.flashtime then
                    if kickpower > 0 then
                        local drawsize = 10*chaptehscale
                        local drawx = chapteh.x - chapteh.overhang
                        local drawy = chapteh.y - chapteh.h/2
                        local t = chapteh.time/chapteh.flashtime 

                        love.graphics.setColor(1,1,1)
                        love.graphics.draw(img, drawx, drawy,0, drawsize,drawsize)
                        love.graphics.setColor(1,1,1,1-t)
                        love.graphics.draw(img, drawx, drawy, 0, drawsize, drawsize)
                    end
                else
                    chapteh.time = 0
                    chapteh.kicked1 = false
                    chapteh.kicked2 = false
                end
            end

            local tilt = math.rad(heightwind*90/250)
            if chapteh.resting or chapteh.onground then
                tilt = 0
            end

            love.graphics.setColor(1,1,1)
            love.graphics.draw(img, chapteh.x + chapteh.w/2 , chapteh.y + chapteh.h/2 , tilt, chaptehscale, chaptehscale, img:getWidth()/2, img:getHeight()/2)

            if chapteh.time <= chapteh.flashtime and chapteh.kicked2 then
                local t = chapteh.time/chapteh.flashtime
                love.graphics.setColor(1,1,1,1-t)
                love.graphics.draw(chapteh.flashwhite, chapteh.x + chapteh.w/2 , chapteh.y + chapteh.h/2 , tilt, chaptehscale, chaptehscale, chapteh.flashwhite:getWidth()/2, chapteh.flashwhite:getHeight()/2)
            end
        end

        local powerbarw = 15
        local powerbarh = Player.h
        local gap = 16
        local powerbarx = Player.x + Player.w + gap
        local powerbary = Player.y

        local powerpercent = chargetime/maxcharge
        local fillh = powerbarh*powerpercent

        local energybarw = 15
        local energybarh = Player.h
        local gap = 16
        local energybarx = Player.x - gap
        local energybary  = Player.y

        local energypercent = Player.energy/Player.MaxEnergy
        local energyfillh = energybarh * energypercent

        if energypercent <= 0 then
            energyfillh = 0 
        end

        for i, p in ipairs(bars) do 
            if p.visible == true then

                if p == powerbar then
                         love.graphics.setColor(1, 0.8, 0)
                    love.graphics.rectangle("fill", powerbarx, powerbary + powerbarh - fillh, powerbarw, fillh)
                    love.graphics.setColor(0, 0, 0)
                    love.graphics.rectangle("line", powerbarx, powerbary, powerbarw, powerbarh)

                elseif p == energybar then
                      love.graphics.setColor(0.2, 1, 0.3)
                    love.graphics.rectangle("fill", energybarx, energybary + energybarh - energyfillh, energybarw, energyfillh)

                    love.graphics.setColor(0,0,0)
                    love.graphics.rectangle("line", energybarx, energybary, energybarw, energybarh)

                end
            end
        end

        love.graphics.setColor(1, 0.8, 0)

        if kickcount == 5  then
            love.graphics.print("Nice!", screenW/2 - font1size/2, 100)
            showcounter = false
        else
            showcounter = true
            love.graphics.print(kickcount, screenW/2 - font1size/2, 100)
        end

        local scale = 5
        local gap = 10

        local rowwidth = Player.hearts*heart1:getWidth() + 2* gap
        local startx = (screenW*7/10 + wall2.w + screenW)/2 - rowwidth/2

        for i = 1, Player.hearts do
            love.graphics.setColor(1,1,1)
            local step = heart1:getWidth()*scale + gap

            local x = startx + (i-1) * step
            local y = 150

            love.graphics.draw(heart1, x,y, 0, scale, scale)
        end

    end

    love.graphics.setColor(1,1,1)

end
