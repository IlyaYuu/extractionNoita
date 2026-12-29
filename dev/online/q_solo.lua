TT.god = true
local function raw( k ) return ModSettingGet( k ) end
add( 200, function( p ) check( "there is no network part", EX.net == nil and EX.net_own == nil ); check( "keys before", true, "solo " .. #( raw( "extraction.profile" ) or "" ) .. " online " .. tostring( raw( "extraction_online.profile" ) ) )
	local q = EX.profile(); q.unlocked = 3; EX.clear_report(); EX.S( "PANEL", "" ); EX.set_gold( p, 1234 ) end )
add( 60, function( p ) check( "gold written to solo profile", string.find( raw( "extraction.profile" ) or "", "1234", 1, true ) ~= nil ); check( "no online profile", raw( "extraction_online.profile" ) == nil )
	local ok, e = EX.launch( p, 1 ); check( "raid at once, without gathering", ok == true and EX.state() == "travel", EX.state() ) end )
until_( "raiding", 900, function() return EX.state() == "raid" end )
add( 5, function( p ) local s = site( "exit" ); TT.pos = { s.x, s.y - 14 } end )
add( 200, function( p ) EX.S( "PROGRESS", 9 ); check( "descent at once", EX.descend( p ) == true and EX.state() == "travel" ); TT.pos = nil end )
until_( "lower", 900, function() return EX.state() == "raid" end )
add( 30, function( p ) check( "descents 1", EX.descents() == 1 ); EX.set_gold( p, 100 ); EX.extract( p ) end )
until_( "at home", 900, function() return EX.state() == "base" end )
add( 60, function( p ) check( "loot counted", EX.profile().gold > 1234 - 100 and not EX.profile().in_raid, money( p ) ); check( "still no online profile", raw( "extraction_online.profile" ) == nil ); log( "DONE" ) end )
