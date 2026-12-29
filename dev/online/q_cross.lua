TT.god = true
setup( 1000 )
on( "H", 30, function( p ) EX.launch( p, 3 ) end )
add( 60, function() if ROLE == "C" then EX.net_answer( false ) end end )
until_( "host in raid", 600, function() return ROLE == "C" or EX.state() == "raid" end )
on( "H", 5, function() local s = site( "exit" ); TT.pos = { s.x, s.y - 14 } end )
add( 260, function() end )
on( "H", 5, function() EX.S( "PROGRESS", 9 ) end )
sync( "r1" )
local function join( p ) if ROLE == "C" then local ok, e = EX.launch( p, 3 ); log( "catching up " .. tostring( ok ) .. " " .. tostring( e ) .. " " .. money( p ) ) end end
local function down( p ) if ROLE == "H" then EX.S( "PROGRESS", 9 ); EX.descend( p ); log( "descent: gathering " .. tostring( EX.net.call ~= nil ) ); TT.pos = nil end end
add( 30, function( p ) if TT_LATE then down( p ) else join( p ) end end )
add( 2, function( p ) if TT_LATE then join( p ) else down( p ) end end )
TT.last = ""
add( 1, function() TT.each = function( p ) local k = EX.state() .. " world " .. EX.net.world .. " descents " .. EX.descents(); if k ~= TT.last and p then TT.last = k; log( "  " .. k .. " " .. money( p ) ) end end end )
add( 900, function( p ) TT.pos = nil; TT.each = nil; log( "RESULT " .. EX.state() .. " world " .. EX.net.world .. " descents " .. EX.descents() .. " " .. money( p ) .. " NET_WENT " .. EX.G( "NET_WENT" ) )
	local q, fee = EX.profile(), EX.ZONES[3].fee
	if ROLE == "C" then
		if EX.state() == "raid" then check( "latecomer in raid: only the fee taken", q.gold == 1000 - fee, money( p ) )
		else check( "latecomer at base: full sum and raid closed", q.gold == 1000 and EX.get_gold( p ) == 1000 and not q.in_raid, money( p ) ) end
	else check( "host base gold intact", q.gold == 1000 - fee, money( p ) ) end
	shot( "cross" ) end )
sync( "r1end" )
add( 5, function( p ) if EX.state() == "raid" then EX.extract( p ) end end )
until_( "both at base", 900, function() return EX.state() == "base" end )
add( 60, function( p ) check( "at home the wallet equals base and is at least 1000 minus fee", not EX.profile().in_raid and EX.get_gold( p ) == EX.profile().gold and EX.profile().gold >= ( ROLE == "H" and 1000 - EX.ZONES[3].fee or 400 ), money( p ) ) end )
finish()
