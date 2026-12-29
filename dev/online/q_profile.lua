TT.god = true
local function raw( k ) return ModSettingGet( k ) end
local f = io.open( "prof_solo.txt", "rb" ); local SOLO_S = f and f:read( "*a" ); if f then f:close() end
local function same() return raw( "extraction.profile" ) == SOLO_S end
local function deep( a, b, skip, path ) if type( a ) ~= "table" or type( b ) ~= "table" then return a == b, path end
	for k, v in pairs( a ) do if not ( skip and skip[k] ) then local ok, p = deep( v, b[k], nil, ( path or "" ) .. "." .. tostring( k ) ); if not ok then return false, p end end end
	for k in pairs( b ) do if not ( skip and skip[k] ) and a[k] == nil then return false, ( path or "" ) .. ".+" .. tostring( k ) end end
	return true end
if not SOLO_S then
	add( 400, function( p ) check( "stage 1: no network part", EX.net == nil ); local q = EX.profile(); q.unlocked = 3; EX.clear_report(); EX.S( "PANEL", "" ); EX.set_gold( p, 4321 ); q.stash = { { kind = "card", id = "BOMB" } } end )
	add( 60, function( p ) EX.save(); local ok, e = EX.launch( p, 1 ); log( "raid " .. tostring( ok ) .. " " .. tostring( e ) ) end )
	until_( "raiding", 900, function() return EX.state() == "raid" end )
	add( 120, function( p ) if not TT_LATE then EX.set_gold( p, 55 ); EX.extract( p ) end end )
	until_( "ready", 900, function() return TT_LATE or EX.state() == "base" end )
	add( 120, function( p ) local s = raw( "extraction.profile" ); local h = io.open( "prof_solo.txt", "wb" ); h:write( s ); h:close(); log( "solo profile " .. #s .. " bytes, gold " .. EX.profile().gold .. " in_raid " .. tostring( EX.profile().in_raid ) .. ", online " .. tostring( raw( "extraction_online.profile" ) ~= nil ) ); log( "DONE" ) end )
elseif TT_SOLOCHECK then
	add( 400, function( p ) check( "stage 3: no network part", EX.net == nil ); check( "solo profile byte for byte after online", QA_AT_LOAD == SOLO_S, #( QA_AT_LOAD or "" ) .. " / " .. #SOLO_S ); check( "online profile is separate", raw( "extraction_online.profile" ) ~= nil and raw( "extraction_online.profile" ) ~= SOLO_S )
		local q = EX.profile(); log( "solo: gold " .. q.gold .. " in wallet " .. EX.get_gold( p ) ); log( "DONE" ) end )
else
	add( 200, function( p ) check( "stage 2: network present", EX.net ~= nil and EX.net.on == true ); check( "solo profile byte for byte at online start", same(), #( raw( "extraction.profile" ) or "" ) .. " / " .. #SOLO_S )
		local a, b = EX.deserialize( SOLO_S ), EX.deserialize( raw( "extraction_online.profile" ) or "" )
		local ok, where = deep( a, b or {}, { in_raid = true, restock = true, shop = true, conds = true } ); check( "online profile equals a copy of solo", ok, tostring( where ) .. " gold " .. tostring( a.gold ) .. "/" .. tostring( b and b.gold ) .. " in_raid " .. tostring( a.in_raid ) .. "/" .. tostring( b and b.in_raid ) )
		check( "no abandoned raid in the copy", b and not b.in_raid ); log( "online wallet " .. EX.get_gold( p ) .. ", base " .. EX.profile().gold ) end )
	sync( "loaded" )
	add( 5, function( p ) EX.clear_report(); EX.S( "PANEL", "" ); EX.set_gold( p, 2000 ); EX.profile().conds = EX.profile().conds or {}; for i = 1, #EX.ZONES do EX.profile().conds[i] = "" end end )
	on( "H", 30, function( p ) EX.launch( p, 1 ) end )
	add( 60, function() if ROLE == "C" then EX.net_answer( true ) end end )
	until_( "raiding", 900, function() return EX.state() == "raid" end )
	add( 120, function( p ) check( "did not change in raid", same() ); EX.set_gold( p, 500 ) end )
	sync( "in" )
	add( 5, function( p ) if ROLE == "H" then EX.extract( p ) else TT.god = false; EntityInflictDamage( p, 1000, "DAMAGE_CURSE", "test", "NONE", 0, 0, GameGetWorldStateEntity() ) end end )
	until_( "at home", 900, function() return EX.state() == "base" end )
	add( 180, function( p ) TT.god = true; EX.clear_report(); EX.S( "PANEL", "" ); check( "did not change after loot and death", same() ) end )
	add( 30, function( p ) EX.start_over( p ) end )
	add( 120, function( p ) check( "did not change after reset", same() ); check( "no solo pending appeared", raw( "extraction.profile_prev" ) == nil, raw( "extraction.profile_prev" ) ~= nil ); EX.restore_previous( p ) end )
	add( 120, function( p ) check( "did not change after return", same() ); EX.save() end )
	finish()
end
