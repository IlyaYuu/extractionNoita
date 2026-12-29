TT = TT or { step = 1, wait = 0 }
local function log( s ) local h = io.open( "ex_test.log", "a" ); h:write( GameGetFrameNum() .. " " .. tostring( s ) .. "\n" ); h:close() end
local h = io.open( "seg.txt" ); local SEG = h:read( "*l" ); h:close()
local steps = {}
local function add( w, f ) steps[#steps+1] = { w, f } end
local function P() return EX.profile() end
local function dm( e ) return EntityGetFirstComponentIncludingDisabled( e, "DamageModelComponent" ) end
local function hp( p ) return ComponentGetValue2( dm( p ), "hp" ), ComponentGetValue2( dm( p ), "max_hp" ) end
local function check( n, ok, extra ) log( ( ok and "PASS " or "FAIL " ) .. n .. ( extra ~= nil and " | " .. tostring( extra ) or "" ) ) end
local function site( t ) for _, s in ipairs( EX.sites() ) do if s.t == t then return s end end end
local function shot( n, panel, w, pre ) add( 5, function( p ) if pre then pre( p ) end; EX.S( "PANEL", panel or "" ) end ); add( w or 25, function() log( "SHOT " .. n ) end ); add( 75, function() EX.S( "PANEL", "" ) end ) end
if not TT.keyhook then TT.keyhook = InputIsKeyJustDown; InputIsKeyJustDown = function( k ) if TT.key == k then return true end return TT.keyhook( k ) end end
local function press_e() add( 1, function() TT.key = 8 end ); add( 1, function() TT.key = nil end ) end
local function stock( p )
	for l = 1, 9 do for _ = 1, 3 do SetRandomSeed( l, _ ); table.insert( P().stash, EX.new_card( EX.spell_of_level( l ) ) ) end end
end
local function flask( p, m, n ) local x, y = EntityGetTransform( p ); local e = EntityLoad( "data/entities/items/pickup/potion_empty.xml", x, y ); RemoveMaterialInventoryMaterial( e ); AddMaterialInventoryMaterial( e, m, n ); GamePickUpInventoryItem( p, e, false ); return e end
local function hide_n() local n, r = 0, {}; for _, e in ipairs( EntityGetInRadiusWithTag( -256, 3370, 300, "ex_hide" ) ) do if EntityGetRootEntity( e ) == e then n = n + 1; local c = EntityGetFirstComponentIncludingDisabled( e, "InteractableComponent" ); if c then r[#r+1] = ComponentGetValue2( c, "ui_text" ) end end end; return n, table.concat( r, "; " ) end

add( 120, function( p ) log( "START " .. SEG .. " " .. EX.state() ) end )
local function descent( full )
	add( 5, function( p )
		P().unlocked, P().conds = 1, { "" }; P().hide = {}; P().perks = {}; EX.sync_perks( p )
		EX.COND_CHANCE, EX.EVENT_CHANCE = 0, 0
		TT.g0 = P().gold; log( "launch " .. tostring( EX.launch( p, 1 ) ) )
	end )
	add( 260, function( p ) check( "raiding", EX.state() == "raid" ); EX.set_gold( p, 400 ); EX.S( "KEYS", 2 ); EX.S( "KILLS", 7 ); EX.S( "TIME", 100 ); local s = site( "exit" ); TT.pos = { s.x - 330, s.y - 14 } end )
	add( 120, function() local s = site( "exit" ); TT.pos = { s.x - 10, s.y - 16 } end )
	add( 200, function( p ) log( "PROGRESS " .. EX.N( "PROGRESS" ) .. " " .. EX.state() ); log( "SHOT wait" ); check( "too early to descend", EX.descent_info( p ) and EX.descent_info( p ).left > 0 ) end )
	press_e()
	add( 5, function() check( "E does not work before charging", EX.state() == "raid" ) end )
	add( 420, function( p ) log( "SHOT charged" ); check( "charged", EX.descent_info( p ).left == 0, EX.N( "PROGRESS" ) ); TT.wands = #EX.carried( p ).wands; ComponentSetValue2( dm( p ), "hp", 1 ); TT.god = false end )
	add( 60, function() end )
	press_e()
	add( 20, function( p ) log( "SHOT armed" ); check( "armed", EX.descent_info( p ) and EX.descent_info( p ).armed ); TT.pos0 = TT.pos end )
	add( 45, function() end )
	press_e()
	add( 2, function( p ) TT.pos = nil; check( "descent started", EX.state() == "travel" and EX.descents() == 1, EX.state() .. " " .. EX.descents() ); check( "zone closed: the same, depth 1", EX.N( "ZONE" ) == 1 and EX.depth() == 1 ) end )
	add( 300, function( p )
		local h, m = hp( p ); TT.god = nil
		check( "second level", EX.state() == "raid" and EX.N( "TIME" ) < 6, EX.state() .. " t=" .. EX.N( "TIME" ) )
		check( "items, keys and gold intact", EX.get_gold( p ) == 400 and EX.N( "KEYS" ) == 2 and #EX.carried( p ).wands == TT.wands and EX.N( "KILLS" ) >= 7, EX.get_gold( p ) .. " " .. EX.N( "KEYS" ) .. " " .. #EX.carried( p ).wands .. " " .. EX.N( "KILLS" ) )
		check( "healed by 30%", h > 1 and h < m, h .. " out of " .. m )
		check( "alarm earlier", EX.raid_cfg().danger_after == 240, EX.raid_cfg().danger_after )
		check( "time is shared", EX.total_time() > 100, EX.total_time() )
		log( "SHOT level2" )
		EX.S( "VAULT", "open" ); local s = site( "exit" ); TT.pos = { s.x - 330, s.y - 14 }
	end )
	add( 120, function() local s = site( "exit" ); TT.pos = { s.x - 10, s.y - 16 } end )
	add( 630, function( p ) local i, d = EX.descent_target(); check( "with a guard leads to zone 2", i == 2 and d == 1, tostring( i ) .. "/" .. tostring( d ) ) end )
	press_e(); add( 20, function() end ); press_e()
	add( 2, function() TT.pos = nil end )
	add( 300, function( p )
		check( "third level, zone 2", EX.state() == "raid" and EX.N( "ZONE" ) == 2 and EX.descents() == 2, EX.N( "ZONE" ) .. " " .. EX.descents() ); log( "SHOT level3" )
		check( "zone still closed in profile", P().unlocked == 1 )
		TT.cards = #EX.carried( p ).cards + #P().stash
		EX.extract( p )
	end )
	add( 260, function( p )
		local r = P().report
		check( "at home", EX.state() == "base" ); check( "gold: 400 x1.2 x2", P().gold - TT.g0 == 960, P().gold - TT.g0 ); check( "zone 2 opened", P().unlocked == 2 )
		check( "two spells for descents", #EX.carried( p ).cards + #P().stash - TT.cards == 2, #EX.carried( p ).cards + #P().stash - TT.cards )
		check( "report", r and r.descents == 2 and #r.cards >= 1, r and r.descents ); check( "counters reset", EX.descents() == 0 and EX.N( "TTIME" ) == 0 )
		check( "descent record", P().stats.descents >= 2 )
	end )
	add( 40, function() log( "SHOT result" ) end )
	add( 80, function() EX.clear_report(); EX.S( "PANEL", "" ) end )
end
local function hide( p1 )
	add( 5, function( p ) P().stash = {}; P().hide = {}; P().report = nil; EX.set_gold( p, 30000 ); P().gold = 30000; P().slots = 5; stock( p ); stock( p ); stock( p ); P().unlocked = 5; EX.refresh_board(); for _, it in ipairs( P().stash ) do it.free = nil end end )
	add( 90, function( p ) local n, s = hide_n(); check( "wing: 6 modules, workbench and lamps", n == 8, n .. " " .. s ) end )
	shot( "hide0", "hide_forge" )
	add( 5, function( p )
		for _, id in ipairs( EX.HIDE.order ) do
			local g, n, c = EX.get_gold( p ), #P().stash, EX.hide_cost( id )
			local ok, m = EX.hide_build( p, id )
			check( "building " .. id, ok and EX.hide_level( id ) == 1 and g - EX.get_gold( p ) == c.gold and n - #P().stash == c.n, m )
		end
		check( "repeat raid with anchor", EX.raid_cfg().extract_time == 23, EX.raid_cfg().extract_time )
	end )
	add( 60, function() local n, s = hide_n(); check( "modules updated", n == 8 and not s:find( "Build" ), n ) end )
	add( 5, function( p ) for _, e in ipairs( EX.carried( p ).items ) do EX.remove_carried( p, e ) end end )
	add( 10, function( p ) flask( p, "water", 1000 ); flask( p, "oil", 700 ); table.insert( P().stash, { kind = "potion", mats = { blood = 600, alcohol = 400 }, barrel = 1000 } ) end )
	shot( "tank", "hide_alchemy", 25 )
	add( 10, function( p )
		local f = EX.hide_flasks( p ); check( "flasks found", #f == 3, #f )
		log( tostring( select( 2, EX.hide_drain_all( p ) ) ) ); local t = P().hide.tank
		check( "merged down to one", t.water == 1000 and t.oil == 700 and t.blood == 600 and t.alcohol == 400, EX.serialize( t ) )
	end )
	add( 20, function( p ) check( "flasks empty and remained", #EX.hide_flasks( p ) == 0 and #EX.carried( p ).items == 2, #EX.carried( p ).items ); local a, b = EX.hide_brew( p, "speed" ); check( "brewing", a and P().hide.tank.water == nil and P().hide.tank.oil == 200, b ); a, b = EX.hide_brew( p, "heal" ); check( "recipe closed", not a, b )
		local it = P().stash[#P().stash]; check( "potion in stash", it.kind == "potion" and it.mats.magic_liquid_movement_faster == 1000 ); TT.it = it
		EX.move( p, { k = "stash", it = it }, { k = "item" } ) end )
	add( 20, function( p ) local ok; for _, e in ipairs( EX.carried( p ).items ) do local r = EX.read_item( e ); if r and r.mats and r.mats.magic_liquid_movement_faster then ok = true end end; check( "potion taken in hand", ok ) end )
	add( 5, function( p )
		local made = EX.hide_raid( { time = 200, descents = 2, zone = 2, levels = {} } ); log( "done: " .. table.concat( made, " / " ) )
		check( "production", EX.hide_waiting( "forge" ) and EX.hide_waiting( "scribe" ) and P().hide.mine.gold == 180, P().hide.mine.gold ); check( "a short one does not count", #EX.hide_raid( { time = 30, descents = 0, zone = 1 } ) == 0 )
	end )
	add( 60, function() local n, s = hide_n(); check( "ready badge", s:find( "collect" ) ~= nil ) end )
	shot( "wing_ready", nil, 60, function() TT.pos = { -222, 3380 } end )
	add( 5, function( p ) TT.pos = nil; for _, id in ipairs( { "forge", "scribe", "mine" } ) do local k, g = P().keys, EX.get_gold( p ); local ok, m = EX.hide_collect( p, id ); check( "collect " .. id, ok, m ) end end )
	shot( "brew", "hide_alchemy", 25, function() local h = P().hide; h.lv.alchemy = 3; h.tank = { water = 3200, blood = 2100, oil = 1500, alcohol = 700, acid = 1200, lava = 300, magic_liquid_berserk = 400, no_such_liquid = 500 } end )
	add( 5, function( p ) local a, b = EX.hide_bottle( p, "no_such_liquid" ); check( "foreign liquid without the mod", not a, b ); a, b = EX.hide_bottle( p, "blood" ); check( "spill", a, b ) end )
	if not p1 then
		shot( "scribe", "hide_scribe" ); shot( "lookout", "hide_lookout" ); shot( "mine", "hide_mine" ); shot( "anchor", "hide_anchor" )
		add( 5, function( p ) local a, b = EX.hide_reroll( p, 2 ); check( "scouting", a, b ) end )
	end
end
local function quests()
	add( 5, function( p ) P().quests, P().boons = {}, {}; P().report = nil; P().perks = {}; EX.sync_perks( p ); EX.set_gold( p, 1000 ); stock( p ) end )
	shot( "quests0", "tasks" )
	add( 5, function( p )
		local r = { time = 200, kills = 45, loot = 1200, zone = 1, depth = 1, descents = 1, cond = true, vault = true, guards = 2, bosses = 1, locked = 1, saved = 1, meteors = 1, bought = 1, graves = 0, keys = 0, levels = { { zone = 1, depth = 0, kills = 45 }, { zone = 5, depth = 1, kills = 70 } } }
		local claims, waves = 0, 0
		for _ = 1, 30 do
			EX.quest_raid( r ); waves = waves + 1
			for _, k in ipairs( { "brew", "merge", "order", "sell" } ) do EX.quest_event( k, 3 ) end
			P().hide = P().hide or {}; P().hide.lv = { alchemy = 3 }
			table.insert( P().stash, EX.new_card( "FIREBALL" ) )
			for _, q in ipairs( EX.QUESTS ) do local ok, m = EX.quest_claim( p, q.id ); if ok then claims = claims + 1; log( q.id .. ": " .. m ) end end
		end
		check( "all 20 steps passed", claims == 20, claims )
		local b = {}; for k in pairs( P().boons ) do b[#b+1] = k end; check( "six bonuses", #b == 6, table.concat( b, " " ) )
		check( "fifth slot for a perk", EX.perk_slots() == 5 ); check( "merchant price is lower", EX.lot_price( P().shop, { price = 100 } ) == 90, EX.lot_price( P().shop, { price = 100 } ) )
		local w; for _, s in ipairs( P().stash ) do if s.kind == "wand" and s.item.item_name == "Last Argument" then w = s end end
		for _, e in ipairs( EX.carried( p ).wands ) do local it = EX.read_item( e ); if it.item.item_name == "Last Argument" then w = it end end
		check( "personal wand", w ~= nil )
		local old = EX.deserialize( EX.serialize( w ) ); old.item.item_name = dofile( "mods/extraction/files/lang/ru.lua" )["Last Argument"]
		check( "wand saved by an older version keeps its name", EX.item_name( old ) == TR( "Last Argument" ), EX.item_name( old ) )
		local e = EX.make_item( old, 300, 3300 ); check( "and is renamed when taken", EX.read_item( e ).item.item_name == "Last Argument" ); EntityKill( e )
		local s = EX.serialize( P() ); check( "profile serializes", EX.deserialize( s ) ~= nil, #s )
	end )
	shot( "quests_done", "tasks" ); shot( "perks5", "perks" ); shot( "journal", "journal" ); shot( "wand", "stash" )
	shot( "wand_hand", nil, 40 )
end
if SEG == "D" then descent()
elseif SEG == "H" then hide()
elseif SEG == "Q" then quests()
elseif SEG == "W" then
	for l = 0, 3 do
		add( 5, function() TT.pos = { -200, 3380 }; P().hide = { lv = {} }; for _, id in ipairs( EX.HIDE.order ) do P().hide.lv[id] = l end end )
		add( 140, function() log( "SHOT wing" .. l ) end ); add( 90, function() end )
	end
	add( 5, function() TT.pos = { -380, 3380 } end ); add( 100, function() log( "SHOT left" ) end ); add( 90, function() end )
	add( 5, function() TT.pos = { 0, 3380 } end ); add( 100, function() log( "SHOT door" ) end ); add( 90, function() end )
	add( 5, function() local bad = 0; for x = -446, 446, 4 do if RaytracePlatforms( x, 3375, x + 4, 3375 ) or RaytracePlatforms( x, 3355, x + 4, 3355 ) then bad = bad + 1 end; if not RaytracePlatforms( x, 3380, x, 3392 ) then bad = bad + 1 end end; check( "passage between rooms is clear, floor is solid", bad == 0, bad ) end )
elseif SEG == "X" then
	add( 5, function( p ) P().unlocked, P().conds = 3, { "" }; EX.COND_CHANCE, EX.EVENT_CHANCE = 0, 0; EX.launch( p, 1 ) end )
	add( 260, function( p ) local x, y = EntityGetTransform( p ); local e = EntityLoad( "mods/extraction/files/entities/wounded.xml", x + 5, y ); EX.S( "USE", "wounded:" .. e ); EX.give( p, EX.new_card( "NUKE" ) ) end )
	add( 20, function( p ) check( "wounded picked up", EX.N( "ALLY" ) == 1 ); check( "descent", EX.descend( p ) ) end )
	add( 300, function( p )
		local n = 0; for _, e in ipairs( EntityGetAllChildren( p ) ) do if EntityHasTag( e, "ex_ally" ) then n = n + 1 end end
		check( "wounded survived the descent", EX.N( "ALLY" ) == 1 and n >= 1, n ); check( "zone 2 open: leads there", EX.N( "ZONE" ) == 2 )
		check( "no enemies of the previous level, world exists", DoesWorldExistAt( select( 1, EntityGetTransform( p ) ) - 50, select( 2, EntityGetTransform( p ) ) - 50, select( 1, EntityGetTransform( p ) ) + 50, select( 2, EntityGetTransform( p ) ) + 10 ) )
	end )
	add( 90, function( p ) TT.god = false; TT.d = P().deaths; EntityInflictDamage( p, 1000, "DAMAGE_PROJECTILE", "test", "NORMAL", 0, 0 ) end )
	add( 1, function() end )
elseif SEG == "M" then hide( true ); quests() elseif SEG == "MD" then descent() end
add( 30, function() log( "DONE" ) end )

function TT_tick()
	local p = EX.player(); if not p then return end
	if TT.god ~= false then ComponentSetValue2( dm( p ), "hp", ( ComponentGetValue2( dm( p ), "max_hp" ) ) ) end
	if SEG == "D" and TT.god == false then local x, y = EntityGetTransform( p ); for _, e in ipairs( EntityGetInRadiusWithTag( x, y, 600, "enemy" ) ) do EntityKill( e ) end end
	if TT.pos then EntityApplyTransform( p, TT.pos[1], TT.pos[2] ) end
	TT.wait = TT.wait + 1
	local s = steps[TT.step]
	if s and TT.wait >= s[1] then TT.wait = 0; TT.step = TT.step + 1; local ok, err = pcall( s[2], p ); if not ok then log( "FAIL STEP " .. ( TT.step - 1 ) .. " " .. tostring( err ) ) end end
end
if SEG == "X" and not TT.dhook then
	TT.dhook = EX.report_death
	EX.report_death = function( a, b ) TT.dhook( a, b ); local r, g = P().report, P().grave; check( "death on the second level", r.descents == 1 and not r.ok and r.zone == 2, r.descents .. " zone " .. r.zone ); check( "grave in zone 2", g and g.zone == 2 and #g.items >= 1, g and #g.items ); log( "DONE" ) end
end
