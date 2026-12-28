-- QA: хост "молчит" дольше 15 с: его дополнение не читает и не шлёт сообщения (подменён CrossCall). Фаза 1 - молчит, согласившись идти; фаза 2 - молчит, не ответив.
TT.god = true
setup( 1000 )
local real = CrossCall
CrossCall = function( name, ... ) if TT.mute and ( name == "ex_net_poll" or name == "ex_net_send" or name == "ex_net_beat" ) then return end return real( name, ... ) end
local function brief( p ) return EX.state() .. " мир " .. EX.net.world .. " prep " .. tostring( EX.net.prep ~= nil ) .. " NET_WENT " .. EX.G( "NET_WENT" ) .. " " .. ( p and money( p ) or "" ) end
local function meta() local q = EX.profile(); return "вылазок " .. q.raids .. " выкуп " .. EX.serialize( q.buyback or {} ) .. " restock " .. tostring( q.restock ) end
local function intact( p, tag ) check( "счётчик, выкуп, restock прежние " .. tag, meta() == TT.meta, TT.meta .. " -> " .. meta() ); check( "на базе, золото цело " .. tag, EX.state() == "base" and EX.profile().gold == 1000 and EX.get_gold( p ) == 1000, brief( p ) ); check( "вылазка закрыта " .. tag, not EX.profile().in_raid ) end
for phase = 1, 2 do
	sync( "p" .. phase )
	add( 5, function( p ) EX.clear_report(); EX.S( "PANEL", "" ); EX.set_gold( p, 1000 ); TT.raids = EX.profile().raids; local q = EX.profile(); q.buyback, q.restock = { { kind = "card", id = "BOMB", price = 5 } }, false; TT.meta = meta() end )
	on( "C", 30, function( p ) local ok, e = EX.launch( p, 3 ); log( "зову " .. tostring( ok ) .. " " .. tostring( e ) ); say( "called" .. phase, 1 ) end )
	until_( "приглашение у хоста " .. phase, 600, function() return ROLE == "C" or EX.net.call ~= nil end )
	on( "H", 2, function() if phase == 1 then EX.net_answer( true ) end; TT.mute = true; log( "молчу" ) end )
	if phase == 2 then on( "C", 5, function() if EX.net.call then EX.net.call.till = GameGetFrameNum() + 60 end end ) else add( 5, function() end ) end
	add( 1200, function( p ) log( "через 20 с молчания: " .. brief( p ) ); if ROLE == "C" then intact( p, "(клиент, фаза " .. phase .. ")" ) end; shot( "mute" .. phase ) end )
	sync( "unmute" .. phase )
	on( "H", 5, function() TT.mute = nil; log( "ожил" ) end )
	add( 600, function( p ) log( "после возврата хоста: " .. brief( p ) .. " плата " .. EX.ZONES[3].fee .. " сборов прибавилось " .. ( EX.profile().raids - TT.raids ) ); intact( p, "(после возврата, фаза " .. phase .. ")" ); check( "prep не ожил " .. phase, not EX.net.prep and not EX.net.call ); shot( "back" .. phase ) end )
end
-- связь после всего жива: обычная вылазка
sync( "again" )
on( "C", 30, function( p ) local ok, e = EX.launch( p, 3 ); log( "зову снова " .. tostring( ok ) .. " " .. tostring( e ) ) end )
add( 60, function() if ROLE == "H" then EX.net_answer( true ) end end )
until_( "обычная вылазка после молчания", 900, function() return EX.state() == "raid" end )
add( 60, function( p ) check( "оба в вылазке после молчания", EX.state() == "raid", brief( p ) ); EX.extract( p ) end )
until_( "дома", 600, function() return EX.state() == "base" end )
finish()
