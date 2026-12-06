WIDTH = 0 -- LARGURA
HEIGHT = 0 -- ALTURA

   --0| 10  20  30
----------------------------------------> X
    --|
  --10|
    --|
  --20|
    --|
  --30|
    --|
    --|
    --|
    --|
   -- \/
   
   -- Y

function love.load()
    WIDTH, HEIGHT = love.graphics.getDimensions()
end

function love.update(dt)
end

function love.draw()

    love.graphics.setColor(1, 1, 1)
    local font = love.graphics.getFont()
    love.graphics.printf("Hello Love2D", 0, (HEIGHT - font:getHeight())/2, WIDTH, "center")
end

function love.keypressed(key)
    if key == "escape" then
        love.event.quit()
    end
end
