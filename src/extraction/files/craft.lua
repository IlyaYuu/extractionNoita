-- Общий запас заклинаний (сумка + сундук), слияние и защищённый карман

-- { it = таблица предмета, e = сущность (только у того, что в сумке), key = постоянный ключ }
-- стартовые заклинания не годятся там, где за них платят (заказы, задания); для крафта - all = true
function EX.spell_pool( player, all )
	local r = {}
	for _, e in ipairs( EX.carried( player ).cards ) do
		local it = EX.read_item( e )
		if it and ( all or not it.free ) and EX.action( it.id ) then r[#r+1] = { it = it, e = e, key = e } end
	end
	for _, it in ipairs( EX.profile().stash ) do
		if it.kind == "card" and ( all or not it.free ) and EX.action( it.id ) then r[#r+1] = { it = it, key = it } end
	end
	return r
end

-- для слияния годится всё, в том числе стартовое и вставленное в посохи (у таких есть w - посох)
function EX.merge_pool( player )
	local r = EX.spell_pool( player, true )
	for _, w in ipairs( EX.carried( player ).wands ) do
		for _, c in pairs( EX.wand_slots( w ).slots ) do
			if not c.it.frozen and EX.action( c.it.id ) then r[#r+1] = { it = c.it, e = c.e, key = c.e, w = w } end
		end
	end
	return r
end

function EX.pool_remove( player, s )
	if s.w then
		EX.wand_fix( s.w ) -- остальные заклинания остаются в своих ячейках
		EX.wand_drop( s.w, s.e )
		return EX.refresh( player )
	end
	if s.e then return EX.remove_carried( player, s.e ) end
	local stash = EX.profile().stash
	for i, it in ipairs( stash ) do if it == s.it then table.remove( stash, i ); return end end
end

-- list - ровно EX.MERGE.count элементов запаса; возвращает уровень результата
function EX.merge_level( list )
	local sum = 0
	for _, s in ipairs( list ) do sum = sum + EX.spell_level( s.it.id ) end
	return math.min( 10, math.floor( sum / #list ) + 1 )
end

function EX.merge( player, list )
	if #list ~= EX.MERGE.count then return false, TF( "Нужно {1} заклинания", EX.MERGE.count ) end
	SetRandomSeed( GameGetFrameNum() % 100003, #EX.profile().stash + EX.profile().raids * 31 )
	local id, l = EX.spell_of_level( EX.merge_level( list ) )
	if not id then return false, "Ничего не вышло" end
	for _, s in ipairs( list ) do EX.pool_remove( player, s ) end
	local it = EX.new_card( id )
	EX.grant( player, it )
	EX.event( "merge" )
	EX.save()
	return true, TF( "Получено: {1} (уровень {2})", EX.item_name( it ), l ), it
end

-------------------------------------------------------------- карман: лежит в профиле, поэтому смерть его не трогает

function EX.pocket_put( player, e )
	local p = EX.profile()
	if p.pocket then return false, "Карман занят" end
	local it = EX.read_item( e )
	if not it or it.kind ~= "card" then return false, "Сюда можно только заклинание" end
	p.pocket = it
	EX.remove_carried( player, e )
	EX.save()
	return true
end

function EX.pocket_take( player )
	local p = EX.profile()
	if not p.pocket then return false end
	local ok, err = EX.give( player, p.pocket )
	if not ok then return false, err end
	p.pocket = nil
	EX.save()
	return true
end
