-- Что остаётся после смерти: страховка посохов и могила с вещами
local last -- снаряжение секунду назад: в момент смерти игра уже начинает опустошать инвентарь

local function read_all( player )
	local r, c = {}, EX.carried( player )
	for _, list in ipairs( { c.wands, c.items, c.cards } ) do
		for _, e in ipairs( list ) do
			local it = EX.read_item( e )
			if it then r[#r+1] = it end
		end
	end
	return r
end
function EX.remember( player ) last = read_all( player ) end
function EX.forget() last = nil end

------------------------------------------------------------------ страховка

function EX.insure_price( e )
	local it = EX.read_item( e )
	return math.max( EX.INSURE.min, math.floor( EX.item_value( it ) * EX.INSURE.part * ( EX.boon( "insure" ) and 0.5 or 1 ) / 10 ) * 10 )
end

function EX.insure( player, e )
	if EX.is_insured( e ) then return false, "Этот посох уже застрахован" end
	local ok, err = EX.pay( player, EX.insure_price( e ) )
	if not ok then return false, err end
	EX.set_insured( e, true )
	EX.save()
	return true, "Посох застрахован на одну вылазку"
end

local function loose( cards, keep_perm )
	local r = {}
	for _, c in ipairs( cards ) do if ( c.perm or false ) == keep_perm then r[#r+1] = c end end
	return r
end

-- перед вылазкой: какие посохи вернутся в случае смерти (без заклинаний, кроме вечных)
function EX.note_insured( player )
	local r = {}
	for _, e in ipairs( EX.carried( player ).wands ) do
		if EX.is_insured( e ) then
			local it = EX.read_item( e )
			it.cards, it.ins = loose( it.cards, true ), nil
			r[#r+1] = it
		end
	end
	EX.profile().insured = #r > 0 and r or nil
end

-- возвращает число посохов, вернувшихся в сундук
function EX.return_insured()
	local p = EX.profile()
	local l = p.insured or {}
	for _, it in ipairs( l ) do p.stash[#p.stash+1] = it end -- даже если сундук полон
	p.insured = nil
	return #l
end

------------------------------------------------------------------ могила

local function bury( items, zone )
	local old, n0 = EX.profile().grave, 0
	local r = {}
	-- «Хранитель могил»: вещи из прежней могилы переносятся в новую
	if EX.boon( "gravekeeper" ) and old then for _, it in ipairs( old.items ) do r[#r+1] = it end; n0 = #r end
	local function add( it )
		if it.free or EX.item_value( it ) <= 0 then return end
		r[#r+1] = it
	end
	for _, it in ipairs( items ) do
		if it.ins then for _, c in ipairs( loose( it.cards, false ) ) do add( c ) end -- сам посох вернёт страховка
		else add( it ) end
	end
	EX.profile().grave = #r > 0 and { zone = n0 == #r and old and old.zone or zone, items = r } or nil
	return #r - n0
end

function EX.on_death( player )
	local p = EX.profile()
	if not p.in_raid then return "Перки тоже. Сундук, карман и золото на базе целы" end
	local now = last or read_all( player )
	local zone = EX.N( "ZONE", 1 )
	EX.stat( "kills", EX.N( "KILLS" ) )
	local buried, back = bury( now, zone ), EX.return_insured()
	EX.report_death( buried, back )
	local s = buried > 0 and TF( "Могила с вещами ({1}) ждёт в зоне: {2}", buried, EX.ZONES[zone].name ) or "Сундук, карман и золото на базе целы"
	if back > 0 then s = TF( "{1}. Страховка вернула посохов: {2}", s, back ) end
	return s
end

function EX.open_grave( z, x, y )
	local p = EX.profile()
	EX.S( "GRAVE_FOUND", 1 )
	EntityLoad( "mods/extraction/files/entities/grave.xml", x, y )
	local l = p.grave and p.grave.items or {}
	local step = math.min( 16, 380 / math.max( 1, #l ) )
	for i, it in ipairs( l ) do
		local e = EX.make_item( it, x + ( i - ( #l + 1 ) / 2 ) * step, y - 16 )
		if e then EntityAddTag( e, "ex_seen" ) -- иначе посох рассыплется на заклинания, как чужой
		else EX.profile().stash[#EX.profile().stash+1] = it end -- предмет из отключённого мода: пусть ждёт в сундуке
	end
	p.grave = nil
	EX.stat( "graves", 1 )
	EX.save()
	EX.spawn_wave( z, x, y - 20, 2 )
	GamePrintImportant( "Твоя могила", "Забери вещи и вынеси их на базу" )
end
