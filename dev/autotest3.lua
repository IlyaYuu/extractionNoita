-- автопилот баланса. Сегменты: 1/2/3 - облёт зоны и подсчёт лута, B - верстак и магазин, M - копия сейва игрока
TT = TT or { step = 1, wait = 0 }
local function log( s ) local h = io.open( "ex_test.log", "a" ); h:write( GameGetFrameNum() .. " " .. tostring( s ) .. "\n" ); h:close() end
local h = io.open( "seg.txt" ); local SEG = h:read( "*l" ); h:close()
local steps = {}
local function add( w, f ) steps[#steps+1] = { w, f } end
local function dm( p ) return EntityGetFirstComponentIncludingDisabled( p, "DamageModelComponent" ) end
local function perks() return #EX.profile().perks end
local function panel( n, w ) add( 5, function() GlobalsSetValue( "EX_PANEL", n ) end ); add( w, function() GlobalsSetValue( "EX_PANEL", "" ) end ) end
local function names( l ) local r = {}; for _, s in ipairs( l ) do r[#r+1] = s.price .. " " .. EX.item_name( s.it ) end; return table.concat( r, "; " ) end
local function prof() local p = EX.profile(); return string.format( "gold=%d raids=%d ok=%d deaths=%d best=%d hp=%d slots=%d stash=%d/%d", p.gold, p.raids, p.extracted, p.deaths, p.best, p.hp, p.slots, #p.stash, EX.stash_size() ) end

add( 100, function( p ) log( "START " .. SEG .. " " .. EX.state() .. " " .. prof() .. " shop=" .. #EX.profile().shop .. " props=" .. #EntityGetWithTag( "ex_base" ) ) end )
if tonumber( SEG ) then
	local z = EX.ZONES[tonumber( SEG )]
	local conv, wands, caches, seen, cards, value, hist, kills = 0, 0, 0, {}, 0, 0, {}, 0
	local kept, unconverted = nil, {}
	local ds, dw, dc = EX.drop_spells, EX.drop_wand, EX.drop_cache
	EX.drop_spells = function( ... ) conv = conv + 1; return ds( ... ) end
	EX.drop_wand = function( ... ) wands = wands + 1; return dw( ... ) end
	EX.drop_cache = function( ... ) caches = caches + 1; return dc( ... ) end
	add( 5, function( p ) EX.set_gold( p, 5000 ); log( "launch " .. tostring( EX.launch( p, tonumber( SEG ) ) ) ) end )
	add( 200, function( p )
		log( EX.state() )
		-- свой выброшенный посох не должен рассыпаться
		local w = EX.carried( p ).wands[2]; local x, y = EntityGetTransform( p )
		EntityRemoveFromParent( w ); EntityApplyTransform( w, x, y - 10 ); EntitySetComponentsWithTagEnabled( w, "enabled_in_world", true ); kept = w
	end )
	add( 40, function( p ) log( "own dropped wand alive=" .. tostring( EntityGetIsAlive( kept ) ) .. " root=" .. tostring( EntityGetRootEntity( kept ) == kept ) ) end )
	local x0, y0, x1, y1 = EX.zone_rect( z )
	local dir = 1
	for y = y0 + 150, y1 - 100, 280 do
		for i = 0, 7 do
			local x = dir > 0 and x0 + 200 + i * 380 or x1 - 200 - i * 380
			add( 1, function( p ) TT.pos = { x, y } end )
			add( 30, function( p )
				for _, e in ipairs( EntityGetInRadiusWithTag( x, y, 350, "enemy" ) ) do
					if EntityGetRootEntity( e ) == e then kills = kills + 1; EntityInflictDamage( e, 1000, "DAMAGE_CURSE", "t", "NORMAL", 0, 0, p ) end
				end
			end )
			add( 14, function( p )
				for _, e in ipairs( EntityGetWithTag( "card_action" ) ) do
					if EntityGetRootEntity( e ) == e and not seen[e] then
						seen[e] = true; cards = cards + 1
						local it = EX.read_item( e )
						if it then value = value + EX.item_value( it ); local n = EX.item_name( it ); hist[n] = ( hist[n] or 0 ) + 1 end
					end
				end
				for _, e in ipairs( EntityGetWithTag( "wand" ) ) do if EntityGetRootEntity( e ) == e and e ~= kept then unconverted[e] = EntityGetFilename( e ) end end
			end )
		end
		dir = -dir
	end
	add( 5, function( p )
		TT.pos = nil
		local l, u = {}, {}
		for n, c in pairs( hist ) do l[#l+1] = n .. ( c > 1 and "x" .. c or "" ) end
		for _, n in pairs( unconverted ) do u[#u+1] = n end
		log( string.format( "ZONE %s calls=%d wands=%d caches=%d cards=%d value=%d sell=%d kills=%d time=%s", z.id, conv, wands, caches, cards, value, value * EX.SELL_FACTOR, kills, EX.G( "TIME" ) ) )
		log( "wands in world: " .. table.concat( u, ", " ) ); log( table.concat( l, ", " ) )
		EX.extract( p )
	end )
	add( 200, function( p ) log( EX.state() .. " " .. prof() .. " SHOP " .. names( EX.profile().shop ) ); log( "DONE" ) end )
elseif SEG == "B" then
	local function st( e ) return EX.item_desc( EX.read_item( e ) ):gsub( "\n", " | " ) .. " slots=" .. EX.read_item( e ).gun.deck_capacity .. " value=" .. EX.item_price( EX.read_item( e ) ) end
	add( 5, function( p ) log( "SHOP " .. names( EX.profile().shop ) ); local w = EX.carried( p ).wands[1]; EX.set_gold( p, 0 ); log( "poor " .. tostring( ( select( 2, EX.bench_upgrade( p, w, EX.BENCH[1] ) ) ) ) .. " " .. st( w ) ); EX.set_gold( p, 100000 ) end )
	for _, u in ipairs( EX.BENCH ) do add( 5, function( p )
		local w, g, l, n = EX.carried( p ).wands[1], EX.get_gold( p ), {}, 0
		while n < 40 do local pr, lb = EX.bench_offer( w, u ); if not pr then l[#l+1] = lb; break end; if n < 8 then l[#l+1] = pr .. " " .. lb end; EX.bench_upgrade( p, w, u ); n = n + 1 end
		log( "BENCH " .. u.id .. " n=" .. n .. " total=" .. g - EX.get_gold( p ) .. " : " .. table.concat( l, "; " ) )
	end ) end
	add( 5, function( p ) local w = EX.carried( p ).wands[1]; log( "max " .. st( w ) ); EX.store( p, w ) end )
	add( 5, function( p ) local ok, e = EX.take( p, #EX.profile().stash ); local c = EX.carried( p ).wands; log( "back " .. tostring( ok ) .. " " .. st( c[#c] ) ) end )
	-- посох торговца: испортить порядок и починить
	add( 5, function( p ) EX.profile().shop[1].it.gun.shuffle_deck_when_empty = true; EX.buy( p, EX.profile().shop, 1 ) end )
	add( 5, function( p ) local c = EX.carried( p ).wands; local w = c[#c]; log( "shop wand " .. st( w ) ); log( "order " .. tostring( EX.bench_offer( w, EX.BENCH[6] ) ) .. " " .. tostring( EX.bench_upgrade( p, w, EX.BENCH[6] ) ) .. " " .. st( w ) ) end )
	add( 5, function( p ) for _, id in ipairs( { "BOMB", "LIGHT_BULLET", "HOMING", "ADD_TRIGGER", "LIGHT_BULLET", "DAMAGE" } ) do EX.give( p, { kind = "card", id = id, uses = -1 } ) end end )
	panel( "bench", 200 ); panel( "stash", 150 )
	add( 5, function( p ) log( "store all " .. tostring( EX.store_cards( p ) ) .. " bag=" .. #EX.carried( p ).cards ); local r = {}; for _, it in ipairs( EX.profile().stash ) do r[#r+1] = EX.item_name( it ) end; log( table.concat( r, "; " ) ) end )
	panel( "stash", 150 )
	for t = 1, 3 do add( 5, function( p ) EX.profile().best = t; EX.stock_shop(); log( "TIER " .. t .. " " .. names( EX.profile().shop ) ) end ) end
	panel( "shop", 150 )
	add( 60, function( p ) local n = 0; for _, e in ipairs( EntityGetWithTag( "wand" ) ) do if EntityGetRootEntity( e ) == e then n = n + 1 end end; log( "stray wands=" .. n ); log( "DONE" ) end )
elseif SEG == "C" then
	local site, before
	local function loose( x, y, r ) local n, l = 0, {}; for _, e in ipairs( EntityGetInRadiusWithTag( x, y, r, "card_action" ) ) do if EntityGetRootEntity( e ) == e then n = n + 1; local cx, cy = EntityGetTransform( e ); l[#l+1] = string.format( "%s(%d,%d)", EX.item_name( EX.read_item( e ) ), cx - x, cy - y ) end end; return n, table.concat( l, "; " ) end
	add( 5, function( p ) log( "launch " .. tostring( EX.launch( p, 1 ) ) ) end )
	add( 200, function( p ) for _, s in ipairs( EX.sites() ) do if s.t == "cache" then site = s end end; TT.pos = { site.x, site.y - 10 } end )
	add( 150, function( p ) local n, l = loose( site.x, site.y, 150 ); log( "cache cards=" .. n .. " " .. l ) end )
	add( 240, function( p ) log( "still " .. loose( site.x, site.y, 150 ) ); before = loose( site.x, site.y, 300 ); for i = 1, 100 do EntityLoad( "data/entities/animals/zombie_weak.xml", site.x + ( i % 20 - 10 ) * 6, site.y - 20 ) end end )
	add( 45, function( p ) local k = 0; for _, e in ipairs( EntityGetInRadiusWithTag( site.x, site.y, 300, "enemy" ) ) do if EntityGetRootEntity( e ) == e then k = k + 1; EntityInflictDamage( e, 1000, "DAMAGE_CURSE", "t", "NORMAL", 0, 0, p ) end end; log( "killed " .. k ) end )
	add( 60, function( p ) log( "enemy drops=" .. loose( site.x, site.y, 300 ) - before ); log( "DONE" ) end )
elseif SEG == "M" then
	for _, n in ipairs( { "bench", "stash", "shop" } ) do panel( n, 150 ) end
	add( 5, function( p ) if EX.state() == "base" then log( "launch " .. tostring( EX.launch( p, 1 ) ) ) end end )
	add( 400, function( p ) log( EX.state() .. " " .. prof() ); if EX.state() == "raid" then EX.extract( p ) end end )
	add( 220, function( p ) log( EX.state() .. " " .. prof() .. " SHOP " .. names( EX.profile().shop ) ); log( "DONE" ) end )
end

function TT_tick()
	local p = EX.player()
	if TT.dead then TT.dead = TT.dead + 1; if TT.dead == 60 then log( "DEAD deaths=" .. EX.profile().deaths .. " " .. perks() .. " in_raid=" .. tostring( EX.profile().in_raid ) .. " bank=" .. EX.profile().gold ); log( "DONE" ) end return end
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
