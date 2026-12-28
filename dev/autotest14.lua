-- слияние стартовых заклинаний, в том числе из посохов; постройка за стартовые. N - новая игра, M - сейв и моды игрока
TT = TT or { step = 1, wait = 0 }
local function log( s ) local h = io.open( "ex_test.log", "a" ); h:write( GameGetFrameNum() .. " " .. tostring( s ) .. "\n" ); h:close() end
local steps = {}
local function add( w, f ) steps[#steps+1] = { w, f } end
local function check( n, ok, extra ) log( ( ok and "PASS " or "FAIL " ) .. n .. ( extra ~= nil and " | " .. tostring( extra ) or "" ) ) end
local function P() return EX.profile() end
local function inw( p ) local n = 0; for _, w in ipairs( EX.carried( p ).wands ) do n = n + EX.wand_slots( w ).n end; return n end
local function loose( p ) return #EX.spell_pool( p, true ) end
add( 150, function( p )
	log( "START" ); P().report = nil
	for _, w in ipairs( EX.carried( p ).wands ) do local ws = EX.wand_slots( w ); for i = 0, ws.cap - 1 do if inw( p ) < 3 and not ws.slots[i] then local c = EX.new_card( "BOMB" ); c.free, c.sx = true, i; EX.fill_wand( w, { c }, 0, 0 ) end end end -- игра иногда даёт меньше трёх
	local m, w, free = EX.merge_pool( p ), 0, 0
	for _, s in ipairs( m ) do if s.w then w = w + 1 end; if s.it.free then free = free + 1 end end
	check( "стартовые из посохов видны", w >= 3 and w == inw( p ) and free >= 3, "всего " .. #m .. ", в посохах " .. w .. ", стартовых " .. free )
	EX.S( "PANEL", "merge" )
end )
add( 40, function() log( "SHOT merge" ) end )
add( 60, function( p )
	EX.S( "PANEL", "" ); TT.a, TT.b, TT.wc = inw( p ), loose( p ), #EX.carried( p ).wands
	local l = {}; for _, s in ipairs( EX.merge_pool( p ) ) do if s.w and #l < 3 then l[#l+1] = s end end
	local ok, m = EX.merge( p, l ); check( "слито из посохов", ok, m )
end )
add( 10, function( p ) check( "из посохов ушло 3, пришло 1", inw( p ) == TT.a - 3 and loose( p ) == TT.b + 1, inw( p ) .. " " .. loose( p ) ); check( "посохи целы", #EX.carried( p ).wands == TT.wc and TT.wc > 0, #EX.carried( p ).wands .. " из " .. tostring( TT.wc ) ) end )
add( 5, function( p ) -- соседи в посохе остаются на местах
	local w = EntityLoad( "data/entities/items/wand_unshuffle_05.xml", EX.BASE.x, 3370 ); GamePickUpInventoryItem( p, w, false ); TT.w = w
	for _, c in ipairs( EntityGetAllChildren( w ) or {} ) do EntityRemoveFromParent( c ); EntityKill( c ) end
	ComponentObjectSetValue2( EntityGetFirstComponentIncludingDisabled( w, "AbilityComponent" ), "gun_config", "deck_capacity", 8 )
	for i, id in ipairs( { "BOMB", "SPEED", "DAMAGE", "HOMING", "LIGHT_BULLET" } ) do EX.fill_wand( w, { { kind = "card", id = id, uses = -1, sx = i - 1, sy = 0, free = true } }, 0, 0 ) end
	for i = 1, 6 do local c = EX.new_card( "BOMB" ); c.free = true; table.insert( P().stash, c ) end
end )
add( 20, function( p ) local l = {}; for _, s in ipairs( EX.merge_pool( p ) ) do if s.w == TT.w and s.it.sx <= 2 then l[#l+1] = s end end; local ok, m = EX.merge( p, l ); check( "слито из середины", ok and #l == 3, m ) end )
add( 15, function( p ) local s = EX.wand_slots( TT.w ).slots; check( "остальные на местах", s[3] and s[3].it.id == "HOMING" and s[4] and s[4].it.id == "LIGHT_BULLET" and not s[0] ) end )
add( 5, function( p ) check( "заказы стартовые не берут", #EX.spell_pool( p, true ) > #EX.spell_pool( p ) ); P().hide = {}; EX.set_gold( p, 1000 ); local l = EX.hide_spells( p, "forge" ); local ok, m = EX.hide_build( p, "forge" ); check( "постройка за стартовые", ok and l[1].it.free, m ) end )
add( 5, function() EX.S( "PANEL", "merge" ) end ); add( 40, function() log( "SHOT merge2" ) end ); add( 60, function() log( "DONE" ) end )
function TT_tick()
	local p = EX.player(); if not p then return end
	TT.wait = TT.wait + 1
	local s = steps[TT.step]
	if s and TT.wait >= s[1] then TT.wait = 0; TT.step = TT.step + 1; local ok, err = pcall( s[2], p ); if not ok then log( "FAIL STEP " .. ( TT.step - 1 ) .. " " .. tostring( err ) ) end end
end
