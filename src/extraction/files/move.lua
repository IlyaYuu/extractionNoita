local CAP = { bag = 16, wand = 4, item = 4 }
local LIST = { bag = "cards", wand = "wands", item = "items" }
local FULL = { bag = "The spell bag is full", wand = "You already have 4 wands", item = "You already have 4 items" }

local function comp( e ) return EntityGetFirstComponentIncludingDisabled( e, "ItemComponent" ) end
local function home( it ) return it.kind == "card" and "bag" or it.kind == "wand" and "wand" or "item" end

function EX.places( player, k )
	local r, late = {}, {}
	for _, e in ipairs( EX.carried( player )[LIST[k]] ) do
		local c = comp( e )
		local x = c and ComponentGetValue2( c, "inventory_slot" ) or 0
		if x >= 0 and x < CAP[k] and not r[x] then r[x] = e else late[#late+1] = e end
	end
	for _, e in ipairs( late ) do
		local i = 0
		while r[i] do i = i + 1 end
		r[i] = e
	end
	return r
end
local function set_place( e, i ) local c = comp( e ); if c then ComponentSetValue2( c, "inventory_slot", i, 0 ) end end
local function free_place( t, cap ) for i = 0, cap - 1 do if not t[i] then return i end end end

function EX.ref_ok( player, s )
	if s.k == "stash" then for _, it in ipairs( EX.profile().stash ) do if it == s.it then return true end end return false end
	if s.k == "pocket" then return EX.profile().pocket == s.it end
	return EntityGetIsAlive( s.e ) and EntityGetRootEntity( s.e ) == player
end

function EX.can_move( player, s, t )
	local it, p = s.it, EX.profile()
	if s.k == "slot" and it.frozen then return false, "The spell is fixed in the wand" end
	if it.perm then return false, "An always-cast spell can't be taken out" end
	if t.k == "stash" then
		if s.k == "stash" then return false end
		if #p.stash >= EX.stash_size() then return false, "The stash is full" end
		return true
	end
	if t.k == "slot" or t.k == "pocket" then
		if it.kind ~= "card" then return false, "Only a spell fits here" end
		if not EX.action( it.id ) then return false, "Spell from a disabled mod" end
		if t.k == "pocket" then return s.k ~= "pocket" end
		local ws = EX.wand_slots( t.w )
		if not t.i then
			if s.k == "slot" and s.w == t.w then return false end
			if not free_place( ws.slots, ws.cap ) then return false, "No free slots in the wand" end
			return true
		end
		if s.k == "slot" and s.w == t.w and s.i == t.i then return false end
		local old = ws.slots[t.i]
		if old and old.it.frozen then return false, "The spell is fixed in the wand" end
		return true
	end
	if not EX.can_make( it ) then return false, "Item from a disabled mod" end
	if home( it ) ~= t.k then return false, t.k == "bag" and "The bag is only for spells" or t.k == "wand" and "This is a wand slot" or "This slot is for potions and items" end
	if s.k ~= t.k and not free_place( EX.places( player, t.k ), CAP[t.k] ) then return false, FULL[t.k] end
	return true
end

local function take_out( player, s )
	local p = EX.profile()
	if s.k == "stash" then
		for i, it in ipairs( p.stash ) do if it == s.it then table.remove( p.stash, i ); return it end end
	elseif s.k == "pocket" then local it = p.pocket; p.pocket = nil; return it
	elseif s.k == "slot" then EX.wand_drop( s.w, s.e ); return s.it
	else
		local it = EX.read_item( s.e )
		if not it then return nil end
		GameKillInventoryItem( player, s.e )
		if EntityGetIsAlive( s.e ) and EntityGetParent( s.e ) ~= 0 then EntityRemoveFromParent( s.e ) end
		return it
	end
end

local function put_in( player, t, it )
	local p, x, y = EX.profile(), EntityGetTransform( player )
	it.sx, it.sy = 0, 0
	if t.k == "stash" then p.stash[#p.stash+1] = it; return true end
	if t.k == "pocket" then p.pocket = it; return true end
	if t.k == "slot" then
		local ws = EX.wand_slots( t.w )
		it.sx = t.i or free_place( ws.slots, ws.cap )
		EX.fill_wand( t.w, { it }, x, y )
		return true
	end
	local places = EX.places( player, t.k )
	local e = EX.make_item( it, x, y )
	if not e then p.stash[#p.stash+1] = it; return true end
	GamePickUpInventoryItem( player, e, false )
	for i, v in pairs( places ) do set_place( v, i ) end
	set_place( e, t.i and not places[t.i] and t.i or free_place( places, CAP[t.k] ) or 0 )
	return true
end

function EX.move( player, s, t )
	if not EX.ref_ok( player, s ) then return false end
	local ok, why = EX.can_move( player, s, t )
	if not ok then return false, why end
	local p = EX.profile()
	if s.k == t.k and s.k ~= "slot" then
		if not t.i then return false end
		local places = EX.places( player, s.k )
		local from
		for i, e in pairs( places ) do if e == s.e then from = i end end
		if not from or from == t.i then return false end
		places[from], places[t.i] = places[t.i], places[from]
		if s.k == "bag" then for i, e in pairs( places ) do set_place( e, i ) end
		else
			local again = {}
			for i = math.min( from, t.i ), CAP[s.k] - 1 do
				if places[i] then
					local it = EX.read_item( places[i] )
					if not it then return false, "The item next to it can't be moved" end
					again[#again+1] = { k = s.k, e = places[i], it = it }
				end
			end
			for _, r in ipairs( again ) do r.it = take_out( player, r ) end
			for _, r in ipairs( again ) do put_in( player, { k = s.k }, r.it ) end
		end
	elseif s.k == "slot" and t.k == "slot" and s.w == t.w then return EX.wand_swap( player, s.w, s.i, t.i )
	else
		local old, old_ref
		if t.k == "slot" and t.i then
			EX.wand_fix( t.w )
			local c = EX.wand_slots( t.w ).slots[t.i]
			if c then old_ref = { k = "slot", w = t.w, i = t.i, e = c.e, it = c.it } end
		elseif t.k == "pocket" and p.pocket then old_ref = { k = "pocket", it = p.pocket } end
		if s.k == "slot" then EX.wand_fix( s.w ) end
		local it = take_out( player, s )
		if not it then return false, "This item can't be stored" end
		if old_ref then old = take_out( player, old_ref ) end
		put_in( player, t, it )
		if old then put_in( player, { k = s.k, i = s.i, w = s.w }, old ) end
	end
	EX.refresh( player )
	EX.save()
	if EX.state() == "raid" then EX.remember( player ) end
	return true
end

function EX.quick_target( s )
	if s.k == "stash" then return { k = home( s.it ) } end
	if s.k == "pocket" then return { k = "bag" } end
	return { k = "stash" }
end

function EX.move_all( player, list, t )
	local n, why = 0, nil
	for i, s in ipairs( list ) do
		local ok, err = EX.move( player, s, i == 1 and t or { k = t.k, w = t.w } )
		if not ok then why = err; break end
		n = n + 1
	end
	return n > 0, why
end
