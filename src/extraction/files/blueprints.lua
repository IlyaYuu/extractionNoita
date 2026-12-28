-- Чертежи: запомнить сборку посоха и собрать её снова из сумки и сундука
-- чертёж = { id заклинаний по порядку }

local function wand_cards( e )
	local r = {}
	for _, c in ipairs( EntityGetAllChildren( e ) or {} ) do
		if EntityGetFirstComponentIncludingDisabled( c, "ItemActionComponent" ) then
			local it = EX.read_item( c )
			if it then r[#r+1] = { it = it, e = c } end
		end
	end
	table.sort( r, function( a, b ) return a.it.sx < b.it.sx end )
	return r
end

function EX.save_blueprint( e )
	local p, ids = EX.profile(), {}
	if #p.blueprints >= EX.BLUEPRINTS.max then return false, "Больше чертежей не поместится, сотри лишний" end
	for _, c in ipairs( wand_cards( e ) ) do if not c.it.perm then ids[#ids+1] = c.it.id end end
	if #ids == 0 then return false, "В посохе нет заклинаний" end
	table.insert( p.blueprints, ids )
	EX.save()
	return true, "Чертёж сохранён"
end

function EX.delete_blueprint( i )
	table.remove( EX.profile().blueprints, i )
	EX.save()
	return true
end

-- откуда взять каждое заклинание чертежа: сначала из самого посоха, потом из сумки, потом из сундука; полные заряды важнее
-- возвращает { cards, use, spare, missing = { id }, no_room }
function EX.blueprint_plan( player, e, ids )
	local pool, perm = {}, 0
	local function add( it, src, rank ) pool[#pool+1] = { it = it, src = src, rank = rank } end
	for _, c in ipairs( wand_cards( e ) ) do if c.it.perm then perm = perm + 1 else add( c.it, { e = c.e, own = true }, 1 ) end end
	for _, c in ipairs( EX.carried( player ).cards ) do local it = EX.read_item( c ); if it then add( it, { e = c }, 2 ) end end
	for _, it in ipairs( EX.profile().stash ) do if it.kind == "card" then add( it, { it = it }, 3 ) end end
	local function charges( it ) return ( it.uses or -1 ) < 0 and 1e9 or it.uses end
	table.sort( pool, function( a, b )
		if charges( a.it ) ~= charges( b.it ) then return charges( a.it ) > charges( b.it ) end
		if a.rank ~= b.rank then return a.rank < b.rank end
		return tostring( a.it ) < tostring( b.it )
	end )
	local ab = EntityGetFirstComponentIncludingDisabled( e, "AbilityComponent" )
	local room = ComponentObjectGetValue2( ab, "gun_config", "deck_capacity" ) - perm
	local r = { use = {}, spare = {}, missing = {}, no_room = math.max( 0, #ids - room ) }
	for i = 1, math.min( #ids, room ) do
		local found
		for _, s in ipairs( pool ) do if not s.used and s.it.id == ids[i] and EX.action( ids[i] ) then found = s; break end end
		if found then found.used = true; r.use[#r.use+1] = found else r.missing[#r.missing+1] = ids[i] end
	end
	for _, s in ipairs( pool ) do if s.src.own and not s.used then r.spare[#r.spare+1] = s end end
	return r
end

function EX.build_blueprint( player, e, ids )
	local plan, stash = EX.blueprint_plan( player, e, ids ), EX.profile().stash
	if #plan.use == 0 then return false, "Нет ни одного нужного заклинания" end
	local cards = {}
	for i, s in ipairs( plan.use ) do
		local c = {}
		for k, v in pairs( s.it ) do c[k] = v end
		c.sx, c.sy = i - 1, 0
		cards[i] = c
		if s.src.it then for n, it in ipairs( stash ) do if it == s.src.it then table.remove( stash, n ); break end end
		elseif not s.src.own then GameKillInventoryItem( player, s.src.e ) end
	end
	for _, s in ipairs( plan.spare ) do s.it.sx, s.it.sy = 0, 0; stash[#stash+1] = s.it end
	for _, c in ipairs( wand_cards( e ) ) do
		if not c.it.perm then EntityRemoveFromParent( c.e ); EntityKill( c.e ) end
	end
	local x, y = EntityGetTransform( e )
	EX.fill_wand( e, cards, x, y )
	EX.refresh( player )
	EX.event( "blueprint" )
	EX.save()
	local note = "Посох собран"
	if #plan.missing > 0 then note = TF( "Собрано частично, не хватает заклинаний: {1}", #plan.missing ) end
	if #plan.spare > 0 then note = TF( "{1}. Лишнее лежит в сундуке", note ) end
	return true, note
end
