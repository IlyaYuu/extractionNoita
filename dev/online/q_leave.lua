-- QA: игрок закрывает игру посреди вылазки и возвращается. RESTART=new (новая игра) или cont (продолжить забег), WHO=C или H
TT.god = true
local function brief( p ) local c = p and EX.carried( p ); return EX.state() .. " мир " .. EX.net.world .. " связь " .. tostring( EX.net.on ) .. " хост " .. tostring( EX.net.is_host ) .. " " .. money( p ) .. " посохов " .. ( c and #c.wands or "?" ) .. " карт " .. ( c and #c.cards or "?" ) .. " сундук " .. #EX.profile().stash .. " могила " .. tostring( EX.profile().grave and #EX.profile().grave.items ) .. " NET_WENT " .. EX.G( "NET_WENT" ) end
local function count() local n = 0; for _ in pairs( EX.net.peers ) do n = n + 1 end; return n end
if ROLE ~= "R" then
	setup( 1000 )
	add( 30, function( p ) EX.give( p, EX.new_card( "BOMB" ) ) end )
	if TT_LATE and ROLE == TT_R then add( 30, function() log( "QUIT" ) end ); add( 1e9, function() end ) end
	if TT_LATE then until_( "ушедший пропал из списка", 1500, function() return count() == 1 end ) end
	on( "H", 30, function( p ) EX.launch( p, 1 ) end )
	add( 60, function() if ROLE == "C" then EX.net_answer( true ) end end )
	until_( "в вылазке", 900, function() return EX.state() == "raid" end )
	add( 120, function( p ) EX.set_gold( p, 77 ); say( "sites", sites_key() ); log( brief( p ) ) end )
	if not TT_LATE then sync( "in" ); dig_test( "H", 170, "A", true ) end
	add( 5, function() TT.pos = nil end )
	if ROLE == TT_R then add( 60, function() log( "QUIT" ) end ); add( 1e9, function() end )
	else
		until_( "ушедший пропал из списка", 1500, function() return count() == 1 end )
		add( 60, function( p ) log( "остался: " .. brief( p ) ); shot( "alone" ) end )
		until_( "снова в списке", 3000, function() return count() == 2 end )
		until_( "R вошёл", 3000, function() return heard( "joined" ) ~= nil end )
		add( 60, function( p ) log( "остался: " .. brief( p ) ) end )
	end
else
	add( 60, function( p ) log( "СНОВА кадр " .. GameGetFrameNum() .. ": " .. brief( p ) .. " отчёт " .. tostring( EX.profile().report ~= nil ) ) end )
	until_( "мир хоста", 1200, function() return EX.net.on and EX.net.world > 0 and EX.net.plan ~= nil end )
	until_( "добрался", 900, function() return EX.state() ~= "travel" end )
	add( 120, function( p ) log( "ПОСЛЕ: " .. brief( p ) ); check( "золото базы цело", EX.profile().gold == 1000, EX.profile().gold ); check( "зерно как у хоста", tonumber( StatsGetValue( "world_seed" ) ) == EX.net.plan.seed, StatsGetValue( "world_seed" ) .. " " .. EX.net.plan.seed ); EX.clear_report(); EX.S( "PANEL", "" )
		if EX.state() == "base" then local ok, e = EX.launch( p, 1 ); log( "вхожу: " .. tostring( ok ) .. " " .. tostring( e ) ) end end )
	until_( "в вылазке", 900, function() return EX.state() == "raid" end )
	add( 120, function( p ) log( "В ВЫЛАЗКЕ: " .. brief( p ) ); check( "точки те же", heard( "sites" ) == sites_key() ); say( "joined", 1 ); shot( "rejoin" ) end )
end
-- роет сперва один, потом другой: сеть передаёт рельеф только от того, кто ведёт участок, поэтому хватит одного удачного
add( 1, function() TT.dug = 0 end )
dig_test( "H", 340, "B", true )
dig_test( TT_R == "C" and "R" or "C", 440, "E", true )
add( 5, function() check( "после возвращения рельеф общий", TT.dug >= 0.8, math.floor( TT.dug * 24 + 0.5 ) .. "/24" ) end )
finish()
