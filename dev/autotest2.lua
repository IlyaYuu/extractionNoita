-- автопилот для торговца и временных перков. Сегменты: P - перки, S - магазин, D - смерть с перками, M - старый сейв
TT = TT or { step = 1, wait = 0 }
local function log( s ) local h = io.open( "ex_test.log", "a" ); h:write( GameGetFrameNum() .. " " .. tostring( s ) .. "\n" ); h:close() end
local h = io.open( "seg.txt" ); local SEG = h:read( "*l" ); h:close()
local steps = {}
local function add( w, f ) steps[#steps+1] = { w, f } end
local function inv( p ) local c = EX.carried( p ); return #c.wands .. "w/" .. #c.items .. "i/" .. #c.cards .. "c" end
local function dm( p ) return EntityGetFirstComponentIncludingDisabled( p, "DamageModelComponent" ) end
local function snap( p )
	local d, cp, k = dm( p ), EntityGetFirstComponentIncludingDisabled( p, "CharacterPlatformingComponent" ), EntityGetFirstComponentIncludingDisabled( p, "KickComponent" )
	local r = { "maxhp=" .. ComponentGetValue2( d, "max_hp" ), "cap=" .. ComponentGetValue2( d, "max_hp_cap" ), "g=" .. ComponentGetValue2( cp, "pixel_gravity" ), "run=" .. ComponentGetValue2( cp, "run_velocity" ), "swim=" .. string.format( "%.3f", ComponentGetValue2( cp, "swim_idle_buoyancy_coeff" ) ), "kick=" .. string.format( "%.2f", ComponentGetMetaCustom( k, "max_force" ) ), "can_kick=" .. tostring( ComponentGetValue2( k, "can_kick" ) ) }
	for _, t in ipairs( { "projectile", "explosion", "fire", "melee" } ) do r[#r+1] = t .. "=" .. string.format( "%.3f", ComponentObjectGetValue2( d, "damage_multipliers", t ) ) end
	r[#r+1] = "kids=" .. #EntityGetAllChildren( p ) .. " comps=" .. #EntityGetAllComponents( p )
	local n = 0; for _, c in ipairs( EX.PERKS.list ) do if GameHasFlagRun( "PERK_PICKED_" .. c.id ) then n = n + 1 end end
	r[#r+1] = "flags=" .. n .. " ge_crit=" .. GameGetGameEffectCount( p, "CRITICAL_HIT_BOOST" ) .. " ge_run=" .. GameGetGameEffectCount( p, "MOVEMENT_FASTER" ) .. " halo=" .. GlobalsGetValue( "PLAYER_HALO_LEVEL", "0" )
	return table.concat( r, " " )
end
local function who( p, t )
	local f, k = {}, {}
	for _, d in ipairs( perk_list ) do if GameHasFlagRun( get_perk_picked_flag_name( d.id ) ) then f[#f+1] = d.id end end
	for _, e in ipairs( EntityGetAllChildren( p ) ) do local u = EntityGetFirstComponentIncludingDisabled( e, "UIIconComponent" ); local g = EntityGetFirstComponentIncludingDisabled( e, "GameEffectComponent" ); k[#k+1] = EntityGetName( e ) .. "|" .. ( u and ComponentGetValue2( u, "name" ) or "" ) .. "|" .. ( g and ComponentGetValue2( g, "effect" ) .. ComponentGetValue2( g, "frames" ) or "" ) end
	log( "WHO " .. t .. " flags=" .. table.concat( f, "," ) .. " kids=" .. table.concat( k, " ; " ) )
end
local function perks() local r = {}; for _, a in ipairs( EX.profile().perks ) do r[#r+1] = a.id .. ":" .. a.left end; return "[" .. table.concat( r, "," ) .. "] on=" .. EX.G( "PERKS_ON" ) end
local function panel( n, w ) add( 5, function() GlobalsSetValue( "EX_PANEL", n ) end ); add( w, function() GlobalsSetValue( "EX_PANEL", "" ) end ) end
local function round( i )
	add( 30, function( p ) log( "LAUNCH " .. i .. " " .. tostring( EX.launch( p, 1 ) ) ) end )
	add( 170, function( p ) log( "raid " .. EX.state() .. " " .. perks() .. " " .. snap( p ) ); EX.set_gold( p, 100 ); EX.extract( p ) end )
	add( 190, function( p ) log( "back " .. EX.state() .. " " .. perks() .. " gone=" .. EX.G( "GONE" ) .. " " .. snap( p ) .. " bank=" .. EX.profile().gold .. " shop=" .. #EX.profile().shop ) end )
end
local function names( l ) local r = {}; for _, s in ipairs( l ) do r[#r+1] = s.price .. " " .. EX.item_name( s.it ) .. " (продажа " .. EX.item_price( s.it ) .. ")" end; return table.concat( r, "; " ) end

add( 100, function( p ) log( "START " .. SEG .. " state=" .. EX.state() .. " inv=" .. inv( p ) .. " gold=" .. EX.get_gold( p ) .. " stash=" .. #EX.profile().stash .. " shop=" .. #EX.profile().shop .. " props=" .. #EntityGetWithTag( "ex_base" ) .. " " .. perks() ); log( snap( p ) ); TT.s0 = snap( p ) end )
if SEG == "P" then
	-- каждый перк по отдельности: наложить, снять, сравнить состояние игрока
	for _, c in ipairs( EX.PERKS.list ) do
		add( 6, function( p ) EX.profile().perks = {}; EX.sync_perks( p ); EX.set_gold( p, 5000 ); TT.a = snap( p ); local ok, e = EX.buy_perk( p, c.id ); TT.ok = tostring( ok ) .. " " .. tostring( e or "" ); TT.b0 = 5000 - EX.get_gold( p ) end )
		add( 6, function( p ) TT.b = snap( p ); EX.profile().perks = {}; EX.sync_perks( p ) end )
		add( 6, function( p ) local s = snap( p ); log( ( s == TT.a and "CLEAN " or "DIRTY " ) .. c.id .. " buy=" .. TT.ok .. " paid=" .. TT.b0 .. ( TT.b == TT.a and " NO-CHANGE" or "" ) ); if s ~= TT.a then log( "  a " .. TT.a ); log( "  c " .. s ) end end )
	end
	add( 20, function( p ) EX.set_gold( p, 5000 ); for _, i in ipairs( { "EXTRA_HP", "CRITICAL_HIT", "MOVEMENT_FASTER", "SHIELD", "STRONG_KICK" } ) do log( "buy " .. i .. " " .. table.concat( { tostring( EX.buy_perk( p, i ) ), tostring( ( select( 2, EX.perk_offer( i ) ) ) ) }, " / " ) ) end end )
	panel( "perks", 200 )
	round( 1 )
	add( 5, function( p ) EX.set_gold( p, 5000 ); log( "extend " .. tostring( EX.buy_perk( p, "SHIELD" ) ) .. " " .. perks() ) end )
	round( 2 ); round( 3 ); round( 4 )
	add( 1, function() log( "DONE" ) end )
elseif SEG == "S" then
	add( 5, function( p ) log( "SHOP " .. names( EX.profile().shop ) ) end )
	add( 5, function( p ) for _, w in ipairs( EX.carried( p ).wands ) do local it = EX.read_item( w ); log( "starter " .. it.item.item_name .. " price=" .. EX.item_price( it ) .. " free1=" .. tostring( it.cards[1] and it.cards[1].free ) ) end end )
	add( 5, function( p ) EX.store( p, EX.carried( p ).wands[1] ); EX.take( p, 1 ) end )
	add( 5, function( p ) local c = EX.carried( p ).wands; log( "after stash trip price=" .. EX.item_price( EX.read_item( c[#c] ) ) ) end )
	add( 5, function( p ) EX.set_gold( p, 10 ); log( "poor " .. tostring( ( select( 2, EX.buy( p, EX.profile().shop, 1 ) ) ) ) .. " shop=" .. #EX.profile().shop .. " inv=" .. inv( p ) ); EX.set_gold( p, 20000 ) end )
	for i = 1, 5 do add( 5, function( p ) local n, g = EX.item_name( EX.profile().shop[1].it ), EX.get_gold( p ); local ok, e = EX.buy( p, EX.profile().shop, 1 ); log( "buy " .. n .. " " .. tostring( ok ) .. " " .. tostring( e ) .. " paid=" .. g - EX.get_gold( p ) .. " inv=" .. inv( p ) .. " stash=" .. #EX.profile().stash ) end ) end
	panel( "shop", 200 )
	add( 5, function( p ) local c = EX.carried( p ); local g = EX.get_gold( p ); TT.w = EX.item_desc( EX.read_item( c.wands[3] ) ); local ok = EX.sell_carried( p, c.wands[3] ); log( "sell wand " .. tostring( ok ) .. " +" .. EX.get_gold( p ) - g .. " back=" .. #EX.profile().buyback ) end )
	add( 5, function( p ) local c = EX.carried( p ); local g = EX.get_gold( p ); log( "sell card " .. tostring( EX.sell_carried( p, c.cards[1] ) ) .. " +" .. EX.get_gold( p ) - g .. " inv=" .. inv( p ) ) end )
	add( 5, function( p ) local g, b = EX.get_gold( p ), EX.profile().buyback; local ok, e = EX.buy( p, b, 2 ); log( "buyback wand " .. tostring( ok ) .. " -" .. g - EX.get_gold( p ) .. " same=" .. tostring( ( function() local c = EX.carried( p ).wands; return EX.item_desc( EX.read_item( c[#c] ) ) == TT.w end )() ) .. " left=" .. #b ) end )
	panel( "shop", 150 )
	add( 5, function( p ) local a = names( EX.profile().shop ); EX.reroll_shop( p ); log( "REROLL changed=" .. tostring( a ~= names( EX.profile().shop ) ) .. " " .. names( EX.profile().shop ) ) end )
	for t = 2, 3 do add( 5, function( p ) EX.profile().best = t; EX.stock_shop(); log( "TIER " .. t .. " " .. names( EX.profile().shop ) ) end ) end
	-- бесконечные заклинания: заряды должны вернуться после снятия

	add( 60, function( p ) local n = 0; for _, e in ipairs( EntityGetWithTag( "wand" ) ) do if EntityGetRootEntity( e ) == e then n = n + 1 end end; log( "stray wands=" .. n ) end )
	add( 60, function() log( "DONE" ) end )
elseif SEG == "Q" then -- выход из игры с перками и продолжение
	local ids = { "WAND_RADAR", "CRITICAL_HIT", "TELEKINESIS", "LOWER_SPREAD" }
	if #EX.profile().perks == 0 then
		add( 5, function( p ) EX.set_gold( p, 5000 ); for _, i in ipairs( ids ) do EX.buy_perk( p, i ) end end )
		add( 30, function( p ) log( "WITH " .. perks() .. " " .. snap( p ) ); log( "QUITME" ) end )
	else
		add( 5, function( p ) log( "CONTINUED " .. perks() .. " " .. snap( p ) ); EX.profile().perks = {}; EX.sync_perks( p ) end )
		add( 10, function( p ) log( "REMOVED " .. perks() .. " " .. snap( p ) ); log( "DONE" ) end )
	end
elseif SEG == "D" then
	add( 5, function( p ) EX.set_gold( p, 3000 ); EX.buy_perk( p, "CRITICAL_HIT" ); EX.buy_perk( p, "EXTRA_HP" ); log( "bought " .. perks() ); EX.launch( p, 1 ) end )
	add( 200, function( p ) log( "raid " .. EX.state() .. " in_raid=" .. tostring( EX.profile().in_raid ) .. " " .. snap( p ) ); TT.dead = 1; EntityInflictDamage( p, 1000, "DAMAGE_CURSE", "test", "NORMAL", 0, 0 ) end )
elseif SEG == "M" then
	for _, w in ipairs( { 1, 60, 200 } ) do add( w, function( p ) who( p, "w" .. w ) end ) end
	for _, n in ipairs( { "shop", "perks", "stash", "upgrade" } ) do panel( n, 130 ) end
	add( 5, function( p ) log( "SHOP " .. names( EX.profile().shop ) ); EX.set_gold( p, 5000 ); log( "buy " .. tostring( EX.buy_perk( p, "SHIELD" ) ) .. " " .. perks() ) end )
	add( 5, function( p ) who( p, "after buy" ) end )
	for _, id in ipairs( { "CRITICAL_HIT", "EXTRA_HP", "STRONG_KICK" } ) do add( 5, function( p ) EX.set_gold( p, 5000 ); log( "buy " .. id .. " " .. tostring( EX.buy_perk( p, id ) ) ) end ) end
	add( 5, function( p ) who( p, "4 perks" ); log( snap( p ) ) end )
	add( 20, function( p ) if EX.state() == "base" then log( "launch " .. tostring( EX.launch( p, 1 ) ) ) end end )
	add( 200, function( p ) log( EX.state() .. " " .. perks() .. " " .. snap( p ) ); who( p, "raid" ); EX.extract( p ) end )
	add( 200, function( p ) log( EX.state() .. " " .. perks() .. " " .. snap( p ) ); EX.profile().perks = {}; EX.sync_perks( p ); end )
	add( 10, function( p ) who( p, "all removed" ); log( snap( p ) ); log( "DONE" ) end )
end

function TT_tick()
	local p = EX.player()
	if TT.dead then TT.dead = TT.dead + 1; if TT.dead == 60 then log( "DEAD deaths=" .. EX.profile().deaths .. " " .. perks() .. " in_raid=" .. tostring( EX.profile().in_raid ) .. " bank=" .. EX.profile().gold ); log( "DONE" ) end return end
	if not p then return end
	ComponentSetValue2( dm( p ), "hp", ComponentGetValue2( dm( p ), "max_hp" ) )
	TT.wait = TT.wait + 1
	local s = steps[TT.step]
	if s and TT.wait >= s[1] then
		TT.wait = 0; TT.step = TT.step + 1
		local ok, err = pcall( s[2], p ); if not ok then log( "STEP " .. ( TT.step - 1 ) .. " ERROR " .. tostring( err ) ) end
	end
end
