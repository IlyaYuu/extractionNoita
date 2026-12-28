-- Выполняется в отдельном Lua-состоянии врага, поэтому настройки загружаем заново
dofile_once( "mods/extraction/files/config.lua" )
dofile_once( "mods/extraction/files/action_index.lua" )
dofile_once( "mods/extraction/files/loot.lua" )

function death()
	if GlobalsGetValue( "EX_STATE", "" ) ~= "raid" then return end
	GlobalsSetValue( "EX_KILLS", tostring( tonumber( GlobalsGetValue( "EX_KILLS", "0" ) ) + 1 ) )
	local e = GetUpdatedEntityID()
	local x, y = EntityGetTransform( e )
	local z = EX.ZONES[tonumber( GlobalsGetValue( "EX_ZONE", "1" ) )]
	SetRandomSeed( x + GameGetFrameNum(), y + e )
	if Random( 1, 100 ) <= EX.LOOT.enemy_chance * ( EX.cond().enemy_mul or 1 ) * ( 1 + EX.depth() * EX.DEPTH.enemy_loot ) * ( EX.perk_on( "EX_LUCK" ) and EX.OWN.luck_mul or 1 ) then EX.drop_spells( z, x, y - 6, 1 ) end
	if Random( 1, 1000 ) <= EX.KEYS.enemy_chance * 10 then EX.drop_key( x, y - 8 ) end
end
