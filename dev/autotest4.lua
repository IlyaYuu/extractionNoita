-- автопилот: 1/2/3 - хранилище и условия по зонам, 4 - обвал/орда/жила, C - карман, слияние, заказы, D - смерть, M - копия сейва игрока
TT = TT or { step = 1, wait = 0 }
local function log( s ) local h = io.open( "ex_test.log", "a" ); h:write( GameGetFrameNum() .. " " .. tostring( s ) .. "\n" ); h:close() end
local h = io.open( "seg.txt" ); local SEG = h:read( "*l" ); h:close()
local steps = {}
local function add( w, f ) steps[#steps+1] = { w, f } end
local function dm( p ) return EntityGetFirstComponentIncludingDisabled( p, "DamageModelComponent" ) end
local function panel( n, w ) add( 5, function() GlobalsSetValue( "EX_PANEL", n ) end ); add( w, function() GlobalsSetValue( "EX_PANEL", "" ) end ) end
local function P() return EX.profile() end
local function nm( id ) return EX.item_name( EX.new_card( id ) ) .. "/" .. EX.spell_level( id ) end
local function hp( p ) return ComponentGetValue2( dm( p ), "hp" ) * 25 .. "/" .. ComponentGetValue2( dm( p ), "max_hp" ) * 25 end
local function st() local n = { bag = #EX.carried( EX.player() ).cards }; return "bag=" .. n.bag .. " stash=" .. #P().stash .. " gold=" .. P().gold .. " pocket=" .. ( P().pocket and EX.item_name( P().pocket ) or "-" ) end
local function orders() local r = {}; for i, o in ipairs( P().orders ) do r[#r+1] = EX.order_text( o ) .. " => " .. EX.order_reward( o ) .. ( o.done and " DONE" or "" ) end; return table.concat( r, " | " ) end
local function loose( x, y, r ) local l = {}; for _, e in ipairs( EntityGetInRadiusWithTag( x, y, r, "card_action" ) ) do if EntityGetRootEntity( e ) == e then l[#l+1] = nm( EX.read_item( e ).id ) end end; return #l, table.concat( l, "; " ) end
local function props() local r = {}; for _, e in ipairs( EntityGetWithTag( "ex_base" ) ) do local c = EntityGetFirstComponentIncludingDisabled( e, "InteractableComponent" ); if c then r[#r+1] = ComponentGetValue2( c, "name" ) .. "@" .. math.floor( ( EntityGetTransform( e ) ) ) end end; table.sort( r ); return table.concat( r, " " ) end
local function site( t ) for _, s in ipairs( EX.sites() ) do if s.t == t then return s end end end
local function cond( zone, id ) add( 5, function( p ) P().conds[zone] = id; EX.set_gold( p, 5000 ) end ) end

add( 100, function( p ) log( "START " .. SEG .. " " .. EX.state() .. " " .. st() .. " " .. props() ); log( "conds " .. table.concat( P().conds, "," ) .. " orders " .. orders() ) end )
local zi = tonumber( SEG )
if zi and zi <= 3 then
	cond( zi, ( { "dark", "hunt", "fragile" } )[zi] )
	add( 5, function( p ) P().orders[1] = { t = "vault", n = 1, gold = 100 }; P().orders[2] = { t = "cond", n = 1, spell = "BOMB" }; P().orders[3] = { t = "fast", n = 240, gold = 10 }; EX.launch( p, zi ) end )
	add( 200, function( p ) local n = {}; for _, s in ipairs( EX.sites() ) do n[s.t] = ( n[s.t] or 0 ) + 1 end; log( EX.state() .. " cond=" .. tostring( EX.cond().name ) .. " hp=" .. hp( p ) .. " exits=" .. n.exit .. " caches=" .. n.cache .. " vault=" .. tostring( n.vault ) ) end )
	add( 60, function( p ) local s = site( "vault" ); TT.pos = { s.x - 60, s.y - 10 }; TT.nohp = true end )
	add( 150, function( p )
		local s = site( "vault" )
		for _, g in ipairs( EntityGetWithTag( "ex_guard" ) ) do local x, y = EntityGetTransform( g ); log( "guard " .. EntityGetFilename( g ) .. " hp=" .. hp( g ) .. " at " .. math.floor( x - s.x ) .. "," .. math.floor( y - s.y ) .. " bar=" .. tostring( EntityGetFirstComponent( g, "HealthBarComponent" ) ~= nil ) ); EntityInflictDamage( g, 1, "DAMAGE_PROJECTILE", "t", "NORMAL", 0, 0, p ); log( "after hit " .. hp( g ) ) end
		log( "guards=" .. #EntityGetWithTag( "ex_guard" ) .. " cards before " .. loose( s.x, s.y, 160 ) )
	end )
	add( 120, function( p ) for _, g in ipairs( EntityGetWithTag( "ex_guard" ) ) do EntityInflictDamage( g, 1000, "DAMAGE_PROJECTILE", "t", "NORMAL", 0, 0, p ) end end )
	add( 130, function( p ) local s = site( "vault" ); local n, l = loose( s.x, s.y, 160 ); log( "VAULT " .. EX.G( "VAULT" ) .. " cards=" .. n .. " " .. l .. " kills=" .. EX.G( "KILLS" ) ) end )
	add( 5, function( p ) local s = site( "cache" ); TT.pos = { s.x, s.y - 10 } end )
	add( 130, function( p ) local s = site( "cache" ); local n, l = loose( s.x, s.y, 120 ); log( "CACHE cards=" .. n .. " " .. l ) end )
	add( 5, function( p ) TT.pos = nil; EX.extract( p ) end )
	add( 200, function( p ) log( EX.state() .. " cond=[" .. EX.G( "COND" ) .. "] hp=" .. hp( p ) .. " done=" .. EX.G( "ORDERS_DONE" ) .. " " .. orders() ); log( "DONE" ) end )
elseif zi == 4 then
	cond( 1, "collapse" )
	add( 5, function( p ) EX.launch( p, 1 ) end )
	add( 200, function( p ) local n = {}; for _, s in ipairs( EX.sites() ) do n[s.t] = ( n[s.t] or 0 ) + 1 end; log( EX.cond().name .. " exits=" .. n.exit .. " caches=" .. n.cache .. " vaults=" .. n.vault ); EX.extract( p ) end )
	add( 200, function( p ) P().conds[1] = "horde"; EX.launch( p, 1 ) end )
	add( 200, function( p ) EX.S( "TIME", 57 ); TT.n = #EntityGetWithTag( "enemy" ) end )
	add( 260, function( p ) log( "horde t=" .. EX.G( "TIME" ) .. " waves=" .. EX.G( "WAVES" ) .. " enemies " .. TT.n .. ">" .. #EntityGetWithTag( "enemy" ) ); EX.extract( p ) end )
	add( 200, function( p ) P().conds[1] = "rich"; P().orders[1] = { t = "loot", n = 200, gold = 100 }; P().orders[2] = { t = "kills", n = 5, gold = 100 }; EX.launch( p, 1 ) end )
	add( 200, function( p ) TT.g = P().gold; EX.set_gold( p, 101 ); EX.S( "KILLS", 4 ); EX.extract( p ) end )
	add( 200, function( p ) log( "rich +" .. P().gold - TT.g .. " " .. orders() .. " ." ) end )
	add( 5, function( p ) P().conds[1] = "hunt"; EX.launch( p, 1 ) end )
	add( 200, function( p ) EX.S( "TIME", 88 ) end )
	add( 200, function( p ) log( "hunters near=" .. #EntityGetWithTag( "necromancer_shop" ) .. " t=" .. EX.G( "TIME" ) ); log( "DONE" ) end )
elseif SEG == "C" then
	add( 5, function( p )
		local h = {}
		for i = 1, 10 do local c = {}; for _ = 1, 40 do local id, l = EX.spell_of_level( i ); c[l] = ( c[l] or 0 ) + 1; TT["x" .. i] = nm( id ) end; for l, n in pairs( c ) do h[#h+1] = i .. ">" .. l .. " " .. TT["x" .. i] end end
		log( "LEVELS " .. table.concat( h, "; " ) )
	end )
	-- карман
	add( 5, function( p ) for _, id in ipairs( { "FIREBALL", "LIGHT_BULLET", "BOMB", "TORCH", "DAMAGE" } ) do EX.give( p, EX.new_card( id ) ) end end )
	add( 5, function( p ) log( "pool=" .. #EX.spell_pool( p ) .. " " .. st() ); local c = EX.carried( p ).cards; log( "put " .. tostring( EX.pocket_put( p, c[1] ) ) .. " again " .. tostring( ( select( 2, EX.pocket_put( p, c[2] ) ) ) ) ) end )
	panel( "pocket", 120 )
	add( 5, function( p ) log( st() .. " take " .. tostring( EX.pocket_take( p ) ) ) end )
	add( 5, function( p ) log( st() ) end )
	-- слияние: 2 из сумки + 1 из сундука
	add( 5, function( p ) EX.store( p, EX.carried( p ).cards[1] ) end )
	add( 5, function( p ) local l = EX.spell_pool( p ); local s = { l[1], l[2], l[#l] }; local n = {}; for _, v in ipairs( s ) do n[#n+1] = nm( v.it.id ) end; TT.m = st(); log( "MERGE " .. table.concat( n, "+" ) .. " -> lvl " .. EX.merge_level( s ) .. " " .. table.concat( { tostring( EX.merge( p, { l[1], l[2] } ) ), tostring( ( select( 2, EX.merge( p, s ) ) ) ) }, " / " ) ) end )
	add( 5, function( p ) log( TT.m .. "  ==>  " .. st() ) end )
	add( 5, function( p ) EX.give( p, { kind = "card", id = "BOMB", uses = 3, free = true } ) end )
	add( 5, function( p ) log( "free not in pool: pool=" .. #EX.spell_pool( p ) .. " " .. st() ) end )
	-- полный сундук и полная сумка: вещь не пропадает
	add( 5, function( p ) while #P().stash < EX.stash_size() do table.insert( P().stash, EX.new_card( "FIREBALL" ) ) end; for i = 1, 16 do EX.give( p, EX.new_card( "TORCH" ) ) end end )
	add( 5, function( p ) TT.m = st(); EX.grant( p, EX.new_card( "BOMB" ) ); log( "grant full: " .. TT.m .. " > " .. st() .. " size=" .. EX.stash_size() ) end )
	panel( "merge", 120 )
	-- заказы
	add( 5, function( p ) P().orders = { { t = "bring", cat = "fire", n = 2, gold = 200 }, { t = "bring", cat = "static", n = 3, spell = "BOMB" }, { t = "vault", n = 1, gold = 350 } }; log( "fire " .. #EX.order_items( p, P().orders[1] ) .. " static " .. #EX.order_items( p, P().orders[2] ) .. " claim3 " .. tostring( ( select( 2, EX.claim_order( p, 3 ) ) ) ) ) end )
	panel( "orders", 120 )
	add( 5, function( p ) TT.m = st(); log( "claim " .. tostring( ( select( 2, EX.claim_order( p, 1 ) ) ) ) ) end )
	add( 5, function( p ) log( TT.m .. "  ==>  " .. st() .. " left=" .. #P().orders ) end )
	add( 5, function( p ) log( "replace poor " .. tostring( ( select( 2, ( function() local g = EX.get_gold( p ); EX.set_gold( p, 0 ); local a, b = EX.replace_order( p, 1 ); EX.set_gold( p, g ); return a, b end )() ) ) ) ); EX.replace_order( p, 1 ); log( "replaced " .. orders() .. " " .. st() ) end )
	for i = 1, 3 do add( 5, function( p ) P().orders = {}; P().best = i; EX.refresh_board(); log( "BOARD " .. i .. " " .. orders() .. " conds=" .. table.concat( P().conds, "," ) ) end ) end
	add( 5, function( p ) P().orders = {}; EX.stock_shop(); log( "shop " .. #P().shop ); log( "DONE" ) end )
elseif SEG == "D" then
	add( 5, function( p ) EX.give( p, EX.new_card( "FIREBALL" ) ); EX.launch( p, 1 ) end )
	add( 200, function( p ) log( "raid " .. EX.state() ); EX.S( "PANEL", "pocket" ) end )
	add( 120, function( p ) log( "panel=" .. EX.G( "PANEL" ) .. " put " .. tostring( EX.pocket_put( p, EX.carried( p ).cards[1] ) ) .. " " .. st() ); EX.S( "PANEL", "" ) end )
	add( 20, function( p ) TT.dead = 1; EntityInflictDamage( p, 1000, "DAMAGE_CURSE", "test", "NORMAL", 0, 0 ) end )
elseif SEG == "M" then
	for _, n in ipairs( { "portal", "merge", "orders", "pocket" } ) do panel( n, 120 ) end
	add( 90, function( p ) log( "props " .. props() .. " state=" .. EX.state() ) end )
	add( 5, function( p ) log( "launch " .. tostring( EX.launch( p, 1 ) ) ) end )
	add( 300, function( p ) log( EX.state() .. " cond=" .. tostring( EX.cond().name ) .. " " .. st() ); EX.extract( p ) end )
	add( 220, function( p ) log( EX.state() .. " " .. st() .. " " .. orders() ); log( "DONE" ) end )
end

function TT_tick()
	local p = EX.player()
	if TT.dead then TT.dead = TT.dead + 1; if TT.dead == 60 then log( "DEAD deaths=" .. EX.profile().deaths .. " pocket=" .. ( P().pocket and P().pocket.id or "-" ) .. " in_raid=" .. tostring( EX.profile().in_raid ) .. " bank=" .. EX.profile().gold ); log( "DONE" ) end return end
	if not p then return end
	if not TT.nohp or GameGetFrameNum() % 2 == 0 then end
	ComponentSetValue2( dm( p ), "hp", ComponentGetValue2( dm( p ), "max_hp" ) )
	if TT.pos then EntityApplyTransform( p, TT.pos[1], TT.pos[2] ) end
	TT.wait = TT.wait + 1
	local s = steps[TT.step]
	if s and TT.wait >= s[1] then
		TT.wait = 0; TT.step = TT.step + 1
		local ok, err = pcall( s[2], p ); if not ok then log( "STEP " .. ( TT.step - 1 ) .. " ERROR " .. tostring( err ) ) end
	end
end
