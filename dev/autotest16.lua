-- языки. Сегмент = любая буква + код языка (Lde, Lfr...): язык игры задаёт config.xml. Ищет непереведённое, наложения, выход за рамки, обрезанное.
TT = TT or { step = 1, wait = 0 }
local function log( s ) local h = io.open( "ex_test.log", "a" ); h:write( GameGetFrameNum() .. " " .. tostring( s ) .. "\n" ); h:close() end
local h = io.open( "seg.txt" ); local SEG = h:read( "*l" ); h:close()
local steps = {}
local function add( w, f ) steps[#steps+1] = { w, f } end
local function P() return EX.profile() end
local function site( t ) for _, s in ipairs( EX.sites() ) do if s.t == t then return s end end end
local function check( n, ok, extra ) log( ( ok and "PASS " or "FAIL " ) .. n .. ( extra ~= nil and " | " .. tostring( extra ) or "" ) ) end

------------------------------------------------ наблюдение
local seen = {}
local function once( kind, s ) local k = kind .. "|" .. TT.page .. "|" .. s; if not seen[k] and not seen[kind .. s] then seen[k] = true; seen[kind .. s] = true; log( kind .. " [" .. TT.page .. "] " .. ( string.gsub( s, "\n", "\\n" ) ) ) end end
local function cyr( s ) return string.find( s, "[\208\209][\128-\191]" ) end
local function leak( s, where ) if type( s ) == "string" and EX.lang ~= "ru" and cyr( s ) then once( "LEAK", ( where or "" ) .. s ) end end
if not TT.hook then
	TT.hook, TT.page = true, "-"
	local text, panel, fit, hit, begin, finish = UI.text, UI.panel, UI.fit, UI.hit, UI.begin, UI.finish
	UI.begin = function() TT.t, TT.p, TT.k = {}, {}, {}; return begin() end
	UI.text = function( x, y, s, c, o )
		s = TR( tostring( s ) )
		if TT.page ~= "lang" then leak( s ) end
		local w = text( x, y, s, c, o )
		local al = o and o.al
		if s ~= "" and not ( o and o.font == UI.NUM ) then TT.t[#TT.t+1] = { al == "c" and x - w / 2 or al == "r" and x - w or x, y, w, s } end
		return w
	end
	UI.panel = function( x, y, w, h, st, z ) TT.p[#TT.p+1] = { x, y, w, h }; return panel( x, y, w, h, st, z ) end
	UI.fit = function( s, w ) local r = fit( s, w ); if r ~= TR( s ) then once( "CUT", TR( s ) .. " -> " .. r ) end return r end
	UI.hit = function( key, ... ) local l, r, hov = hit( key, ... ); TT.k[#TT.k+1] = key; if TT.hover and TT.hover == key then hov = true end return l, r, hov end
	UI.finish = function()
		if TT.look then
			for i, a in ipairs( TT.t ) do
				for j = i + 1, #TT.t do local b = TT.t[j]
					local ox, oy = math.min( a[1] + a[3], b[1] + b[3] ) - math.max( a[1], b[1] ), math.min( a[2] + 8, b[2] + 8 ) - math.max( a[2], b[2] )
					if ox > 1 and oy > 1 then once( "OVERLAP", a[4] .. " / " .. b[4] .. " (" .. math.floor( ox ) .. ")" ) end
				end
				local best
				for _, q in ipairs( TT.p ) do
					local function has( x ) return x >= q[1] and x <= q[1] + q[3] and a[2] + 4 >= q[2] and a[2] + 4 <= q[2] + q[4] end
					if ( has( a[1] + 1 ) or has( a[1] + a[3] - 1 ) ) and ( not best or q[3] * q[4] < best[3] * best[4] ) then best = q end
				end
				if best then local d = math.max( best[1] - a[1], a[1] + a[3] - best[1] - best[3] ); if d > -1 then once( "OUT", a[4] .. " (" .. math.floor( d + 0.5 ) .. ")" ) end end
				if a[1] < 0 or a[1] + a[3] > UI.W then once( "SCREEN", a[4] ) end
			end
		end
		return finish()
	end
	local imp, line = GamePrintImportant, GamePrint
	GamePrintImportant = function( a, b, ... ) leak( TR( a ), "!" ); leak( TR( b ), "!" ); return imp( a, b, ... ) end
	GamePrint = function( a, ... ) leak( TR( a ), "!" ); return line( a, ... ) end
end

UI.ALIAS.x_orders = { "tasks", UI.ALIAS.orders[2], 2 }
UI.ALIAS.x_bp = { "craft", UI.ALIAS.bench[2], 2 }
local function seed( p )
	local s = P(); s.report = nil
	s.unlocked, s.depth_max, s.depth, s.keys, s.best = 5, 2, 1, 3, 2
	s.conds = { "", "dark", "rich", "", "fragile", "" }
	s.grave = { zone = 2, items = { EX.new_card( "BOMB" ), EX.new_card( "LIGHT_BULLET" ), EX.new_card( "DAMAGE" ) } }
	s.stats = { kills = 312, guards = 7, loot = 940, fastest = 187, saved = 2 }
	s.raids, s.extracted, s.deaths = 23, 17, 6
	EX.set_gold( p, 3450 ); s.gold = 3450
	local all = EX.all_spells()
	for i = 1, 26 do table.insert( s.stash, EX.new_card( all[( i * 37 ) % #all + 1] ) ) end
	for _, id in ipairs( { "LIGHT_BULLET", "LIGHT_BULLET", "LIGHT_BULLET", "BOMB", "BOMB", "SPEED", "HEAVY_BULLET", "HOMING", "BURST_2", "DAMAGE" } ) do table.insert( s.stash, EX.new_card( id ) ) end
	table.insert( s.stash, EX.QUEST_WANDS.last )
	for _, id in ipairs( { "FIREBALL", "TORCH", "CHAINSAW", "LASER", "SPREAD_REDUCE" } ) do EX.give( p, EX.new_card( id ) ) end
	GamePickUpInventoryItem( p, EntityLoad( "data/entities/items/wand_unshuffle_05.xml", 256, 3370 ), false )
	s.perks = { { id = "EX_QUICK", left = 2 }, { id = "CRITICAL_HIT", left = 3 } }
	s.hp, s.slots, s.prizes = 3, 1, 5
	for i, id in ipairs( all ) do if i % 3 == 0 then s.seen[id] = true end end
	s.orders = { { t = "bring", cat = "blast", n = 2, gold = 300, done = false }, { t = "kills", n = 25, spell = "NUKE", done = false }, { t = "fast", n = 240, gold = 300, done = true } }
	s.hide = { lv = { alchemy = 2, forge = 1, scribe = 2, lookout = 3, mine = 1 }, tank = { water = 1400, blood = 700, oil = 300, magic_liquid_berserk = 200 } }
	EX.save()
end
-- каждую страницу смотрим, потом наводим курсор на всё по очереди
local function page( n, tag )
	add( 3, function() TT.page = tag or n; EX.S( "PANEL", n ) end )
	add( 14, function() TT.look = true end )
	add( 2, function() TT.look = false; log( "SHOT " .. ( tag or n ) ); TT.i, TT.keys = 0, {}; local n = {}; for _, k in ipairs( TT.k ) do local f = string.gsub( k, "%d", "" ); n[f] = ( n[f] or 0 ) + 1; if n[f] <= 4 then TT.keys[#TT.keys+1] = k end end end )
	add( 28, function() end )
	add( 1, function() TT.i = TT.i + 1; TT.hover = TT.keys[TT.i]; if TT.hover then TT.step = TT.step - 1 end end )
	add( 2, function() TT.hover = nil end )
end
add( 100, function( p ) log( "START язык " .. EX.lang .. " игра " .. EX.game_lang() .. " выбор " .. EX.lang_choice() ); check( "язык выбран сам", EX.lang == ( SEG == "M" and EX.game_lang() or string.sub( SEG, 2 ) ) ) end )
add( 5, seed )
add( 40, function( p ) for _, w in ipairs( EX.carried( p ).wands ) do if EX.item_value( EX.read_item( w ) ) > 0 then EX.save_blueprint( w ); EX.set_insured( w, true ) end end; table.insert( P().blueprints, { "SPEED", "HEAVY_BULLET", "BOMB", "DAMAGE", "NOLLA" } ); if not P().shop[1] then EX.stock_shop() end; EX.S( "MARK", 0 )
	-- тексты, до которых страницами не добраться
	for _, q in ipairs( EX.QUESTS ) do for _, st in ipairs( q.steps ) do leak( TR( EX.quest_text( st.goal ) ) ); leak( TR( st.text ) ); for _, w in ipairs( st.reward ) do local d = EX.quest_describe( w ); leak( TR( d.name ) ); leak( TR( d.short ) ); leak( TR( d.desc ) ) end end end
	for _, g in ipairs( { { t = "kills", n = 3 }, { t = "saved", n = 2 }, { t = "meteors", n = 2 }, { t = "time", sec = 200, z = 2, n = 1 }, { t = "bring", min = 3, n = 2 }, { t = "extract", z = 3, n = 2 }, { t = "bosses", n = 2 } } ) do leak( TR( EX.quest_text( g ) ) ) end
	for c in pairs( EX.ORDERS.cats ) do leak( EX.order_text( { t = "bring", cat = c, n = 2 } ) ) end
	for _, t in ipairs( { "vault", "cond", "loot" } ) do leak( TR( EX.order_text( { t = t, n = 2 } ) ) ) end
	for _, z in ipairs( EX.COLLECTION ) do leak( TR( EX.prize_text( z ) ) ) end
	for m in pairs( EX.HIDE.names ) do leak( ( EX.mat_name( m ) ) ) end
	for _, n in ipairs( { 1, 2, 5, 21 } ) do log( "формы: " .. EX.plural( n, "ключ", "ключа", "ключей" ) .. ", " .. EX.plural( n, "вылазка", "вылазки", "вылазок" ) .. ", " .. TF( "{1} в могиле", EX.plural( n, "вещь ждёт", "вещи ждут", "вещей ждут" ) ) ) end
	log( "подсказка: " .. EX.exit_hint( 0, 0 ) .. TF( ", глубина {1}", 2 ) )
end )
for _, n in ipairs( { "stash", "shop", "bench", "x_bp" } ) do page( n ) end
add( 2, function() UI.reset_pages() end )
for _, n in ipairs( { "merge", "hide_alchemy", "hide_forge", "hide_scribe", "hide_lookout", "hide_mine", "hide_anchor", "perks", "upgrade", "orders", "x_orders", "journal", "portal", "lang" } ) do page( n ) end
add( 5, function( p )
	EX.S( "PANEL", "" ); TT.page = "hints"; local t = {}
	for _, tag in ipairs( { "ex_base", "ex_hide" } ) do for _, e in ipairs( EntityGetWithTag( tag ) ) do local c = EntityGetFirstComponentIncludingDisabled( e, "InteractableComponent" ); if c then local s = ComponentGetValue2( c, "ui_text" ); leak( s ); t[#t+1] = s end end end
	log( "подписи: " .. table.concat( t, "; " ) )
	EX.EVENT_CHANCE, EX.KEYS.site_chance = 100, 100; EX.EVENTS.list = { "trader" }; P().perks = { { id = "EX_COMPASS", left = 2 } }; EX.sync_perks( p )
	log( "launch " .. tostring( EX.launch( p, 2 ) ) ) -- темнота, глубина 1, могила, торговец
end )
add( 250, function() TT.page = "hud"; TT.look = true end ); add( 2, function() TT.look = false; log( "SHOT hud" ) end )
add( 40, function() EX.S( "TIME", 340 ); EX.S( "KILLS", 14 ); local s = site( "trader" ); TT.pos = { s.x - 30, s.y - 14 } end )
add( 150, function( p ) TT.look = true; EX.set_gold( p, 400 ); for _, e in ipairs( EntityGetWithTag( "ex_raid_prop" ) ) do local c = EntityGetFirstComponentIncludingDisabled( e, "InteractableComponent" ); if c then leak( ComponentGetValue2( c, "ui_text" ) ) end end end )
page( "merchant" ); page( "pocket" )
add( 2, function() EX.S( "PANEL", "" ); local s = site( "exit" ); TT.pos = { s.x - 20, s.y - 14 } end )
add( 420, function() TT.page = "extract"; TT.look = true end ); add( 2, function( p ) TT.look = false; log( "SHOT extract" ); EX.S( "KEYS", 2 ); for _, id in ipairs( { "BLACK_HOLE", "MINE", "MINE", "LASER" } ) do EX.give( p, EX.new_card( id ) ) end end )
add( 30, function( p ) TT.pos = nil; EX.S( "ALLY", 1 ); EX.extract( p ) end )
add( 200, function() end ); page( "result" )
add( 5, function( p ) EX.clear_report(); EX.S( "PANEL", "" ); P().report = { ok = false, zone = 2, depth = 1, cond = "dark", kills = 12, time = 400, buried = 3, back = 1, descents = 1, orders = 1 } end )
page( "result", "death" )
-- смена языка на ходу
add( 5, function() EX.clear_report(); TT.page = "switch"; EX.set_lang( SEG == "Lru" and "en" or "en" ); check( "сменён на английский", TR( "Сундук" ) == "Stash" and EX.lang == "en" ); EX.S( "PANEL", "stash" ) end )
add( 40, function( p ) local ok; for _, e in ipairs( EntityGetWithTag( "ex_base" ) ) do local c = EntityGetFirstComponentIncludingDisabled( e, "InteractableComponent" ); if c and ComponentGetValue2( c, "name" ) == "stash" then ok = ComponentGetValue2( c, "ui_text" ) end end; check( "подпись сундука сменилась", ok == "[E] Stash", ok ); log( "SHOT switch" ) end )
add( 40, function() EX.set_lang( "auto" ); check( "снова как в игре", EX.lang == EX.game_lang() ) end )
add( 10, function() log( "DONE" ) end )
function TT_tick()
	local p = EX.player(); if not p then return end
	local d = EntityGetFirstComponentIncludingDisabled( p, "DamageModelComponent" ); if d then ComponentSetValue2( d, "hp", ComponentGetValue2( d, "max_hp" ) ) end
	if TT.pos then EntityApplyTransform( p, TT.pos[1], TT.pos[2] ) end
	TT.wait = TT.wait + 1
	local s = steps[TT.step]
	if s and TT.wait >= s[1] then TT.wait = 0; TT.step = TT.step + 1; local ok, err = pcall( s[2], p ); if not ok then log( "FAIL STEP " .. ( TT.step - 1 ) .. " " .. tostring( err ) ) end end
end
