-- Мир сменился, пока клиент был без связи посреди вылазки: золото базы и вещи целы, вылазка закрыта
TT.god = true
add( 400, function( p ) EX.clear_report(); EX.S( "PANEL", "" ); EX.set_gold( p, 1234 ); EX.profile().conds = { "", "" } end )
sync( "loaded", 3600 )
on( "H", 90, function( p ) EX.launch( p, 1 ) end )
add( 60, function() if ROLE == "C" then EX.net_answer( true ) end end )
add( 400, function( p ) check( "в вылазке", EX.state() == "raid" ); check( "золото базы отложено", EX.get_gold( p ) == 0 and EX.profile().gold == 1234, EX.profile().gold ); EX.set_gold( p, 50 ); EX.S( "KEYS", 1 ) end )
sync( "in" )
-- клиент глохнет: не читает и не шлёт; хост возвращается и уходит снова один
on( "C", 5, function() TT.cc = CrossCall; CrossCall = function( n, ... ) if n == "ex_net_poll" or n == "ex_net_beat" or n == "ex_net_send" then return end return TT.cc( n, ... ) end end )
on( "H", 60, function( p ) EX.extract( p ) end )
add( 420, function( p ) if ROLE == "H" then EX.clear_report(); EX.S( "PANEL", "" ); log( "снова: " .. tostring( EX.launch( p, 1 ) ) ) end end )
on( "H", 700, function() check( "хост в новом мире", EX.state() == "raid" and EX.net.world == 2, EX.state() .. " " .. EX.net.world ) end )
on( "C", 5, function() check( "клиент ещё в старом", EX.state() == "raid" and EX.net.world == 1 ); TT.want = 1234 + EX.get_gold( EX.player() ); TT.keys = EX.N( "KEYS" ); CrossCall = TT.cc end )
add( 700, function( p ) if ROLE == "C" then local q = EX.profile(); check( "клиент на базе в новом мире", EX.state() == "base" and EX.net.world == 2, EX.state() .. " " .. EX.net.world ); check( "золото цело", q.gold == TT.want and EX.get_gold( p ) == TT.want, q.gold .. " и " .. EX.get_gold( p ) .. ", нужно " .. TT.want ); check( "вылазка закрыта", not q.in_raid ); check( "ключ вынесен", q.keys == TT.keys, q.keys .. ", нужно " .. TT.keys ); check( "вещи при себе", #EX.carried( p ).wands == 2, #EX.carried( p ).wands ); check( "можно догнать", EX.net_can_join() == true ) else check( "хост не пострадал", EX.state() == "raid" ) end; shot( "apart" ) end )
finish()
