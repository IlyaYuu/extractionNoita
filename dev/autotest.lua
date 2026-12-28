-- автопилот: проходит весь цикл и пишет журнал
TT = TT or { step = 1, wait = 0, f = 0 }
local function log( s ) local h = io.open( "ex_test.log", "a" ); h:write( GameGetFrameNum() .. " " .. tostring( s ) .. "\n" ); h:close() end
local function inv( p ) local c = EX.carried( p ); return #c.wands .. "w/" .. #c.items .. "i/" .. #c.cards .. "c" end
local function pos( p ) local x, y = EntityGetTransform( p ); return math.floor( x ) .. "," .. math.floor( y ) end
local function hp( p ) return ComponentGetValue2( EntityGetFirstComponent( p, "DamageModelComponent" ), "hp" ) end
local function go( p, x, y ) EntityApplyTransform( p, x, y ) end
local function strip( it ) -- вид без порядка ключей
	local ks, o = {}, {}
	if type( it ) ~= "table" then return type( it ) == "number" and string.format( "%.3f", it ) or tostring( it ) end
	for k in pairs( it ) do ks[#ks+1] = tostring( k ) end
	table.sort( ks )
	for _, k in ipairs( ks ) do local v = it[k]; if v == nil then v = it[tonumber( k )] end; if k ~= "mana" then o[#o+1] = k .. "=" .. strip( v ) end end
	return "{" .. table.concat( o, "," ) .. "}"
end
local h = io.open( "seg.txt" ); local SEG = h:read( "*l" ); h:close()
local steps, sig = {}, nil
local function add( w, f ) steps[#steps+1] = { w, f } end
local function sites( t ) for _, s in ipairs( EX.sites() ) do if s.t == t then return s end end end
local function print_scan( p, tag ) -- отпечаток рельефа в фиксированной точке зоны
	local z = EX.zone(); local x0, y0 = EX.zone_rect( z ); local r = {}
	for i = 0, 23 do local hit, hx, hy = RaytraceSurfaces( x0 + 1300 + i * 15, y0 + 900, x0 + 1300 + i * 15, y0 + 1060 ); r[#r+1] = hit and math.floor( hy - y0 - 900 ) or "-" end
	log( "SCAN " .. tag .. " seed=" .. tostring( StatsGetValue( "world_seed" ) ) .. " " .. table.concat( r, "," ) )
end
add( 90, function( p ) log( "START " .. SEG .. " state=" .. EX.state() .. " pos=" .. pos( p ) .. " inv=" .. inv( p ) .. " hp=" .. hp( p ) .. " props=" .. #EntityGetWithTag( "ex_base" ) .. " stash=" .. #EX.profile().stash .. " gold=" .. EX.get_gold( p ) ) end )
local function launch( n ) add( 20, function( p ) EX.set_gold( p, 5000 ); log( "LAUNCH " .. n .. " " .. tostring( EX.launch( p, n ) ) ) end ) end
local function arrive() add( 150, function( p )
	log( "raid state=" .. EX.state() .. " wait=" .. EX.G( "WAIT" ) .. " pos=" .. pos( p ) .. " biome=" .. BiomeMapGetName() .. " gold=" .. EX.get_gold( p ) .. " bank=" .. EX.profile().gold .. " enemies=" .. #EntityGetWithTag( "enemy" ) )
	for _, s in ipairs( EX.sites() ) do log( "  site " .. s.t .. " " .. s.x .. "," .. s.y ) end end ) end
local function full( n )
	launch( n ); arrive()
	add( 100, function( p ) EX.set_gold( p, 123 ); TT.c = sites( "cache" ); go( p, TT.c.x, TT.c.y - 8 ) end )
	add( 200, function( p )
		local w = 0; for _, e in ipairs( EntityGetInRadius( TT.c.x, TT.c.y, 200 ) ) do if EntityHasTag( e, "wand" ) and EntityGetRootEntity( e ) == e then w = w + 1; TT.w = e end end
		log( "cache wands=" .. w .. " chest=" .. #EntityGetInRadiusWithTag( TT.c.x, TT.c.y, 200, "chest" ) )
		if w > 0 then GamePickUpInventoryItem( p, TT.w, false ) end
		EX.RAID.extract_time = 12; EX.S( "TIME", 296 )
		local s = sites( "exit" ); go( p, s.x, s.y - 8 ) end )
	add( 420, function( p ) log( "at exit progress=" .. EX.G( "PROGRESS" ) .. " waves=" .. EX.G( "WAVES" ) .. " near=" .. #EntityGetInRadiusWithTag( ({EntityGetTransform( p )})[1], ({EntityGetTransform( p )})[2], 450, "enemy" ) .. " time=" .. EX.G( "TIME" ) ) end )
	add( 700, function( p ) log( "after exit state=" .. EX.state() .. " pos=" .. pos( p ) .. " gold=" .. EX.get_gold( p ) .. " bank=" .. EX.profile().gold .. " inv=" .. inv( p ) .. " props=" .. #EntityGetInRadiusWithTag( 256, 3380, 400, "ex_base" ) ) end )
end
if SEG == "A" then
	add( 5, function( p )
		sig = {}
		local w = EntityLoad( "data/entities/items/wand_level_06.xml", 230, 3370 ); local w2 = EntityLoad( "data/entities/items/wand_unshuffle_05.xml", 230, 3370 )
		TT.new = { w, w2, EntityLoad( "data/entities/items/pickup/powder_stash.xml", 230, 3370 ), EntityLoad( "data/entities/items/pickup/brimstone.xml", 230, 3370 ), CreateItemActionEntity( "NUKE", 230, 3370 ), CreateItemActionEntity( "DAMAGE", 230, 3370 ) } end )
	add( 5, function( p ) for _, e in ipairs( TT.new ) do GamePickUpInventoryItem( p, e, false ) end; log( "picked inv=" .. inv( p ) ) end )
	add( 10, function( p )
		local c = EX.carried( p )
		for _, l in ipairs( { c.wands, c.items, c.cards } ) do for _, e in ipairs( l ) do
			local it = EX.read_item( e )
			if not it then log( "UNSTORABLE " .. tostring( EntityGetFilename( e ) ) ) else
			sig[#sig+1] = strip( it )
			log( "STORE " .. EX.item_name( it ) .. " | " .. EX.item_desc( it ):gsub( "\n", " / " ) .. " | price " .. EX.item_price( it ) .. " -> " .. tostring( EX.store( p, e ) ) ) end
		end end end )
	add( 5, function( p ) log( "inv=" .. inv( p ) .. " stash=" .. #EX.profile().stash .. " rt=" .. tostring( strip( EX.deserialize( ModSettingGet( "extraction.profile" ) ) ) == strip( EX.profile() ) ) )
		while #EX.profile().stash > 0 do local ok, e = EX.take( p, 1 ); if not ok then log( "TAKE fail " .. tostring( e ) ); break end end end )
	add( 10, function( p )
		local c, i = EX.carried( p ), 0; log( "after take inv=" .. inv( p ) )
		for _, l in ipairs( { c.wands, c.items, c.cards } ) do for _, e in ipairs( l ) do i = i + 1
			local s = strip( EX.read_item( e ) ); log( "same#" .. i .. "=" .. tostring( s == sig[i] ) ); if s ~= sig[i] then log( tostring( sig[i] ) ); log( s ) end end end
		for k = 1, 2 do EX.store( p, EX.carried( p ).wands[1 + k] ) end; EX.store( p, EX.carried( p ).items[1] ); EX.store( p, EX.carried( p ).cards[1] )
		GlobalsSetValue( "EX_PANEL", "stash" ); EX.set_gold( p, 5000 ) end )
	add( 420, function( p ) GlobalsSetValue( "EX_PANEL", "portal" ) end )
	add( 300, function( p ) GlobalsSetValue( "EX_PANEL", "upgrade" ) end )
	add( 300, function( p ) GlobalsSetValue( "EX_PANEL", "" ); EntityLoad( "data/entities/items/wand_level_02.xml", 230, 3370 ) end )
	add( 60, function( p ) local a = #EX.profile().stash; local lost = EX.sweep_floor(); log( "sweep +" .. ( #EX.profile().stash - a ) .. " lost=" .. lost ); go( p, 390, 3380 ) end )
	add( 240, function( p ) log( "DONE" ) end )
elseif SEG == "B" then
	for i = 1, 2 do launch( 1 ); arrive()
		add( 5, function( p ) local x0, y0 = EX.zone_rect( EX.zone() ); go( p, x0 + 1450, y0 + 950 ) end )
		for k = 1, 25 do add( 5, function( p ) local x0, y0 = EX.zone_rect( EX.zone() ); go( p, x0 + 1450, y0 + 950 ) end ) end
		add( 1, function( p ) print_scan( p, i ); EX.set_gold( p, 50 ); EX.extract( p ) end ); add( 200, function() end ) end
	launch( 1 ); arrive()
	add( 60, function( p ) EX.S( "TIME", 598 ) end )
	add( 240, function( p ) log( "hunter near=" .. #EntityGetWithTag( "necromancer_shop" ) .. " time=" .. EX.G( "TIME" ) ) end )
	add( 60, function( p ) log( "DIE in " .. EX.state() .. " stash=" .. #EX.profile().stash .. " bank=" .. EX.profile().gold ); EX.set_gold( p, 777 ); TT.done = true; EntityInflictDamage( p, 1000, "DAMAGE_CURSE", "test", "NORMAL", 0, 0 ) end )
elseif SEG == "C" then full( 2 ); add( 1, function() log( "DONE" ) end )
elseif SEG == "F" then add( 5, function( p ) local pr = EX.profile(); for _, it in ipairs( pr.stash ) do log( "STASH " .. EX.item_name( it ) ) end; log( "raids=" .. pr.raids .. " extracted=" .. pr.extracted .. " deaths=" .. pr.deaths .. " gold=" .. pr.gold ); log( "DONE" ) end )
elseif SEG == "E" then
	if EX.state() == "raid" then
		add( 60, function( p ) log( "CONTINUED seed=" .. tostring( StatsGetValue( "world_seed" ) ) .. " pos=" .. pos( p ) .. " time=" .. EX.G( "TIME" ) .. " sites=" .. #EX.sites() .. " biome=" .. BiomeMapGetName() .. " stash=" .. #EX.profile().stash ); EX.RAID.extract_time = 6; local s = sites( "exit" ); go( p, s.x, s.y - 8 ) end )
		add( 900, function( p ) log( "extracted? state=" .. EX.state() .. " props=" .. #EntityGetInRadiusWithTag( 256, 3380, 400, "ex_base" ) .. " inv=" .. inv( p ) ); log( "DONE" ) end )
	else
		add( 5, function( p ) go( p, 120, 3380 ); log( "price=" .. EX.item_price( EX.read_item( EX.carried( p ).wands[2] ) ) ); log( "AT STASH" ) end )
		for k = 1, 45 do add( 20, function( p ) local c = EntityGetFirstComponentIncludingDisabled( p, "ControlsComponent" ); log( "panel='" .. EX.G( "PANEL" ) .. "' inv=" .. inv( p ) .. " stash=" .. #EX.profile().stash .. " ctl=" .. tostring( ComponentGetValue2( c, "enabled" ) ) ) end ) end
		launch( 1 ); arrive()
		add( 30, function( p ) log( "QUITME seed=" .. tostring( StatsGetValue( "world_seed" ) ) .. " pos=" .. pos( p ) .. " time=" .. EX.G( "TIME" ) ) end )
	end
else full( 3 ); add( 1, function() log( "DONE" ) end ) end

function TT_tick()
	local p = EX.player()
	if TT.done and not TT.logged then TT.f = TT.f + 1; if TT.f > 60 then TT.logged = true; log( "AFTER DEATH deaths=" .. EX.profile().deaths .. " stash=" .. #EX.profile().stash .. " bank=" .. EX.profile().gold ); log( "DONE" ) end end
	if not p or TT.done then return end
	local dm = EntityGetFirstComponent( p, "DamageModelComponent" ); if dm and TT.god ~= false then ComponentSetValue2( dm, "hp", ComponentGetValue2( dm, "max_hp" ) ) end
	TT.wait = TT.wait + 1
	local s = steps[TT.step]
	if s and TT.wait >= s[1] then
		TT.wait = 0; TT.step = TT.step + 1
		local ok, err = pcall( s[2], p ); if not ok then log( "STEP " .. ( TT.step - 1 ) .. " ERROR " .. tostring( err ) ) end
	end
end
