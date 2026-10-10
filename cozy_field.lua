--model


function new_field(x,y)
  local field = {}
  for i = 1, x do
    field[i] = {}
    for j = 1, y do
      field[i][j] = new_square()
    end
  end
  log("field created")
  return field
end

function new_square()
  local square = {}
    if flr(rnd(2)) == 1 then
      square.spr_soil = spr_soil_dry
    else  
      square.spr_soil = spr_soil_wet
      square.dry_time = time() + rnd(wet_duration_s)
    end
    square.plant_type = nil
    square.plant_stage = 0
    return square
end

function get_plant_spr(plant_type)
  local plants = {
    turnip = {
      spr_turnip_seed,
      spr_turnip_1,
      spr_turnip_2,
      spr_turnip_3,
      spr_turnip_mature,
    },
    carrot = {
      spr_carrot_seed,
      spr_carrot_1,
      spr_carrot_2,
      spr_carrot_3,
      spr_carrot_mature,
    },
  }
  return plants[plant_type]
end




--business logic


function field_interacter(x, y, action, checker, doer)
  for i = 1, field_size_x do
    for j = 1, field_size_y do
      local square = model.field[i][j]
      local sx = i * ( 8 + pad_x)
      local sy = j * ( 8 + pad_y)
      local dist = max(abs(x-sx), abs(y-sy))
      if dist < 5 and 
        checker(square) do
        doer(square)
        log("[%][%] %", i, j, action)
      end
    end
  end
end

function is_expired(timestamp, duration_s)
  return (timestamp + duration_s) < time()
end

function is_wet(square)
  return square.spr_soil == spr_soil_wet
end

function is_empty(square)
  return square.plant_type == nil
end

function is_planted(square)
  return square.plant_type ~= nil
end

function is_mature(square)
  return is_planted(square) and
    square.plant_stage >= #get_plant_spr(square.plant_type)
end

function should_grow(square)
  return is_planted(square) and 
    is_wet(square) and 
    not is_mature(square) and 
    is_expired(square.last_grown, grow_duration_s)
end

is_being_watered = function(square)
  return not is_wet(square)
end

water_square = function(square)
  square.spr_soil = spr_soil_wet
  square.dry_time = time() + rnd(wet_duration_s)
end

is_being_planted = function(square)
  return is_empty(square)
end

plant_square = function(square, plant_type)
  square.plant_type = plant_type
  square.plant_stage = 1
  square.last_grown = time()
end

is_being_harvested = function(square)
  return is_mature(square)
end

harvest_square = function(square)
  model.inventory.crops[square.plant_type .. "s"] = 
  model.inventory.crops[square.plant_type .. "s"] + 1
  log("total harvest: %", model.inventory.crops[square.plant_type .. "s"])
  square.plant_type = nil
end



--update


function dry_field()
  for i = 1, field_size_x do
    for j = 1, field_size_y do
      local square = model.field[i][j]
      if is_wet(square) and
        square.dry_time < time() then
          square.spr_soil = spr_soil_dry
      end
    end
  end
end


function grow_plants()
  for i = 1, field_size_x do
    for j = 1, field_size_y do
      local square = model.field[i][j]
      if should_grow(square) then
        square.plant_stage = square.plant_stage + 1
        square.last_grown = time()
      end
    end
  end
end



--draw

function draw_field(x, y)
  for i = 1, field_size_x do
    for j = 1, field_size_y do
      local square = model.field[i][j]
      local sx = (i * (8 + x))
      local sy = (j * (8 + y))
      spr(square.spr_soil, sx, sy)
      if square.plant_type then
        spr(get_plant_spr(square.plant_type)[square.plant_stage], sx, sy)
      end
    end
  end
end