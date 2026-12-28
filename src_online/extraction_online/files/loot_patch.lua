-- Дописывается к loot.lua, в том числе в отдельных состояниях Lua у врагов. Ключ, как и золото, у каждого игрока свой.
local drop_key = EX.drop_key
function EX.drop_key( x, y )
	if EX.net_mute then return end
	drop_key( x, y )
	pcall( CrossCall, "ex_net_send", "key:" .. math.floor( x ) .. ":" .. math.floor( y ) )
end
