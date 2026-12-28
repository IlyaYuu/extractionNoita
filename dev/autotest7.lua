-- автопилот для проверки интерфейса. Сегменты: A,B - разделы базы; C - клики (их шлёт post.ps1); H - HUD, итоги, смерть; M - копия сейва игрока
TT = TT or { step = 1, wait = 0 }
local function log( s ) local h = io.open( "ex_test.log", "a" ); h:write( GameGetFrameNum() .. " " .. tostring( s ) .. "\n" ); h:close() end
TT.log = log
local h = io.open( "seg.txt" ); local SEG = h:read( "*l" ); h:close()
local steps = {}
local function add( w, f ) steps[#steps+1] = { w, f } end
local function dm( e ) return EntityGetFirstComponentIncludingDisabled( e, "DamageModelComponent" ) end
local function P() return EX.profile() end
local function show( n, w, tag ) add( 3, function() GlobalsSetValue( "EX_PANEL", n ); log( "SHOT " .. ( tag or n ) ) end ); add( w or 110, function() end ) end
local function names( l ) local r = {}; for _, it in ipairs( l ) do r[#r+1] = EX.item_name( it ) end; table.sort( r ); return table.concat( r, "; " ) end
local function full( p ) local c, s = EX.carried( p ), P(); return string.format( "%s panel=%s hands=%dw/%di/%dc stash=%d gold=%d/%d keys=%d bp=%d pocket=%s perks=%d orders=%d shop=%d bb=%d", EX.state(), EX.G( "PANEL" ), #c.wands, #c.items, #c.cards, #s.stash, s.gold, EX.get_gold( p ), s.keys, #s.blueprints, s.pocket and s.pocket.id or "-", #s.perks, #s.orders, #s.shop, #s.buyback ) end
local function wand_str( w ) local ws, r = EX.wand_slots( w ), {}; for i = 0, ws.cap - 1 do r[#r+1] = ws.slots[i] and ws.slots[i].it.id or "." end; return ws.n .. "/" .. ws.cap .. " [" .. table.concat( r, " " ) .. "] perm=" .. #ws.perms end
local function site( t ) for _, s in ipairs( EX.sites() ) do if s.t == t then return s end end end
TT.full, TT.wand_str = full, wand_str

local function seed( p )
	local s = P()
	s.unlocked, s.depth_max, s.depth, s.keys, s.best = 5, 2, 1, 3, 2
	s.conds = { "", "dark", "rich", "", "fragile", "" }
	s.grave = { zone = 2, items = { EX.new_card( "BOMB" ), EX.new_card( "LIGHT_BULLET" ), EX.new_card( "DAMAGE" ) } }
	s.stats = { kills = 312, guards = 7, loot = 940, fastest = 187, saved = 2 }
	s.raids, s.extracted, s.deaths = 23, 17, 6
	EX.set_gold( p, 3450 ); s.gold = 3450
	local all = EX.all_spells()
	for i = 1, 26 do table.insert( s.stash, EX.new_card( all[( i * 37 ) % #all + 1] ) ) end
	for _, id in ipairs( { "LIGHT_BULLET", "LIGHT_BULLET", "LIGHT_BULLET", "BOMB", "BOMB", "SPEED", "HEAVY_BULLET", "HOMING", "BURST_2", "DAMAGE" } ) do table.insert( s.stash, EX.new_card( id ) ) end
	for _, id in ipairs( { "FIREBALL", "TORCH", "CHAINSAW", "LASER", "SPREAD_REDUCE" } ) do EX.give( p, EX.new_card( id ) ) end
	GamePickUpInventoryItem( p, EntityLoad( "data/entities/items/wand_unshuffle_05.xml", 256, 3370 ), false )
	s.perks = { { id = "EXTRA_HP", left = 2 }, { id = "CRITICAL_HIT", left = 3 } }
	s.hp, s.slots = 3, 1
	for i, id in ipairs( all ) do if i % 3 == 0 then s.seen[id] = true end end
	s.prizes = 5
	s.orders = { { t = "bring", cat = "blast", n = 2, gold = 300, done = false }, { t = "kills", n = 25, spell = "NUKE", done = false }, { t = "fast", n = 240, gold = 300, done = true } }
	EX.save()
end

add( 100, function( p ) log( "START " .. SEG .. " " .. full( p ) ) end )
if SEG == "A" or SEG == "B" then
	add( 5, function( p ) seed( p ) end )
	add( 40, function( p ) for _, w in ipairs( EX.carried( p ).wands ) do if EX.item_value( EX.read_item( w ) ) > 0 then EX.save_blueprint( w ); EX.set_insured( w, true ) end end; table.insert( P().blueprints, { "SPEED", "HEAVY_BULLET", "BOMB", "DAMAGE", "NOLLA" } ) end )
	if SEG == "A" then show( "stash" ); show( "shop" ); show( "bench" ); show( "merge" ); show( "perks" )
	else show( "upgrade" ); show( "orders" ); show( "journal" ); show( "portal" ); show( "pocket" ) end
elseif SEG == "C" or SEG == "D" or SEG == "E" then
	add( 5, function( p ) seed( p ) end )
	add( 60, function( p ) log( "READY " .. full( p ) ); TT.run = true end )
	add( 5, function() if TT.run then TT.step = TT.step - 1 end end )
elseif SEG == "H" then
	add( 5, function( p ) seed( p ); EX.EVENT_CHANCE, EX.KEYS.site_chance = 100, 100; EX.EVENTS.list = { "trader" }; P().conds[1] = "" end )
	add( 60, function( p ) log( "launch " .. tostring( EX.launch( p, 1 ) ) ) end )
	add( 200, function( p ) log( "SHOT hud " .. full( p ) ) end )
	add( 100, function( p ) EX.S( "TIME", 340 ); EX.S( "KILLS", 14 ); local s = site( "trader" ); TT.pos = { s.x - 30, s.y - 14 } end )
	add( 170, function( p ) log( "SHOT hud2" ); EX.set_gold( p, 400 ); EX.S( "PANEL", "merchant" ) end )
	add( 100, function() EX.S( "PANEL", "" ); local s = site( "exit" ); TT.pos = { s.x - 20, s.y - 14 } end )
	add( 400, function( p ) log( "SHOT extract " .. EX.G( "PROGRESS" ) ); for _, id in ipairs( { "BLACK_HOLE", "MINE", "MINE", "LASER" } ) do log( tostring( EX.give( p, EX.new_card( id ) ) ) ) end end )
	add( 100, function( p ) TT.pos = nil; EX.extract( p ) end )
	add( 200, function( p ) log( "SHOT result " .. full( p ) .. " report=" .. tostring( P().report ~= nil ) ) end )
	add( 100, function( p ) EX.S( "PANEL", "" ); EX.clear_report(); log( "launch2 " .. tostring( EX.launch( p, 2 ) ) ) end )
	add( 200, function( p ) EX.S( "TIME", 610 ); log( "SHOT hud3" ) end )
	add( 80, function( p ) log( "SHOT death" ); local r = EX.on_death( p ); log( r ); P().in_raid = false; EX.S( "STATE", "base" ); EX.S( "COND", "" ); EntityApplyTransform( p, EX.BASE.x, EX.BASE.y ) end )
	add( 100, function( p ) log( full( p ) ) end )
elseif SEG == "R" then
	add( 5, function( p ) seed( p ) end )
	add( 60, function( p ) log( "READY " .. full( p ) ); TT.real = true end )
	add( 1300, function() end )
elseif SEG == "G" then
	if P().deaths == 0 then
		add( 5, function( p ) seed( p ); P().deaths = 0; for _, w in ipairs( EX.carried( p ).wands ) do if EX.item_value( EX.read_item( w ) ) > 0 then EX.set_insured( w, true ) end end end )
		add( 60, function( p ) log( "launch " .. tostring( EX.launch( p, 1 ) ) ) end )
		add( 260, function( p ) TT.nohp = true; log( "умираем " .. full( p ) ); EntityInflictDamage( p, 500, "DAMAGE_MELEE", "t", "NORMAL", 0, 0 ) end )
	else
		add( 60, function( p ) log( "НОВАЯ ИГРА " .. full( p ) .. " report=" .. tostring( P().report and P().report.buried ) .. "/" .. tostring( P().report and P().report.back ) .. " могила=" .. tostring( P().grave and #P().grave.items ) ) end )
		add( 100, function( p ) EX.clear_report(); EX.S( "PANEL", "" ); log( "закрыто " .. full( p ) ) end )
	end
elseif SEG == "M" then
	for _, n in ipairs( { "stash", "shop", "bench", "merge", "perks", "upgrade", "orders", "journal", "portal" } ) do show( n, 60 ) end
	add( 5, function( p ) log( full( p ) .. " launch " .. tostring( EX.launch( p, 1 ) ) ) end )
	add( 220, function( p ) log( "SHOT raid " .. full( p ) ) end )
	add( 5, function( p ) EX.extract( p ) end ); add( 180, function( p ) log( "SHOT home " .. full( p ) ) end )
end
add( 30, function() log( "DONE" ) end )

function TT_tick()
	local p = EX.player()
	if TT.nohp then TT.dead = ( TT.dead or 0 ) + 1; if TT.dead == 90 then local r = P().report; log( "после смерти report=" .. tostring( r and r.buried ) .. "/" .. tostring( r and r.back ) .. " in_raid=" .. tostring( P().in_raid ) ); log( "DONE" ) end return end
	if not p then return end
	ComponentSetValue2( dm( p ), "hp", ComponentGetValue2( dm( p ), "max_hp" ) )
	if TT.pos then EntityApplyTransform( p, TT.pos[1], TT.pos[2] ) end
	TT.wait = TT.wait + 1
	local s = steps[TT.step]
	if s and TT.wait >= s[1] then
		TT.wait = 0; TT.step = TT.step + 1
		local ok, err = pcall( s[2], p ); if not ok then log( "STEP " .. ( TT.step - 1 ) .. " ERROR " .. tostring( err ) ) end
	end
end


------------------------------------------------------------------ нажатия: мышь и клавиши изображает сам автопилот
-- Настоящую мышь тестовому окну не передать, пока она лежит в стороне, поэтому наведение считается по тем же прямоугольникам, что и в игре.
local sim = { x = 0, y = 0, rects = {} }
if SEG == "C" or SEG == "D" or SEG == "E" then
	local raw_hit, raw_begin = UI.raw_hit, UI.begin
	function UI.begin() local w, h = raw_begin(); UI.mx, UI.my, UI.shift = sim.x, sim.y, sim.shift; sim.now, sim.over = {}, {}; return w, h end
	function UI.raw_hit( key, x, y, w, h )
		raw_hit( key, x, y, w, h )
		sim.now[key] = { x, y, w, h }
		local hov = sim.x >= x and sim.x < x + w and sim.y >= y and sim.y < y + h
		if hov then sim.over[#sim.over+1] = key end
		if x < 0 or y < 0 or x + w > UI.W or y + h > UI.H then log( "FAIL за экраном: " .. key ) end
		return false, false, hov
	end
	function InputIsKeyJustDown( k ) return sim.key == k end
	function InputIsMouseButtonJustDown( b ) return b == 1 and ( sim.press or sim.l ) or b == 2 and sim.r or b == sim.wheel or false end
	function InputIsMouseButtonDown( b ) return b == 1 and sim.hold or false end
end
local acts, cur, phase = {}, nil, 0
-- what: "key" | "click" | "rclick" | "shift" | "wheel" | "wait" | "do"
local function act( name, what, arg, check ) acts[#acts+1] = { name, what, arg, check } end
local function snap( p )
	local s, c = P(), EX.carried( p )
	local w = c.wands[3]
	local ws = w and EX.wand_slots( w )
	return { panel = EX.G( "PANEL" ), gold = EX.get_gold( p ), pg = s.gold, stash = #s.stash, cards = #c.cards, wands = #c.wands, pocket = s.pocket and s.pocket.id, bp = #s.blueprints, bb = #s.buyback, shop = #s.shop, perks = #s.perks, orders = #s.orders, keys = s.keys, hp = s.hp, slots = s.slots, prizes = s.prizes, depth = s.depth,
		wn = ws and ws.n or 0, cap = ws and ws.cap or 0, w = w and wand_str( w ) or "-", ins = w and EX.is_insured( w ), st = EX.state() }
end
local function total( s ) return s.stash + s.cards + s.wn + ( s.pocket and 1 or 0 ) end
local passed, failed = 0, 0
local function run( p )
	if not cur then
		cur = table.remove( acts, 1 )
		if not cur then log( "ИТОГО прошло " .. passed .. ", не прошло " .. failed ); TT.run = false; return end
		phase, sim.before = 0, snap( p )
	end
	phase = phase + 1
	sim.l, sim.r, sim.key, sim.press, sim.wheel = false, false, nil, false, nil
	local name, what, arg, check = cur[1], cur[2], cur[3], cur[4]
	local last = 14
	if what == "wait" then last = arg
	elseif what == "do" then if phase == 1 then arg( p ) end
	elseif what == "key" then if phase == 1 then sim.key = arg end
	elseif what == "wheel" then local r = sim.last and sim.last[arg[1]]; if phase == 1 and r then sim.x, sim.y = r[1] + 5, r[2] + 5 end; if phase == 3 then sim.wheel = arg[2] end
	elseif what == "burst" then -- { кнопка, сколько раз, через сколько кадров }
		last = arg[2] * arg[3] + 12
		local r = sim.last and sim.last[arg[1]]
		if phase == 1 then sim.x, sim.y = r[1] + r[3] / 2, r[2] + r[4] / 2 end
		if phase >= 4 and ( phase - 4 ) % arg[3] == 0 and ( phase - 4 ) / arg[3] < arg[2] then sim.l = true end
	elseif what == "drag" then
		local r = sim.last and sim.last[arg[1]]
		if phase == 1 and r then sim.x, sim.y = r[1] + r[3] / 2, r[2] + 4; sim.rx = r end
		if phase == 3 then sim.press, sim.hold = true, true end
		if phase == 6 then sim.y = sim.rx[2] + sim.rx[4] - 3 end
		if phase == 10 then sim.hold = false end
	else
		if phase == 1 then
			local r = sim.last and sim.last[arg]
			if not r then log( "FAIL " .. name .. ": нет кнопки " .. arg ); failed = failed + 1; cur = nil; return end
			sim.x, sim.y = r[1] + r[3] / 2, r[2] + r[4] / 2
		end
		sim.shift = what == "shift"
		if phase == 4 then sim.l, sim.r = what ~= "rclick", what == "rclick" end
		if phase == 3 and #sim.over > 1 then log( "FAIL наложение: " .. table.concat( sim.over, ", " ) ) end
	end
	if phase >= last then
		local a, b = sim.before, snap( p )
		local ok, res = true, nil
		if check then ok, res = pcall( check, a, b ); if ok then ok = res end end
		if ok then passed = passed + 1 else failed = failed + 1 end
		log( ( ok and "PASS " or "FAIL " ) .. name .. ( ok and "" or " | " .. tostring( res ) .. " | до: " .. EX.serialize( a ):sub( 1, 0 ) .. a.panel .. " g" .. a.gold .. " s" .. a.stash .. " c" .. a.cards .. " w" .. a.wn .. " после: " .. b.panel .. " g" .. b.gold .. " s" .. b.stash .. " c" .. b.cards .. " w" .. b.wn ) )
		cur = nil
	end
end
local raw_draw = EX.draw
function EX.draw()
	local p = EX.player()
	if TT.run and p then run( p ) end
	raw_draw()
	sim.last = sim.now
end

local function same( ... ) local f = { ... }; return function( a, b ) for _, k in ipairs( f ) do if a[k] ~= b[k] then return false end end return true end end
if SEG == "C" then
	act( "B открывает базу", "key", 5, function( a, b ) return a.panel == "" and b.panel == "stash" end )
	act( "5 быстрых кликов", "burst", { "cc1", 5, 4 }, function( a, b ) return a.cards - b.cards == 5 or b.cards == 0 end )
	act( "4 быстрых клика обратно", "burst", { "s1", 4, 3 }, function( a, b ) return b.cards - a.cards == 4 end )
	act( "сумка -> сундук", "click", "cc1", function( a, b ) return b.cards == a.cards - 1 and b.stash == a.stash + 1 end )
	act( "сундук -> сумка", "click", "s1", function( a, b ) return b.cards == a.cards + 1 and b.stash == a.stash - 1 end )
	act( "предмет -> сундук", "click", "ci1", function( a, b ) return b.stash == a.stash + 1 end )
	act( "продажа из сундука ПКМ", "rclick", "s8", function( a, b ) return b.stash == a.stash - 1 and b.gold > a.gold and b.bb == a.bb + 1 and b.gold == b.pg end )
	act( "в карман ПКМ", "rclick", "cc1", function( a, b ) return b.pocket and b.cards == a.cards - 1 end )
	act( "из кармана", "click", "pocket", function( a, b ) return not b.pocket and b.cards == a.cards + 1 end )
	act( "сложить все", "click", "all", function( a, b ) return b.cards == 0 and total( a ) == total( b ) end )
	act( "сложить пустую сумку", "click", "all", same( "cards", "stash" ) )
	act( "фильтр посохов", "click", "sf2" ); act( "фильтр заклинаний", "click", "sf3" ); act( "сортировка", "click", "sort" )
	act( "взять стопку", "shift", "s1", function( a, b ) return b.cards >= a.cards + 1 and total( a ) == total( b ) end )
	act( "раздел 2 клавишей", "key", 31, function( a, b ) return b.panel == "shop" end )
	act( "покупка", "click", "lot3", function( a, b ) return b.gold < a.gold and b.shop == a.shop - 1 and b.cards == a.cards + 1 end )
	act( "дорогой посох", "click", "lot1", function( a, b ) return b.gold <= a.gold end )
	act( "новый товар", "click", "reroll", function( a, b ) return b.gold == a.gold - 100 and b.shop == 7 end )
	act( "продажа", "click", "sl2", function( a, b ) return b.gold > a.gold and b.stash == a.stash - 1 end )
	act( "выкуп", "click", "bb1", function( a, b ) return b.gold < a.gold and b.bb == a.bb - 1 end )
	act( "вкладка при себе", "click", "st2" )
	act( "раздел верстак мышью", "click", "nav3", function( a, b ) return b.panel == "bench" end )
	act( "выбор посоха", "click", "bw3" )
	act( "запомнить чертёж", "click", "savebp", function( a, b ) return b.bp == a.bp + 1 end )
	act( "вынуть ПКМ", "rclick", "slot0", function( a, b ) return b.wn == a.wn - 1 and total( a ) == total( b ) end )
	act( "поставить в свободную", "click", "pl1", function( a, b ) return b.wn == a.wn + 1 and total( a ) == total( b ) end )
	act( "выбрать ячейку", "click", "slot1", same( "w" ) )
	act( "замена в ячейке", "click", "pl3", function( a, b ) return b.wn == a.wn and b.w ~= a.w and total( a ) == total( b ) end )
	act( "снять выбор", "click", "slot2" ); 
	act( "перестановка: первая", "click", "slot2", same( "wn" ) )
	act( "перестановка: вторая", "click", "slot0", same( "wn" ) )
	act( "кадр", "wait", 60 )
	act( "вынуть всё", "click", "clear", function( a, b ) return b.wn == 0 and total( a ) == total( b ) end )
	act( "вкладка чертежей", "click", "bt3" )
	act( "собрать по чертежу", "click", "bpgo1", function( a, b ) return b.wn > 0 and total( a ) == total( b ) end )
	act( "кадр2", "wait", 60 )
	act( "стереть чертёж", "click", "bpx1", function( a, b ) return b.bp == a.bp - 1 end )
	act( "посох не на пределе", "do", function( p ) local ab = EntityGetFirstComponentIncludingDisabled( EX.carried( p ).wands[3], "AbilityComponent" ); ComponentObjectSetValue2( ab, "gun_config", "deck_capacity", 12 ) end )
	act( "вкладка улучшений", "click", "bt2" )
	act( "улучшить ячейки", "click", "up1", function( a, b ) return b.cap == a.cap + 1 and b.gold < a.gold end )
	act( "застраховать", "click", "insure", function( a, b ) return b.ins and b.gold < a.gold end )
	act( "кадр3", "wait", 60 )
	act( "E закрывает", "key", 8, function( a, b ) return b.panel == "" end )
elseif SEG == "D" then
	act( "B", "key", 5 ); act( "раздел 4", "key", 33, function( a, b ) return b.panel == "merge" end )
	act( "слабые", "click", "auto" ); act( "убрать одно", "click", "ms2" ); act( "слить рано", "click", "merge", same( "stash", "cards" ) )
	act( "добавить", "click", "mp5" ); act( "кадр", "wait", 60 )
	act( "слить", "click", "merge", function( a, b ) return total( b ) == total( a ) - 2 end )
	act( "вручную 1", "click", "mp1" ); act( "вручную 2", "click", "mp2" ); act( "вручную 3", "click", "mp3" )
	act( "слить вручную", "click", "merge", function( a, b ) return total( b ) == total( a ) - 2 end )
	act( "раздел 5", "key", 34, function( a, b ) return b.panel == "perks" end )
	act( "выбрать перк", "click", "pk10" ); act( "взять перк", "click", "perkbuy", function( a, b ) return b.perks == a.perks + 1 and b.gold == a.gold - 120 end )
	act( "взять повторно", "click", "perkbuy", same( "gold", "perks" ) )
	act( "раздел 6", "key", 35 ); act( "здоровье", "click", "uhp", function( a, b ) return b.hp == a.hp + 1 and b.gold < a.gold end )
	act( "сундук", "click", "uslots", function( a, b ) return b.slots == a.slots + 1 and b.gold < a.gold end )
	act( "двойной клик по сбросу", "burst", { "reset", 3, 5 }, same( "gold", "stash" ) ); act( "сброс: отмена", "click", "resetno", same( "gold", "stash" ) )
	act( "раздел 7", "key", 36 ); act( "сдать заказ", "click", "oc1", function( a, b ) return b.orders == a.orders - 1 and b.gold == a.gold + 300 end )
	act( "пауза", "wait", 15 ); act( "заменить заказ", "click", "ox1", function( a, b ) return b.gold == a.gold - 50 and b.orders == a.orders end )
	act( "раздел 8", "key", 37 ); act( "приз", "click", "prize", function( a, b ) return b.prizes == a.prizes + 1 and b.keys == a.keys + 3 end )
	act( "колесо", "wheel", { "cl1", 5 } ); act( "прокручено", "wait", 5, function() return sim.last["cl20"] and not sim.last["cl1"] end )
	act( "полоса вниз", "drag", { "collbar" } ); act( "дошло до конца", "wait", 5, function() local n, l = EX.collection(); return sim.last["cl" .. #l] ~= nil end )
	act( "кадр", "wait", 40 )
	act( "сброс всего", "key", 35 ); act( "спросить", "click", "reset" ); act( "да", "click", "resetyes", function( a, b ) return b.stash == 0 and b.gold == 0 end )
	act( "ждём", "wait", 120, function( a, b ) return b.wands == 2 end )
	act( "вернуть", "key", 35 ); act( "вернуть прежний", "click", "restore", function( a, b ) return b.gold > 0 and b.stash > 20 end )
	act( "ждём2", "wait", 60 )
	act( "раздел 9", "key", 38, function( a, b ) return b.panel == "portal" end )
	act( "закрытая зона", "click", "z6" ); act( "кадр", "wait", 50 )
	act( "зона 1", "click", "z1" ); act( "глубина -", "click", "d-", function( a, b ) return b.depth == a.depth - 1 end ); act( "глубина +", "click", "d+", function( a, b ) return b.depth == a.depth + 1 end )
	act( "в путь", "click", "launch", function( a, b ) return b.st == "travel" and b.panel == "" end )
	act( "дорога", "wait", 200, function( a, b ) return b.st == "raid" end )
	act( "G карман", "key", 10, function( a, b ) return b.panel == "pocket" end ); act( "G закрывает", "key", 10, function( a, b ) return b.panel == "" end )
	act( "B в вылазке не работает", "key", 5, function( a, b ) return b.panel == "" end )
elseif SEG == "E" then
	act( "G карман на базе", "key", 10, function( a, b ) return b.panel == "pocket" end )
	act( "положить", "click", "pc2", function( a, b ) return b.pocket and b.cards == a.cards - 1 end )
	act( "занят", "click", "pc1", same( "pocket", "cards" ) )
	act( "кадр", "wait", 50 )
	act( "достать", "click", "pocket", function( a, b ) return not b.pocket and b.cards == a.cards + 1 end )
	act( "крестик", "click", "close", function( a, b ) return b.panel == "" end )
	act( "товар", "do", function( p ) EX.S( "GOODS", EX.serialize( { { it = EX.new_card( "LASER" ), price = 200 }, { t = "key", price = 150 }, { t = "heal", price = 80 } } ) ) end )
	act( "вылазка", "do", function( p ) EX.launch( p, 1 ); EX.S( "GOODS", EX.serialize( { { it = EX.new_card( "LASER" ), price = 200 }, { t = "key", price = 150 }, { t = "heal", price = 80 } } ) ) end )
	act( "дорога", "wait", 200, function( a, b ) return b.st == "raid" end )
	act( "торговец", "do", function( p ) EX.set_gold( p, 300 ); EX.S( "PANEL", "merchant" ) end )
	act( "кадр", "wait", 50 )
	act( "купить ключ", "click", "g2", function( a, b ) return b.gold == 150 and EX.N( "KEYS" ) == 1 end )
	act( "дорого", "click", "g1", same( "gold", "cards" ) )
	act( "закрыть E", "key", 8, function( a, b ) return b.panel == "" end )
	act( "домой", "do", function( p ) EX.give( p, EX.new_card( "BLACK_HOLE" ) ); P().orders[3].done = true; EX.extract( p ) end )
	act( "дорога домой", "wait", 200, function( a, b ) return b.st == "base" and b.panel == "result" end )
	act( "дальше", "click", "rok", function( a, b ) return b.panel == "" and not P().report end )
	act( "пусто", "wait", 30, function( a, b ) return b.panel == "" end )
	act( "без посохов", "do", function( p ) for _, w in ipairs( EX.carried( p ).wands ) do EX.store( p, w ) end end )
	act( "верстак", "do", function() EX.S( "PANEL", "bench" ) end ); act( "кадр", "wait", 50, function( a, b ) return b.wands == 0 end )
	act( "вылазка без посоха", "do", function() EX.S( "PANEL", "portal" ) end ); act( "кадр", "wait", 50 )
	act( "полный сундук", "do", function( p ) for _ = #P().stash + 1, EX.stash_size() do table.insert( P().stash, EX.new_card( "BOMB" ) ) end; EX.S( "PANEL", "stash" ) end )
	act( "класть некуда", "click", "cc1", same( "stash", "cards" ) )
	act( "кадр", "wait", 50 )
	act( "другой раздел сам", "do", function() EX.S( "PANEL", "shop" ) end )
	act( "B закрывает", "key", 5, function( a, b ) return b.panel == "" end )
end

-- настоящая мышь: её двигает post.ps1, когда за компьютером никого нет
if SEG == "R" then
	local raw_hit, raw_finish, prev = UI.hit, UI.finish, ""
	function UI.hit( key, ... ) local l, r, hov = raw_hit( key, ... ); if TT.real and ( l or r ) then log( ( l and "CLICK " or "RCLICK " ) .. key ) end; if hov then TT.hov = key end; return l, r, hov end
	function UI.finish()
		raw_finish()
		local mx, my = InputGetMousePosOnScreen()
		local s = string.format( "мышь %.0f,%.0f -> %.1f,%.1f над %s | %s", mx, my, UI.mx, UI.my, tostring( TT.hov ), EX.player() and full( EX.player() ) or "" )
		if TT.real and s ~= prev then prev = s; log( s ) end
		TT.hov = nil
	end
end
