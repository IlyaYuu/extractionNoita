-- автопилот: 1/2 - Лаборатория и Храм, B - босс, K - ключи и события, G - могила и страховка, D - настоящая смерть, C - база, M - копия сейва игрока
TT = TT or { step = 1, wait = 0 }
local function log( s ) local h = io.open( "ex_test.log", "a" ); h:write( GameGetFrameNum() .. " " .. tostring( s ) .. "\n" ); h:close() end
local h = io.open( "seg.txt" ); local SEG = h:read( "*l" ); h:close()
local steps = {}
local function add( w, f ) steps[#steps+1] = { w, f } end
local function dm( e ) return EntityGetFirstComponentIncludingDisabled( e, "DamageModelComponent" ) end
local function panel( n, w ) add( 5, function() GlobalsSetValue( "EX_PANEL", n ) end ); add( w, function() GlobalsSetValue( "EX_PANEL", "" ) end ) end
local function P() return EX.profile() end
local function count( t ) local n = 0; for _ in pairs( t or {} ) do n = n + 1 end; return n end
local function names( l ) local r = {}; for _, it in ipairs( l ) do r[#r+1] = EX.item_name( it ) .. ( it.ins and "!" or "" ) end; return table.concat( r, "; " ) end
local function carried( p ) local c, r = EX.carried( p ), {}; for _, l in ipairs( { c.wands, c.items, c.cards } ) do for _, e in ipairs( l ) do r[#r+1] = EX.read_item( e ) or { kind = "?", name = "?" } end end; return names( r ) end
local function full( p ) local c, s = EX.carried( p ), P(); return string.format( "%s hands=%dw/%di/%dc stash=%d gold=%d/%d unlocked=%d depth=%d/%d keys=%d+%s bp=%d seen=%d prizes=%d grave=%s insured=%s", EX.state(), #c.wands, #c.items, #c.cards, #s.stash, s.gold, EX.get_gold( p ), s.unlocked, s.depth, s.depth_max, s.keys, EX.G( "KEYS", "0" ), #s.blueprints, count( s.seen ), s.prizes, s.grave and ( s.grave.zone .. ":" .. #s.grave.items ) or "-", s.insured and #s.insured or "-" ) end
local function ground( x, y, r ) local l = {}; for _, e in ipairs( EntityGetInRadius( x, y, r ) ) do if EntityGetRootEntity( e ) == e and EntityGetFirstComponentIncludingDisabled( e, "ItemComponent" ) then local it = EX.read_item( e ); l[#l+1] = it and it.kind ~= "item" and EX.item_name( it ) or ( EntityGetFilename( e ):match( "[^/]+$" ) or "?" ) end end; return #l .. ": " .. table.concat( l, "; " ) end
local function site( t ) for _, s in ipairs( EX.sites() ) do if s.t == t then return s end end end
local function list() local r = {}; for _, s in ipairs( EX.sites() ) do r[#r+1] = s.t .. ( s.done and "+" or "" ) .. "@" .. s.x .. "," .. s.y end; return table.concat( r, " " ) end
local function go( t, w ) add( 5, function() local s = site( t ); if s then TT.pos = { s.x - 40, s.y - 14 } else log( "нет точки " .. t ) end end ); add( w or 150, function() end ) end
local function use( tag ) add( 5, function( p ) local x, y = EntityGetTransform( p ); for _, e in ipairs( EntityGetInRadiusWithTag( x, y, 300, "ex_raid_prop" ) ) do local c = EntityGetFirstComponentIncludingDisabled( e, "InteractableComponent" ); if c and ComponentGetValue2( c, "name" ) == tag then EX.S( "USE", tag .. ":" .. e ) return end end; log( "нет реквизита " .. tag ) end ) end
local function kill_guard() for _, e in ipairs( EntityGetWithTag( "ex_guard" ) ) do local d = dm( e ); log( "guard " .. EntityGetFilename( e ):match( "[^/]+$" ) .. " hp=" .. ComponentGetValue2( d, "hp" ) .. " proj=" .. ComponentObjectGetValue2( d, "damage_multipliers", "projectile" ) ); EntityInflictDamage( e, ComponentGetValue2( d, "hp" ) / ComponentObjectGetValue2( d, "damage_multipliers", "projectile" ) * 1.05, "DAMAGE_PROJECTILE", "t", "NORMAL", 0, 0, EX.player() ) end end
local function launch( zone, ev, depth ) add( 30, function( p )
	P().conds = {}; P().unlocked, P().depth_max, P().depth = 6, depth or 0, depth or 0
	EX.set_gold( p, 9000 ); EX.EVENT_CHANCE, EX.KEYS.site_chance = 100, 100; if ev then EX.EVENTS.list = { ev } end
	log( "launch " .. zone .. " " .. tostring( EX.launch( p, zone ) ) .. " " .. list() ) end ); add( 200, function( p ) TT.pos = nil; log( full( p ) ) end ) end
local function out() add( 5, function( p ) TT.pos = nil; EX.extract( p ) end ); add( 220, function( p ) log( "HOME " .. full( p ) .. " news=" .. EX.G( "NEWS" ) .. " loot=" .. EX.G( "LOOT" ) ) end ) end
local function fill_bag( p ) for _, id in ipairs( { "BOMB", "DAMAGE", "FIREBALL", "TORCH" } ) do EX.give( p, EX.new_card( id ) ) end end

add( 100, function( p ) log( "START " .. SEG .. " " .. full( p ) ) end )
if SEG == "1" or SEG == "2" then
	local zone, ev = SEG == "1" and 4 or 5, SEG == "1" and "trader" or "wounded"
	launch( zone, ev, SEG == "2" and 2 or 0 )
	add( 5, function() P().unlocked = zone; end )
	add( 60, function( p ) local x, y = EntityGetTransform( p ); local n = {}; for _, e in ipairs( EntityGetInRadiusWithTag( x, y, 700, "enemy" ) ) do n[#n+1] = EntityGetFilename( e ):match( "[^/]+$" ) .. "=" .. ComponentGetValue2( dm( e ), "hp" ) end; log( "enemies " .. table.concat( n, " " ) ) end )
	go( "vault", 200 ); add( 5, kill_guard )
	add( 120, function( p ) local s = site( "vault" ); log( "VAULT " .. EX.G( "VAULT" ) .. " " .. ground( s.x, s.y, 130 ) .. " keys=" .. EX.G( "KEYS" ) ) end )
	go( "cache", 120 ); add( 5, function() local s = site( "cache" ); log( "cache " .. ground( s.x, s.y, 130 ) ) end )
	add( 5, function() for _, e in ipairs( EX.ZONES[zone].enemies ) do local s = site( "cache" ); local q = EntityLoad( e, s.x + 60, s.y - 30 ); log( e:match( "[^/]+$" ) .. " " .. tostring( q ~= 0 and dm( q ) ~= nil ) ) end end )
	add( 90, function() end )
	out()
elseif SEG == "B" then
	add( 5, function( p ) P().unlocked = 5; EX.set_gold( p, 9000 ); log( "закрыто: " .. tostring( select( 2, EX.launch( p, 6 ) ) ) ) end )
	panel( "portal", 60 )
	launch( 6 )
	add( 90, function() end )
	add( 5, function() local a = EX.ZONES[6].arena; TT.pos = { a.x + 430, a.y + 200 } end )
	add( 500, function() end )
	add( 5, function() TT.pos = { EX.ZONES[6].arena.x + 180, EX.ZONES[6].arena.y + 260 } end )
	add( 400, kill_guard )
	add( 30, function() for _, e in ipairs( EntityGetWithTag( "ex_guard" ) ) do ComponentSetValue2( dm( e ), "hp", -1 ); log( "boss " .. EntityGetFilename( e ) ) end end )
	add( 600, function() log( "BOSS=" .. EX.G( "BOSS" ) .. " живых=" .. #EntityGetWithTag( "ex_guard" ) .. " flags=" .. tostring( HasFlagPersistent( "miniboss_limbs" ) ) .. "/" .. tostring( HasFlagPersistent( "card_unlocked_pyramid" ) ) ); local a = EX.ZONES[6].arena; log( "reward " .. ground( a.x + a.w / 2, a.y + 348, 120 ) ); TT.pos = { a.x + 512, a.y + 346 } end )
	add( 120, function() log( list() ) end )
	go( "exit", 200 ); add( 5, function() log( "progress=" .. EX.G( "PROGRESS" ) ) end )
	out(); panel( "portal", 100 )
elseif SEG == "K" then
	launch( 1, "trader" )
	add( 5, function( p ) EX.set_gold( p, 1000 ); local x, y = EntityGetTransform( p ); EX.drop_key( x + 100, y ) end )
	add( 80, function( p ) log( "ключ подобран: " .. EX.G( "KEYS" ) ) end )
	go( "locked", 260 ); use( "locked" ); add( 60, function() local s = site( "locked" ); log( "LOCKED " .. EX.G( "LOCKED" ) .. " keys=" .. EX.G( "KEYS" ) .. " " .. ground( s.x, s.y, 130 ) ) end )
	go( "trader", 150 ); use( "merchant" ); add( 100, function() end ); add( 120, function( p ) log( "goods " .. #EX.goods() .. " panel=" .. EX.G( "PANEL" ) ); for i = #EX.goods(), 1, -1 do local g = EX.goods()[i]; log( EX.goods_name( g ) .. " " .. g.price .. " " .. tostring( EX.buy_goods( p, i ) ) .. " gold=" .. EX.get_gold( p ) ) end end )
	add( 60, function( p ) EX.S( "PANEL", "" ); log( full( p ) ) end )
	out()
	launch( 2, "wounded" ); go( "wounded", 150 ); use( "wounded" )
	add( 100, function( p ) log( "ally=" .. EX.G( "ALLY" ) .. " slow=" .. GameGetGameEffectCount( p, "MOVEMENT_SLOWER" ) .. " " .. list() ) end )
	out(); add( 60, function( p ) log( "slow after=" .. GameGetGameEffectCount( p, "MOVEMENT_SLOWER" ) .. " saved=" .. tostring( P().stats.saved ) ) end )
	launch( 3, "meteor" ); add( 5, function() EX.S( "METEOR_AT", EX.N( "TIME" ) + 2 ); local s = site( "meteor" ); TT.pos = { s.x - 60, s.y - 14 } end )
	add( 420, function() local s = site( "meteor" ); log( "METEOR done=" .. tostring( s.done ) .. " " .. ground( s.x, s.y, 130 ) ) end )
	out()
elseif SEG == "G" then
	add( 5, function( p ) EX.set_gold( p, 5000 ); fill_bag( p ); P().stash[1] = nil
		local w = EX.make_item( EX.read_item( EX.carried( p ).wands[1] ), 0, 0 ); EntityKill( w )
		local e = EntityLoad( "data/entities/items/wand_level_04.xml", 256, 3370 ); GamePickUpInventoryItem( p, e, false ) end )
	add( 30, function( p ) for _, w in ipairs( EX.carried( p ).wands ) do if EX.item_value( EX.read_item( w ) ) > 0 then local pr = EX.insure_price( w ); log( "insure " .. pr .. " of " .. EX.item_value( EX.read_item( w ) ) .. " " .. tostring( select( 2, EX.insure( p, w ) ) ) .. " again=" .. tostring( EX.insure( p, w ) ) ) end end; log( carried( p ) ) end )
	panel( "bench", 90 )
	add( 5, function( p ) for i, w in ipairs( EX.carried( p ).wands ) do if EX.item_value( EX.read_item( w ) ) > 0 and not EX.is_insured( w ) then log( "без страховки" ) end; if EX.is_insured( w ) then EX.store( p, w ); for n, it in ipairs( P().stash ) do if it.ins then EX.take( p, n ) end end end end; log( "через сундук: " .. carried( p ) ) end )
	add( 30, function() end )
	add( 5, function( p ) GamePickUpInventoryItem( p, EntityLoad( "data/entities/items/wand_level_03.xml", 256, 3370 ), false ) end ) -- этот не застрахован, должен лечь в могилу
	launch( 1, "meteor" )
	add( 60, function( p ) TT.before = carried( p ); log( TT.before ); log( "смерть: " .. EX.on_death( p ) ); log( "grave " .. names( P().grave.items ) ); log( "stash " .. names( P().stash ) )
		local c = EX.carried( p ); for _, l in ipairs( { c.wands, c.items, c.cards } ) do for _, e in ipairs( l ) do GameKillInventoryItem( p, e ) end end end )
	out()
	panel( "portal", 60 )
	launch( 1, "meteor" ); go( "grave", 200 )
	add( 5, function( p ) local s = site( "grave" ); log( "GRAVE " .. ground( s.x, s.y, 220 ) .. " | " .. full( p ) ) end )
	add( 60, function( p ) local s = site( "grave" ); log( "через секунду " .. ground( s.x, s.y, 220 ) ); for _, e in ipairs( EntityGetWithTag( "wand" ) ) do if EntityGetRootEntity( e ) == e then GamePickUpInventoryItem( p, e, false ) end end end )
	add( 60, function( p ) log( "поднято " .. carried( p ) ) end ); out()
elseif SEG == "D" then
	add( 5, function( p ) EX.set_gold( p, 5000 ); fill_bag( p ) end ); launch( 1, "trader" )
	add( 60, function( p ) TT.nohp = true; log( "умираем: " .. carried( p ) ); local x, y = EntityGetTransform( p ); EntityInflictDamage( p, 500, "DAMAGE_MELEE", "t", "NORMAL", 0, 0 ) end )
elseif SEG == "C" then
	add( 5, function( p ) EX.set_gold( p, 5000 ); fill_bag( p ); for _, id in ipairs( { "LIGHT_BULLET", "BOMB", "SPEED", "HEAVY_BULLET", "HOMING", "CHAINSAW" } ) do table.insert( P().stash, EX.new_card( id ) ) end
		GamePickUpInventoryItem( p, EntityLoad( "data/entities/items/wand_unshuffle_05.xml", 256, 3370 ), false ) end )
	add( 30, function( p ) local w; for _, e in ipairs( EX.carried( p ).wands ) do if EX.item_value( EX.read_item( e ) ) > 0 then w = e end end; TT.w = w; log( "wand " .. EX.item_desc( EX.read_item( w ) ):gsub( "\n", " | " ) .. " save=" .. tostring( select( 2, EX.save_blueprint( w ) ) ) )
		table.insert( P().blueprints, { "SPEED", "HEAVY_BULLET", "BOMB", "DAMAGE", "NOLLA" } ); log( "before " .. full( p ) ); log( "build " .. tostring( select( 2, EX.build_blueprint( p, w, P().blueprints[2] ) ) ) ) end )
	add( 30, function( p ) log( "after " .. full( p ) .. " | " .. EX.item_desc( EX.read_item( TT.w ) ):gsub( "\n", " | " ) ); log( "stash " .. names( P().stash ) ); log( "bag " .. carried( p ) ); log( "back " .. tostring( select( 2, EX.build_blueprint( p, TT.w, P().blueprints[1] ) ) ) ) end )
	add( 30, function( p ) log( "after " .. full( p ) .. " | " .. EX.item_desc( EX.read_item( TT.w ) ):gsub( "\n", " | " ) ) end )
	add( 5, function() TT.tab_b = 2 end ); panel( "bench", 90 ); add( 5, function() TT.tab_b = nil end )
	add( 5, function( p ) for _, id in ipairs( EX.all_spells() ) do if #id % 2 == 0 then P().seen[id] = true end end; local n, l = EX.collection(); log( "collection " .. n .. "/" .. #l .. " всего " .. #EX.all_spells() ); for _ = 1, 10 do log( tostring( select( 2, EX.claim_prize( p ) ) ) ) end; P().prizes = 3; P().stats = { kills = 312, guards = 7, loot = 940, fastest = 187, saved = 2 }; P().depth_max = 3; P().depth = 2; P().keys = 4; P().unlocked = 6; P().grave = { zone = 2, items = { 1, 2, 3 } }; EX.save() end )
	add( 5, function() TT.tab_o = 2 end ); add( 5, function() TT.t0 = GameGetRealWorldTimeSinceStarted(); TT.f0 = GameGetFrameNum() end ); panel( "orders", 90 ); add( 1, function() log( "журнал: кадров в секунду " .. ( GameGetFrameNum() - TT.f0 ) / ( GameGetRealWorldTimeSinceStarted() - TT.t0 ) ) end ); add( 5, function() TT.tab_o = nil end )
	panel( "orders", 60 ); panel( "portal", 90 )
	add( 5, function( p ) log( "до сброса " .. full( p ) ); P().grave = nil; EX.start_over( p ) end ); add( 90, function( p ) log( "сброс " .. full( p ) ) ; EX.restore_previous( p ) end ); add( 60, function( p ) log( "возврат " .. full( p ) ) end )
elseif SEG == "V" or SEG == "W" or SEG == "X" then
	for _, z in ipairs( SEG == "V" and { 2, 3 } or { 3, 2 } ) do launch( z, "trader" ); add( 5, function() local s = site( "vault" ); TT.watch, TT.peak = 0, 0; TT.pos = { s.x - 330, s.y - 14 } end ); add( 120, function() log( string.format( "подход: пик %.0f, всего %.0f", TT.peak * 25, TT.watch * 25 ) ) end ); go( "vault", 90 ); add( 1, function() log( string.format( "до удара: пик %.0f, всего %.0f", TT.peak * 25, TT.watch * 25 ) ) end ); add( 5, function() TT.watch, TT.peak = 0, 0; kill_guard() end ); add( 200, function() log( string.format( "ЗОНА %d: пик за кадр %.0f, всего %.0f", z, TT.peak * 25, TT.watch * 25 ) ); TT.watch = nil end ); out() end
elseif SEG == "M" then
	for _, n in ipairs( { "portal", "bench", "orders", "stash", "merge", "upgrade", "shop", "perks" } ) do panel( n, 50 ); add( 3, function( p ) log( n .. " gold=" .. EX.get_gold( p ) .. "/" .. P().gold ) end ) end
	add( 5, function( p ) log( "conds " .. #( P().conds or {} ) .. " " .. tostring( EX.launch( p, 1 ) ) .. " " .. list() ) end )
	add( 220, function( p ) log( full( p ) ) end ); go( "vault", 150 ); add( 5, function() TT.watch = 0; kill_guard() end ); add( 100, function() end ); out(); panel( "portal", 60 )
end
add( 30, function() log( "DONE" ) end )

function TT_tick()
	local p = EX.player()
	if TT.nohp then TT.dead = ( TT.dead or 0 ) + 1; if TT.dead == 90 then log( "после смерти: deaths=" .. P().deaths .. " in_raid=" .. tostring( P().in_raid ) .. " grave=" .. ( P().grave and P().grave.zone .. ": " .. names( P().grave.items ) or "-" ) ); log( "DONE" ) end return end
	if not p then return end
	if TT.watch then local lost = ComponentGetValue2( dm( p ), "max_hp" ) - ComponentGetValue2( dm( p ), "hp" ); if lost > 0.001 then TT.watch = TT.watch + lost; TT.peak = math.max( TT.peak or 0, lost ) end end
	ComponentSetValue2( dm( p ), "hp", ComponentGetValue2( dm( p ), "max_hp" ) )
	if TT.pos then EntityApplyTransform( p, TT.pos[1], TT.pos[2] ) end
	TT.wait = TT.wait + 1
	local s = steps[TT.step]
	if s and TT.wait >= s[1] then
		TT.wait = 0; TT.step = TT.step + 1
		local ok, err = pcall( s[2], p ); if not ok then log( "STEP " .. ( TT.step - 1 ) .. " ERROR " .. tostring( err ) ) end
	end
end
