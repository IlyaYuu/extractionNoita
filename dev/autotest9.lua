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
	local w = EX.carried( p ).wands[3]
	ComponentObjectSetValue2( EntityGetFirstComponentIncludingDisabled( w, "AbilityComponent" ), "gun_config", "deck_capacity", 12 )
	for _, c in ipairs( EntityGetAllChildren( w ) or {} ) do EntityRemoveFromParent( c ); EntityKill( c ) end
	for i, id in ipairs( { "LIGHT_BULLET", "SPEED", "DAMAGE", "BOMB", "HOMING" } ) do EX.fill_wand( w, { { kind = "card", id = id, uses = -1, sx = i - 1, sy = 0 } }, 0, 0 ) end
	s.orders = { { t = "bring", cat = "blast", n = 2, gold = 300, done = false }, { t = "kills", n = 25, spell = "NUKE", done = false }, { t = "fast", n = 240, gold = 300, done = true } }
	EX.save()
end

add( 100, function( p ) log( "START " .. SEG .. " " .. full( p ) ) end )
if SEG == "A" or SEG == "B" then
	add( 5, function( p ) seed( p ) end )
	add( 40, function( p ) for _, w in ipairs( EX.carried( p ).wands ) do if EX.item_value( EX.read_item( w ) ) > 0 then EX.save_blueprint( w ); EX.set_insured( w, true ) end end; table.insert( P().blueprints, { "SPEED", "HEAVY_BULLET", "BOMB", "DAMAGE", "NOLLA" } ) end )
	for _, n in ipairs( { "stash", "shop", "bench", "merge", "perks", "upgrade", "orders", "journal", "portal" } ) do show( n, 60 ) end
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
		add( 260, function( p ) TT.nohp = true; log( "dying " .. full( p ) ); EntityInflictDamage( p, 500, "DAMAGE_MELEE", "t", "NORMAL", 0, 0 ) end )
	else
		add( 60, function( p ) log( "NEW GAME " .. full( p ) .. " report=" .. tostring( P().report and P().report.buried ) .. "/" .. tostring( P().report and P().report.back ) .. " grave=" .. tostring( P().grave and #P().grave.items ) ) end )
		add( 100, function( p ) EX.clear_report(); EX.S( "PANEL", "" ); log( "closed " .. full( p ) ) end )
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
	if TT.nohp then TT.dead = ( TT.dead or 0 ) + 1; if TT.dead == 90 then local r = P().report; log( "after death report=" .. tostring( r and r.buried ) .. "/" .. tostring( r and r.back ) .. " in_raid=" .. tostring( P().in_raid ) ); log( "DONE" ) end return end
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

local sim = { x = 0, y = 0, rects = {} }
if SEG == "C" or SEG == "D" or SEG == "E" then
	local raw_hit, raw_begin = UI.raw_hit, UI.begin
	function UI.begin() local w, h = raw_begin(); UI.mx, UI.my, UI.shift = sim.x, sim.y, sim.shift; sim.now, sim.over = {}, {}; return w, h end
	function UI.raw_hit( key, x, y, w, h )
		raw_hit( key, x, y, w, h )
		sim.now[key] = { x, y, w, h }
		local hov = sim.x >= x and sim.x < x + w and sim.y >= y and sim.y < y + h
		if hov then sim.over[#sim.over+1] = key end
		if x < 0 or y < 0 or x + w > UI.W or y + h > UI.H then log( "FAIL off screen: " .. key ) end
		return false, false, hov
	end
	function InputIsKeyJustDown( k ) return sim.key == k end
	function InputIsMouseButtonJustDown( b ) return b == 1 and ( sim.press or sim.l ) or b == 2 and sim.r or b == sim.wheel or false end
	function InputIsMouseButtonDown( b ) return b == 1 and sim.hold or false end
end
local acts, cur, phase = {}, nil, 0
local function act( name, what, arg, check ) acts[#acts+1] = { name, what, arg, check } end
local function snap( p )
	local s, c = P(), EX.carried( p )
	local w = c.wands[3]
	local ws = w and EX.wand_slots( w )
	return { panel = EX.G( "PANEL" ), gold = EX.get_gold( p ), pg = s.gold, stash = #s.stash, cards = #c.cards, wands = #c.wands, pocket = s.pocket and s.pocket.id, bp = #s.blueprints, bb = #s.buyback, shop = #s.shop, perks = #s.perks, orders = #s.orders, keys = s.keys, hp = s.hp, slots = s.slots, prizes = s.prizes, depth = s.depth,
		wn = ws and ws.n or 0, all = ( function() local n = 0; for _, e in ipairs( c.wands ) do n = n + EX.wand_slots( e ).n end return n end )(), cap = ws and ws.cap or 0, w = w and wand_str( w ) or "-", ins = w and EX.is_insured( w ), st = EX.state() }
end
local can = EX.can_move; function EX.can_move( p, s, t ) local ok, why = can( p, s, t ); TT.why = tostring( s.it and ( s.it.id or s.it.kind ) ) .. " -> " .. t.k .. " " .. tostring( ok ) .. " " .. tostring( why ); return ok, why end
local function total( s ) return s.stash + s.cards + s.all + ( s.pocket and 1 or 0 ) end
local passed, failed = 0, 0
local function run( p )
	if not cur then
		cur = table.remove( acts, 1 )
		if not cur then log( "TOTAL passed " .. passed .. ", failed " .. failed ); TT.run = false; return end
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
	elseif what == "burst" then
		last = arg[2] * arg[3] + 12
		local r = sim.last and sim.last[arg[1]]
		if phase == 1 then sim.x, sim.y = r[1] + r[3] / 2, r[2] + r[4] / 2 end
		if phase >= 4 and ( phase - 4 ) % arg[3] == 0 and ( phase - 4 ) / arg[3] < arg[2] then sim.l = true end
	elseif what == "drag2" then
		last = 20
		local r = sim.last and sim.last[arg[1]]
		local t = type( arg[2] ) == "table" and { arg[2][1], arg[2][2], 0, 0 } or sim.last and sim.last[arg[2]]
		if phase == 1 then
			if not r or not t then log( "FAIL " .. name .. ": none " .. ( r and tostring( arg[2] ) or arg[1] ) ); failed = failed + 1; cur = nil; return end
			sim.x, sim.y, sim.to = r[1] + r[3] / 2, r[2] + r[4] / 2, { t[1] + t[3] / 2, t[2] + t[4] / 2 }
		end
		if phase == 3 then sim.press, sim.hold = true, true end
		if phase >= 5 and phase <= 9 then sim.x, sim.y = sim.x + ( sim.to[1] - sim.x ) / ( 10 - phase ), sim.y + ( sim.to[2] - sim.y ) / ( 10 - phase ) end
		if phase == 12 then
			sim.hold = false
		end
	elseif what == "burstr" then
		last = arg[2] * arg[3] + 12
		local r = sim.last[arg[1]]
		if phase == 1 then sim.x, sim.y = r[1] + r[3] / 2, r[2] + r[4] / 2 end
		if phase >= 4 and ( phase - 4 ) % arg[3] == 0 and ( phase - 4 ) / arg[3] < arg[2] then sim.r = true end
	elseif what == "drag" then
		local r = sim.last and sim.last[arg[1]]
		if phase == 1 and r then sim.x, sim.y = r[1] + r[3] / 2, r[2] + 4; sim.rx = r end
		if phase == 3 then sim.press, sim.hold = true, true end
		if phase == 6 then sim.y = sim.rx[2] + sim.rx[4] - 3 end
		if phase == 10 then sim.hold = false end
	else
		if phase == 1 then
			local r = sim.last and sim.last[arg]
			if not r then log( "FAIL " .. name .. ": no button " .. arg ); failed = failed + 1; cur = nil; return end
			sim.x, sim.y = r[1] + r[3] / 2, r[2] + r[4] / 2
		end
		sim.shift = what == "shift"
		if phase == 4 then sim.l, sim.r = what ~= "rclick", what == "rclick" end
		if phase == 3 and #sim.over > 1 then log( "FAIL apply: " .. table.concat( sim.over, ", " ) ) end
	end
	if what ~= "shift" then sim.shift = false end
	if phase >= last then
		local a, b = sim.before, snap( p )
		local ok, res = true, nil
		if check then ok, res = pcall( check, a, b ); if ok then ok = res end end
		if ok then passed = passed + 1 else failed = failed + 1 end
		log( ( ok and "PASS " or "FAIL " ) .. name .. ( ok and "" or " | " .. tostring( res ) .. " | before: " .. EX.serialize( a ):sub( 1, 0 ) .. a.panel .. " g" .. a.gold .. " s" .. a.stash .. " c" .. a.cards .. " w" .. a.wn .. " after: " .. b.panel .. " g" .. b.gold .. " s" .. b.stash .. " c" .. b.cards .. " w" .. b.wn .. " | " .. tostring( TT.why ) .. ", pocket " .. tostring( a.pocket ) .. " and " .. tostring( b.pocket ) ) )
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
	local function k( f ) return function( a, b ) return total( a ) == total( b ) and f( a, b ) end end
	act( "B opens the base", "key", 5, function( a, b ) return a.panel == "" and b.panel == "stash" end )
	act( "dragging: bag -> stash", "drag2", { "b0", { 480, 250 } }, k( function( a, b ) return b.cards == a.cards - 1 and b.stash == a.stash + 1 end ) )
	act( "dragging: stash -> bag, slot 10", "drag2", { "s1", "b10" }, k( function( a, b ) return b.cards == a.cards + 1 and b.stash == a.stash - 1 and EX.places( EX.player(), "bag" )[10] ~= nil end ) )
	act( "dragging: inside bag 10 -> 3", "drag2", { "b10", "b3" }, k( function( a, b ) return b.cards == a.cards end ) )
	act( "dragging: bag -> wand", "drag2", { "b1", "ws2_6" }, k( function( a, b ) return b.wn == a.wn + 1 and b.cards == a.cards - 1 end ) )
	act( "dragging: inside wand", "drag2", { "ws2_6", "ws2_7" }, k( function( a, b ) return b.wn == a.wn and b.w ~= a.w end ) )
	act( "dragging: stash -> occupied slot", "drag2", { "s3", "ws2_7" }, k( function( a, b ) return b.wn == a.wn and b.stash == a.stash and b.w ~= a.w end ) )
	act( "dragging: stash -> wand icon", "drag2", { "s4", "w2" }, k( function( a, b ) return b.wn == a.wn + 1 and b.stash == a.stash - 1 end ) )
	act( "dragging: wand -> another wand", "drag2", { "ws2_7", "ws0_0" }, k( function( a, b ) return b.wn == a.wn end ) )
	act( "dragging: wand -> pocket", "drag2", { "ws2_0", "pocket" }, k( function( a, b ) return b.pocket and b.wn == a.wn - 1 end ) )
	act( "another spell into pocket", "do", function() P().pocket = EX.new_card( "NUKE" ) end )
	act( "dragging: stash -> occupied pocket", "drag2", { "s5", "pocket" }, k( function( a, b ) return b.pocket and b.pocket ~= a.pocket and b.stash == a.stash end ) )
	act( "dragging: pocket -> bag", "drag2", { "pocket", "b12" }, k( function( a, b ) return not b.pocket and b.cards == a.cards + 1 end ) )
	act( "dragging outside: nothing changes", "drag2", { "b2", { 200, 188 } }, same( "cards", "stash", "w" ) )
	act( "spell into potion slot", "drag2", { "b2", "it2" }, same( "cards", "stash", "w" ) )
	local function pl() local r = {}; for i, e in pairs( EX.places( EX.player(), "wand" ) ) do local x, y = ComponentGetValue2( EntityGetFirstComponentIncludingDisabled( e, "ItemComponent" ), "inventory_slot" ); r[#r+1] = i .. "=" .. e .. ":" .. EX.read_item( e ).gun.deck_capacity .. "(" .. x .. "," .. y .. ")" end; return table.concat( r, " " ) end
	act( "prior", "do", function( p ) log( pl() ); local at = EX.places( p, "wand" ); local e = at[0]; TT.first = tostring( e ); local ok, why = EX.move( p, { k = "wand", i = 0, e = e, it = EX.read_item( e ) }, { k = "wand", i = 1 } ); log( "move " .. tostring( ok ) .. " " .. tostring( why ) .. " " .. pl() ); TT.w = 6 end ); act( "at once", "wait", 2, function() log( pl() ); return true end ); act( "swap wands", "drag2", { "w0", "w3" }, function( a, b ) log( pl() ); return b.wands == a.wands and true end )
	act( "wand -> stash", "drag2", { "w2", { 480, 250 } }, function( a, b ) return b.wands == a.wands - 1 and b.stash == a.stash + 1 end )
	act( "wand back with RMB", "rclick", "s1", function( a, b ) return b.wands == a.wands + 1 and b.stash == a.stash - 1 end )
	act( "swap wands 2", "drag2", { "w1", "w2" }, function( a, b ) return b.wands == a.wands and total( a ) == total( b ) end )
	act( "potion -> stash RMB", "rclick", "it0", function( a, b ) return b.stash == a.stash + 1 end )
	act( "RMB from wand", "rclick", "ws2_1", k( function( a, b ) return b.wn == a.wn - 1 and b.stash == a.stash + 1 end ) )
	act( "click picks up", "click", "s6", same( "cards", "stash" ) )
	act( "second click puts down", "click", "b14", k( function( a, b ) return b.cards == a.cards + 1 end ) )
	act( "click picks up 2", "click", "s6", same( "cards", "stash" ) ); act( "RMB cancels", "rclick", "b13", same( "cards", "stash" ) )
	act( "put away bag", "click", "all", k( function( a, b ) return b.cards == 0 end ) )
	act( "stack with Shift", "shift", "s9", k( function( a, b ) return b.cards >= a.cards + 1 end ) )
	act( "5 quick RMB", "burstr", { "s8", 5, 4 }, k( function( a, b ) return b.cards == a.cards + 5 end ) )
	act( "spell filter", "click", "sf3" ); act( "modifiers", "click", "sp3" ); act( "sorting", "click", "sort" ); act( "frame", "wait", 40 )
	act( "disassemble wand", "click", "clear", k( function( a, b ) return b.cards == a.cards end ) )
	act( "section 2", "key", 31, function( a, b ) return b.panel == "shop" end )
	act( "buy by click", "click", "lot3", function( a, b ) return b.gold < a.gold and b.shop == a.shop - 1 end )
	act( "buy by dragging", "drag2", { "lot3", { 460, 250 } }, function( a, b ) return b.gold < a.gold and b.shop == a.shop - 1 end )
	act( "goods missed", "drag2", { "lot3", { 100, 200 } }, same( "gold", "shop" ) )
	act( "new goods", "click", "reroll", function( a, b ) return b.gold == a.gold - 100 and b.shop == 7 end )
	act( "sell by click", "click", "sl2", function( a, b ) return b.gold > a.gold and b.stash == a.stash - 1 and b.bb == a.bb + 1 end )
	act( "sell by dragging", "drag2", { "sl3", { 150, 180 } }, function( a, b ) return b.gold > a.gold and b.stash == a.stash - 1 end )
	act( "buyback", "click", "bb1", function( a, b ) return b.gold < a.gold and b.bb == a.bb - 1 end )
	act( "on person", "click", "st2" ); act( "frame", "wait", 40 )
	act( "E closes", "key", 8, function( a, b ) return b.panel == "" end )
	act( "drag and close", "key", 5 ); act( "picked up", "click", "sl2" ); act( "E with item in hand", "key", 8, function( a, b ) return b.panel == "" and total( a ) == total( b ) and not UI.drag end )
elseif SEG == "D" then
	act( "B", "key", 5 ); act( "section 3", "key", 32, function( a, b ) return b.panel == "craft" end )
	act( "wand not at the limit", "do", function( p ) local ab = EntityGetFirstComponentIncludingDisabled( EX.carried( p ).wands[3], "AbilityComponent" ); ComponentObjectSetValue2( ab, "gun_config", "deck_capacity", 12 ) end )
	act( "wand choice", "click", "bw3" ); act( "upgrade slots", "click", "up1", function( a, b ) return b.cap == a.cap + 1 and b.gold < a.gold end )
	act( "insure", "click", "insure", function( a, b ) return b.ins and b.gold < a.gold end ); act( "frame", "wait", 40 )
	act( "blueprints", "click", "ct2" ); act( "remember", "click", "savebp", function( a, b ) return b.bp == a.bp + 1 end )
	act( "take out", "do", function( p ) EX.wand_clear( p, EX.carried( p ).wands[3] ) end )
	act( "assemble", "click", "bpgo1", function( a, b ) return b.wn > 0 and total( a ) == total( b ) end ); act( "frame", "wait", 40 )
	act( "erase", "click", "bpx1", function( a, b ) return b.bp == a.bp - 1 end )
	act( "merge", "click", "ct3" ); act( "weak ones", "click", "auto" ); act( "remove one", "click", "ms2" ); act( "merge too early", "click", "merge", same( "stash", "cards" ) )
	act( "add by dragging", "drag2", { "mp5", "ms3" } ); act( "frame", "wait", 40 )
	act( "do merge", "click", "merge", function( a, b ) return total( b ) == total( a ) - 2 end )
	act( "manual 1", "click", "mp1" ); act( "manual 2", "click", "mp2" ); act( "remove by dragging", "drag2", { "ms1", "mp9" } ); act( "manual 3", "click", "mp3" ); act( "manual 4", "rclick", "mp4" )
	act( "merge manually", "click", "merge", function( a, b ) return total( b ) == total( a ) - 2 end )
	act( "section 4", "key", 33, function( a, b ) return b.panel == "hide" end )
	act( "forge module", "click", "hm2" ); act( "build", "click", "hbuild", function( a, b ) return b.gold == a.gold - 350 and EX.hide_level( "forge" ) == 1 end )
	act( "section 5", "key", 34, function( a, b ) return b.panel == "grow" end )
	act( "choose perk", "click", "pk7" ); act( "take perk", "click", "perkbuy", function( a, b ) return b.perks == a.perks + 1 and b.gold == a.gold - 300 end ); act( "regular ones", "click", "pt2" ); act( "frame", "wait", 40 ); act( "from mods", "click", "pt3" ); act( "own ones", "click", "pt1" ); act( "frame", "wait", 40 )
	act( "forever", "click", "gt2" ); act( "health", "click", "uhp", function( a, b ) return b.hp == a.hp + 1 and b.gold < a.gold end )
	act( "stash", "click", "uslots", function( a, b ) return b.slots == a.slots + 1 and b.gold < a.gold end )
	act( "double click on reset", "burst", { "reset", 3, 5 }, same( "gold", "stash" ) ); act( "reset: cancel", "click", "resetno", same( "gold", "stash" ) )
	act( "section 6", "key", 35, function( a, b ) return b.panel == "tasks" end ); act( "hunter chain", "click", "qchunter" ); act( "orders", "click", "tt2" ); act( "turn in order", "click", "oc1", function( a, b ) return b.orders == a.orders - 1 and b.gold == a.gold + 300 end )
	act( "pause", "wait", 15 ); act( "replace order", "click", "ox1", function( a, b ) return b.gold == a.gold - 50 and b.orders == a.orders end ); act( "frame", "wait", 40 )
	act( "journal", "click", "tt3" ); act( "prize", "click", "prize", function( a, b ) return b.prizes == a.prizes + 1 and b.keys == a.keys + 3 end )
	act( "scroll down", "drag", { "collbar" } ); act( "reached the end", "wait", 5, function() local n, l = EX.collection(); return sim.last["cl" .. #l] ~= nil end ); act( "frame", "wait", 40 )
	act( "workbench from floor", "do", function() EX.S( "PANEL", "bench" ) end ); act( "section opened", "wait", 3, function( a, b ) return b.panel == "craft" and sim.last["up1"] ~= nil end )
	act( "upgrades from floor", "do", function() EX.S( "PANEL", "upgrade" ) end ); act( "section 2 opened", "wait", 3, function( a, b ) return b.panel == "grow" and sim.last["uhp"] ~= nil end )
	act( "section 7 with mouse", "click", "nav7", function( a, b ) return b.panel == "portal" end )
	act( "depth -", "click", "d-", function( a, b ) return b.depth == a.depth - 1 end ); act( "zone 2", "click", "z2" ); act( "frame", "wait", 40 ); act( "zone 1", "click", "z1" )
	act( "set off", "click", "launch", function( a, b ) return b.st == "travel" and b.panel == "" end )
	act( "road", "wait", 200, function( a, b ) return b.st == "raid" end )
	act( "G pocket", "key", 10, function( a, b ) return b.panel == "pocket" end ); act( "give", "do", function( p ) EX.give( p, EX.new_card( "BOMB" ) ) end ); act( "hide", "click", "pc0", function( a, b ) return b.pocket and b.cards == a.cards - 1 end ); act( "frame", "wait", 30 )
	act( "G closes", "key", 10, function( a, b ) return b.panel == "" end )
elseif SEG == "E" then
	act( "G pocket at base", "key", 10, function( a, b ) return b.panel == "pocket" end )
	act( "put", "drag2", { "pc1", "pocket" }, function( a, b ) return b.pocket and b.cards == a.cards - 1 end )
	act( "exchange", "click", "pc0", function( a, b ) return b.pocket and b.pocket ~= a.pocket and b.cards == a.cards end )
	act( "frame", "wait", 50 )
	act( "get out", "click", "pocket", function( a, b ) return not b.pocket and b.cards == a.cards + 1 end )
	act( "close button", "click", "close", function( a, b ) return b.panel == "" end )
	act( "goods", "do", function( p ) EX.S( "GOODS", EX.serialize( { { it = EX.new_card( "LASER" ), price = 200 }, { t = "key", price = 150 }, { t = "heal", price = 80 } } ) ) end )
	act( "raid", "do", function( p ) EX.launch( p, 1 ); EX.S( "GOODS", EX.serialize( { { it = EX.new_card( "LASER" ), price = 200 }, { t = "key", price = 150 }, { t = "heal", price = 80 } } ) ) end )
	act( "road", "wait", 200, function( a, b ) return b.st == "raid" end )
	act( "merchant", "do", function( p ) EX.set_gold( p, 300 ); EX.S( "PANEL", "merchant" ) end )
	act( "frame", "wait", 50 )
	act( "buy key", "click", "g2", function( a, b ) return b.gold == 150 and EX.N( "KEYS" ) == 1 end )
	act( "expensive", "click", "g1", same( "gold", "cards" ) )
	act( "close E", "key", 8, function( a, b ) return b.panel == "" end )
	act( "go home", "do", function( p ) EX.give( p, EX.new_card( "BLACK_HOLE" ) ); P().orders[3].done = true; EX.extract( p ) end )
	act( "road home", "wait", 200, function( a, b ) return b.st == "base" and b.panel == "result" end )
	act( "further", "click", "rok", function( a, b ) return b.panel == "" and not P().report end )
	act( "empty", "wait", 30, function( a, b ) return b.panel == "" end )
	act( "without wands", "do", function( p ) for _, w in ipairs( EX.carried( p ).wands ) do EX.store( p, w ) end end )
	act( "workbench", "do", function() EX.S( "PANEL", "bench" ) end ); act( "frame", "wait", 50, function( a, b ) return b.wands == 0 end )
	act( "raid without a wand", "do", function() EX.S( "PANEL", "portal" ) end ); act( "frame", "wait", 50 )
	act( "full stash", "do", function( p ) for _ = #P().stash + 1, EX.stash_size() do table.insert( P().stash, EX.new_card( "BOMB" ) ) end; EX.S( "PANEL", "stash" ) end )
	act( "nowhere to put", "rclick", "b0", same( "stash", "cards" ) )
	act( "frame", "wait", 50 )
	act( "another section by itself", "do", function() EX.S( "PANEL", "shop" ) end )
	act( "B closes", "key", 5, function( a, b ) return b.panel == "" end )
end

if SEG == "R" then
	local raw_hit, raw_finish, prev = UI.hit, UI.finish, ""
	function UI.hit( key, ... ) local l, r, hov = raw_hit( key, ... ); if TT.real and ( l or r ) then log( ( l and "CLICK " or "RCLICK " ) .. key ) end; if hov then TT.hov = key end; return l, r, hov end
	function UI.finish()
		raw_finish()
		local mx, my = InputGetMousePosOnScreen()
		local s = string.format( "mouse %.0f,%.0f -> %.1f,%.1f over %s | %s", mx, my, UI.mx, UI.my, tostring( TT.hov ), EX.player() and full( EX.player() ) or "" )
		if TT.real and s ~= prev then prev = s; log( s ) end
		TT.hov = nil
	end
end
