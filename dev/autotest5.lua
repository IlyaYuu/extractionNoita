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
-- сброс и возврат прогресса: R - новая игра, M - копия сейва игрока
local function full( p ) local c = EX.carried( p ); local pr = P(); return string.format( "hands=%dw/%di/%dc stash=%d gold=%d/%d hp=%s lv=%d/%d perks=%d on=[%s] orders=%d shop=%d raids=%d best=%d pocket=%s prev=%s", #c.wands, #c.items, #c.cards, #pr.stash, pr.gold, EX.get_gold( p ), hp( p ), pr.hp, pr.slots, #pr.perks, EX.G( "PERKS_ON" ), #pr.orders, #pr.shop, pr.raids, pr.best, pr.pocket and pr.pocket.id or "-", tostring( EX.has_previous() ) ) end
local function hand( p ) local r = {}; for _, w in ipairs( EX.carried( p ).wands ) do local it = EX.read_item( w ); r[#r+1] = tostring( it.item.item_name ) .. " " .. EX.item_name( it ) .. " free=" .. tostring( it.cards[1] and it.cards[1].free ) .. " price=" .. EX.item_price( it ) end; return table.concat( r, "; " ) end
add( 100, function( p ) log( "START " .. SEG .. " " .. full( p ) ) end )
if SEG == "R" then add( 5, function( p )
	P().hp, P().slots, P().best, P().raids = 3, 2, 3, 9; P().pocket = EX.new_card( "BOMB" ); EX.set_gold( p, 5000 ); EX.buy_perk( p, "EXTRA_HP" ); EX.buy_perk( p, "CRITICAL_HIT" )
	for i = 1, 5 do EX.give( p, EX.new_card( "FIREBALL" ) ); table.insert( P().stash, EX.new_card( "TORCH" ) ) end
	EX.make_item( EX.new_card( "DAMAGE" ), EX.BASE.x + 30, EX.BASE.y - 5 )
end ) end
panel( "upgrade", 60 )
add( 30, function( p ) TT.a = full( p ); log( "before  " .. TT.a ); EX.start_over( p ); log( "reset 0 " .. full( p ) ) end )
add( 90, function( p ) log( "reset   " .. full( p ) ); log( "kit " .. hand( p ) ) end )
panel( "upgrade", 60 )
add( 5, function( p ) EX.set_gold( p, 77 ); log( "launch " .. tostring( EX.launch( p, 1 ) ) ) end )
add( 220, function( p ) log( EX.state() .. " " .. full( p ) ); EX.extract( p ) end )
add( 220, function( p ) log( "base    " .. full( p ) ); log( tostring( ( select( 2, EX.restore_previous( p ) ) ) ) ) end )
add( 90, function( p ) log( "restore " .. full( p ) ); local n = {}; for _, it in ipairs( P().stash ) do n[#n+1] = EX.item_name( it ) end; log( table.concat( n, "; " ) ) end )
add( 5, function( p ) EX.restore_previous( p ) end )
add( 90, function( p ) log( "back    " .. full( p ) ); EX.restore_previous( p ) end )
add( 90, function( p ) log( "again   " .. full( p ) ); log( "DONE" ) end )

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
