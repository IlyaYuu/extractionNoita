-- Отклик сообщений дополнения на базе, при постройке мира и в вылазке; запускать с NET="задержка дрожание потери"
TT.god = true
local sent, got, phase = {}, {}, "база"
local now = GameGetRealWorldTimeSinceStarted
local tick = TT_tick
function TT_tick()
	if not TT.hook and EX.net and EX.net.on then TT.hook = true
		local old = EX.deserialize
		EX.deserialize = function( s ) local t = old( s )
			if type( t ) == "table" and t.t == "ping" then CrossCall( "ex_net_send", "T" .. EX.serialize( { t = "pong", n = t.n } ) )
			elseif type( t ) == "table" and t.t == "pong" and sent[t.n] then local q = sent[t.n]; got[q[2]] = got[q[2]] or {}; table.insert( got[q[2]], ( now() - q[1] ) * 1000 ); sent[t.n] = nil end
			return t end end
	if TT.hook and TT.ping and GameGetFrameNum() % 30 == 0 then local n = GameGetFrameNum(); sent[n] = { now(), phase }; CrossCall( "ex_net_send", "T" .. EX.serialize( { t = "ping", n = n } ) ) end
	return tick()
end
local function report() for _, k in ipairs( { "база", "постройка мира", "вылазка", "бег" } ) do local l = got[k] or {}; table.sort( l ); if #l > 0 then log( string.format( "%s: отклик, мс: обычно %d, худший %d, ответов %d", k, l[math.ceil( #l / 2 )], l[#l], #l ) ) end end
	local lost = 0; for _ in pairs( sent ) do lost = lost + 1 end; log( "без ответа " .. lost ) end
add( 400, function( p ) EX.clear_report(); EX.S( "PANEL", "" ); EX.profile().conds = { "", "" } end )
sync( "loaded", 3600 )
add( 10, function() TT.ping = true end )
on( "H", 480, function( p ) EX.launch( p, 1 ) end )
add( 90, function() if ROLE == "C" then EX.net_answer( true ) end; phase = "постройка мира" end )
add( 400, function() phase = "вылазка"; log( EX.state() .. " мир " .. EX.net.world ) end )
add( 600, function( p ) phase = "бег"; TT.x, TT.y = EntityGetTransform( p ) end )
for i = 1, 20 do add( 30, function() local d = ROLE == "H" and 1 or -1; TT.pos = { TT.x + d * i * 40, TT.y + i * 25 } end ) end
add( 120, function() TT.ping = false end )
add( 120, report )
finish()
