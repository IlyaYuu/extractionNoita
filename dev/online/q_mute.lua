TT.god = true
setup( 1000 )
local real = CrossCall
CrossCall = function( name, ... ) if TT.mute and ( name == "ex_net_poll" or name == "ex_net_send" or name == "ex_net_beat" ) then return end return real( name, ... ) end
local function brief( p ) return EX.state() .. " world " .. EX.net.world .. " prep " .. tostring( EX.net.prep ~= nil ) .. " NET_WENT " .. EX.G( "NET_WENT" ) .. " " .. ( p and money( p ) or "" ) end
local function meta() local q = EX.profile(); return "raids " .. q.raids .. " buyback " .. EX.serialize( q.buyback or {} ) .. " restock " .. tostring( q.restock ) end
local function intact( p, tag ) check( "counter, buyback, restock unchanged " .. tag, meta() == TT.meta, TT.meta .. " -> " .. meta() ); check( "at base, gold intact " .. tag, EX.state() == "base" and EX.profile().gold == 1000 and EX.get_gold( p ) == 1000, brief( p ) ); check( "raid closed " .. tag, not EX.profile().in_raid ) end
for phase = 1, 2 do
	sync( "p" .. phase )
	add( 5, function( p ) EX.clear_report(); EX.S( "PANEL", "" ); EX.set_gold( p, 1000 ); TT.raids = EX.profile().raids; local q = EX.profile(); q.buyback, q.restock = { { kind = "card", id = "BOMB", price = 5 } }, false; TT.meta = meta() end )
	on( "C", 30, function( p ) local ok, e = EX.launch( p, 3 ); log( "inviting " .. tostring( ok ) .. " " .. tostring( e ) ); say( "called" .. phase, 1 ) end )
	until_( "host has the invitation " .. phase, 600, function() return ROLE == "C" or EX.net.call ~= nil end )
	on( "H", 2, function() if phase == 1 then EX.net_answer( true ) end; TT.mute = true; log( "staying silent" ) end )
	if phase == 2 then on( "C", 5, function() if EX.net.call then EX.net.call.till = GameGetFrameNum() + 60 end end ) else add( 5, function() end ) end
	add( 1200, function( p ) log( "after 20 s of silence: " .. brief( p ) ); if ROLE == "C" then intact( p, "(client, phase " .. phase .. ")" ) end; shot( "mute" .. phase ) end )
	sync( "unmute" .. phase )
	on( "H", 5, function() TT.mute = nil; log( "revived" ) end )
	add( 600, function( p ) log( "after host returned: " .. brief( p ) .. " fee " .. EX.ZONES[3].fee .. " gatherings increased " .. ( EX.profile().raids - TT.raids ) ); intact( p, "(after return, phase " .. phase .. ")" ); check( "prep did not revive " .. phase, not EX.net.prep and not EX.net.call ); shot( "back" .. phase ) end )
end
sync( "again" )
on( "C", 30, function( p ) local ok, e = EX.launch( p, 3 ); log( "calling again " .. tostring( ok ) .. " " .. tostring( e ) ) end )
add( 60, function() if ROLE == "H" then EX.net_answer( true ) end end )
until_( "ordinary raid after silence", 900, function() return EX.state() == "raid" end )
add( 60, function( p ) check( "both in raid after silence", EX.state() == "raid", brief( p ) ); EX.extract( p ) end )
until_( "at home", 600, function() return EX.state() == "base" end )
finish()
