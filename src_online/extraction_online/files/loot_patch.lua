local drop_key = EX.drop_key
function EX.drop_key( x, y )
	if EX.net_mute then return end
	drop_key( x, y )
	pcall( CrossCall, "ex_net_send", "key:" .. math.floor( x ) .. ":" .. math.floor( y ) )
end
