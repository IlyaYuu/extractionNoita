-- Сборка посоха на верстаке: заклинания переносятся между ячейками посоха, сумкой и сундуком
local function item_comp( e ) return EntityGetFirstComponentIncludingDisabled( e, "ItemComponent" ) end

-- { cap, slots = { [0..cap-1] = { e, it } }, perms = { { e, it } }, n }
function EX.wand_slots( w )
	local ab = EntityGetFirstComponentIncludingDisabled( w, "AbilityComponent" )
	local r, wait = { slots = {}, perms = {}, n = 0 }, {}
	for _, c in ipairs( EntityGetAllChildren( w ) or {} ) do
		local it = EntityGetFirstComponentIncludingDisabled( c, "ItemActionComponent" ) and EX.read_item( c )
		if it and it.perm then r.perms[#r.perms+1] = { e = c, it = it }
		elseif it then wait[#wait+1] = { e = c, it = it } end
	end
	r.cap = ComponentObjectGetValue2( ab, "gun_config", "deck_capacity" ) - #r.perms
	-- у посохов из мира номера ячеек могут совпадать: такие карты занимают ближайшие свободные
	local late = {}
	for _, c in ipairs( wait ) do
		local i = c.it.sx
		if i >= 0 and i < r.cap and not r.slots[i] then r.slots[i] = c; r.n = r.n + 1 else late[#late+1] = c end
	end
	for _, c in ipairs( late ) do
		local i = 0
		while r.slots[i] do i = i + 1 end
		r.slots[i] = c
		r.n = r.n + 1
	end
	return r
end

local function set_slot( c, i ) ComponentSetValue2( item_comp( c.e ), "inventory_slot", i, 0 ) end
local function fix_slots( s ) for i, c in pairs( s.slots ) do set_slot( c, i ) end end
local function drop_card( c ) EntityRemoveFromParent( c.e ); EntityKill( c.e ) end

function EX.wand_fix( w ) fix_slots( EX.wand_slots( w ) ) end
function EX.wand_drop( w, e ) EntityRemoveFromParent( e ); EntityKill( e ) end

-- карта возвращается в сундук, а если он полон - в сумку
local function put_back( player, it )
	local p = EX.profile()
	it.sx, it.sy = 0, 0
	if #p.stash < EX.stash_size() then p.stash[#p.stash+1] = it; return true end
	return EX.give( player, it )
end

local function done( player ) EX.refresh( player ); EX.save(); return true end

-- s - элемент из EX.spell_pool; slot - куда (nil - первая свободная ячейка)
function EX.wand_put( player, w, slot, s )
	local ws = EX.wand_slots( w )
	if not slot then
		for i = 0, ws.cap - 1 do if not ws.slots[i] then slot = i; break end end
		if not slot then return false, "В посохе нет свободных ячеек: выбери, что заменить" end
	end
	if slot >= ws.cap then return false end
	local old = ws.slots[slot]
	if old and old.it.frozen then return false, "Это заклинание закреплено в посохе" end
	fix_slots( ws )
	local c = {}
	for k, v in pairs( s.it ) do c[k] = v end
	c.sx, c.sy = slot, 0
	EX.pool_remove( player, s )
	if old then
		if not put_back( player, old.it ) then table.insert( EX.profile().stash, old.it ) end -- место занимать больше негде, но вещь не теряем
		drop_card( old )
	end
	local x, y = EntityGetTransform( w )
	EX.fill_wand( w, { c }, x, y )
	return done( player )
end

function EX.wand_take( player, w, slot )
	local ws = EX.wand_slots( w )
	local c = ws.slots[slot]
	if not c then return false end
	if c.it.frozen then return false, "Это заклинание закреплено в посохе" end
	fix_slots( ws )
	local ok, err = put_back( player, c.it )
	if not ok then return false, err end
	drop_card( c )
	return done( player )
end

function EX.wand_clear( player, w )
	local ws, n = EX.wand_slots( w ), 0
	fix_slots( ws )
	for i = 0, ws.cap + 30 do
		local c = ws.slots[i]
		if c and not c.it.frozen then
			local ok, err = put_back( player, c.it )
			if not ok then done( player ); return false, err end
			drop_card( c )
			n = n + 1
		end
	end
	done( player )
	return n > 0, n > 0 and TF( "Заклинания вынуты: {1}", n ) or "Вынимать нечего"
end

-- меняет местами содержимое ячеек, любая из них может быть пустой
function EX.wand_swap( player, w, a, b )
	local ws = EX.wand_slots( w )
	local ca, cb = ws.slots[a], ws.slots[b]
	if ( ca and ca.it.frozen ) or ( cb and cb.it.frozen ) then return false, "Это заклинание закреплено в посохе" end
	fix_slots( ws )
	if ca then set_slot( ca, b ) end
	if cb then set_slot( cb, a ) end
	return done( player )
end
