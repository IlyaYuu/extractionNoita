-- Разделы базы. Каждый рисует себя в области x, y, w, h; изменения откладываются через act() до конца кадра.
local C, D, INV = UI.C, UI.DIR, UI.INV
local function T( s ) return GameTextGetTranslatedOrNot( s or "" ) end

local todo, todo_sfx
local function act( f, sfx ) todo, todo_sfx = f, sfx end
function UI.run()
	if not todo then return end
	local f, sfx = todo, todo_sfx
	todo, todo_sfx = nil, nil
	local ok, note = f()
	if note then UI.say( note, ok and true or false ) elseif ok == false then UI.sound( "ui", "ui/item_move_denied" ) end
	if ok then
		if sfx == "buy" then UI.sound( "event_cues", "event_cues/shop_item/create" ) else UI.sound( "ui", "ui/" .. ( sfx or "item_move_success" ) ) end
	end
end
UI.act = act
-- подпись при успехе, иначе причина отказа
local function pass( note, ok, err ) if ok then return ok, note end return ok, err end

local function raids_word( n ) return EX.plural( n, "вылазка", "вылазки", "вылазок" ) end
function UI.mmss( t ) return string.format( "%d:%02d", math.floor( t / 60 ), t % 60 ) end

-- снимок того, что при себе: списки { e, it }
function UI.bag( player )
	local c, r = EX.carried( player ), {}
	for k, list in pairs( c ) do
		r[k] = {}
		for _, e in ipairs( list ) do r[k][#r[k]+1] = { e = e, it = EX.read_item( e ) } end
	end
	return r
end

------------------------------------------------------------------ стопки, фильтры, сортировка

local RANK = { wand = 1, potion = 2, pouch = 2, item = 2, card = 3 }
local SORT = { "тип", "уровень", "цена", "имя" }
local cur_sort = 1
local function sort_key( it, name )
	local r, a = RANK[it.kind] or 2, it.kind == "card" and EX.action( it.id )
	local l = a and EX.spell_level( it.id ) or 0
	if cur_sort == 1 then return string.format( "%d%d%02d%s", r, a and a.type or 0, 10 - l, name )
	elseif cur_sort == 2 then return string.format( "%d%02d%s", r, 10 - l, name )
	elseif cur_sort == 3 then return string.format( "%08d%s", 1e7 - math.floor( EX.item_value( it ) ), name ) end
	return r .. name
end

-- одинаковые заклинания собираются в стопку: { it, all = { исходные записи } }
local function stacks( list, keep )
	local by, r = {}, {}
	for _, s in ipairs( list ) do
		local it = s.it
		if it and ( not keep or keep( it ) ) then
			local k = it.kind == "card" and it.id .. "|" .. tostring( it.uses ) .. "|" .. tostring( it.free ) .. ( s.w and "|w" or "" )
			local g = k and by[k]
			if not g then
				g = { it = it, all = {}, k = sort_key( it, EX.item_name( it ) ) .. ( k or "" ) }
				r[#r+1] = g
				if k then by[k] = g end
			end
			g.all[#g.all+1] = s
		end
	end
	table.sort( r, function( a, b ) if a.k ~= b.k then return a.k < b.k end return tostring( a.it ) < tostring( b.it ) end )
	return r
end
UI.stacks = stacks

local function stash_list() local r = {}; for _, it in ipairs( EX.profile().stash ) do r[#r+1] = { it = it } end; return r end
local function stash_index( it ) for i, v in ipairs( EX.profile().stash ) do if v == it then return i end end end

local KINDS = { "Все", "Посохи", "Заклинания", "Прочее" }
local function kind_keep( f )
	if f == 2 then return function( it ) return it.kind == "wand" end
	elseif f == 3 then return function( it ) return it.kind == "card" end
	elseif f == 4 then return function( it ) return it.kind ~= "wand" and it.kind ~= "card" end end
end
local SHORT = { "Все", "Снаряды", "Модиф.", "Мульти", "Иное" }
local SPELLS = { "Все", "Снаряды", "Модификаторы", "Мультикасты", "Остальные" }
local function spell_keep( f )
	if f == 1 then return nil end
	return function( it )
		local a = EX.action( it.id )
		local t = a and a.type or 5
		if f == 2 then return t <= 1 elseif f == 3 then return t == 2 elseif f == 4 then return t == 3 end
		return t > 3
	end
end

local function sort_button( x, y )
	if UI.btn( "sort", x, y, 70, 15, { label = SORT[cur_sort], icon = D .. "down.png", kind = "card", c = C.dim, tip = { { s = TF( "Порядок: {1}", SORT[cur_sort] ) }, { s = "Нажми, чтобы сменить", c = C.dim } } } ) then
		cur_sort = cur_sort % #SORT + 1
	end
end

local function label( x, y, s, c ) return UI.text( x, y, s, c or C.dim ) end

------------------------------------------------------------------ 1. снаряжение: слева то, что на тебе, справа сундук

local stash_filter, spell_filter = 1, 1
local focus -- посох, чьи характеристики показаны
local WHERE = { stash = "в сундук", bag = "в сумку", wand = "взять в руки", item = "взять с собой" }

-- общий приёмник: место t
local function drop_to( player, t )
	return function( d )
		local ok, why = EX.can_move( player, d.ref, t )
		if not ok then return nil, why end
		return function() act( function() return EX.move_all( player, d.all, t ) end ) end
	end
end
UI.drop_to = drop_to
local function quick( player )
	return function( list ) act( function() return EX.move_all( player, list, EX.quick_target( list[1] ) ) end ) end
end
UI.quick = quick

local HINT = { { "ЛКМ", "взять и перетащить" }, { "ПКМ", "сразу в сундук" } }

-- ячейки сумки или рук: list - снимок UI.bag, k - вид места
local function own_cells( player, key, k, list, cap, cols, x, y, sel, tap, hint )
	local by, at = {}, EX.places( player, k )
	for _, s in ipairs( list ) do by[s.e] = s.it or false end
	for i = 0, cap - 1 do
		local cx, cy, e = x + ( i % cols ) * 21, y + math.floor( i / cols ) * 21, at[i]
		local it = e and by[e]
		UI.cell( key .. i, cx, cy, { it = it or nil, q = e and it == false, ref = it and { k = k, i = i, e = e, it = it } or nil, drop = drop_to( player, { k = k, i = i } ), quick = tap or quick( player ), tap = tap, hint = hint or HINT,
			sel = e and sel == e, tip = e and it == false and { { s = "Этот предмет нельзя убрать", c = C.bad } } or nil } )
	end
end
UI.own_cells = own_cells

-- строка характеристик посоха
local function wand_line( x, y, step, it )
	for i, st in ipairs( UI.wand_stats( it ) ) do
		local cx, cy = x + ( ( i - 1 ) % 4 ) * step, y + math.floor( ( i - 1 ) / 4 ) * 11
		UI.img( cx, cy + 2, INV .. st[1] .. ".png", { z = 20 } )
		UI.text( cx + 11, cy, st[3], st[4] or C.text )
		local _, _, hov = UI.hit( "ws" .. i, cx, cy, step - 4, 11 )
		if hov then UI.tip( cx, cy, step - 4, 11, { { s = st[2] } } ) end
	end
end

local function page_loadout( player, x, y, w, h, bag )
	local p = EX.profile()
	local wands, at = {}, EX.places( player, "wand" )
	for _, s in ipairs( bag.wands ) do wands[s.e] = s.it end

	-- посохи: значок, за ним ячейки; длинный посох занимает несколько строк
	local COLS, ROWS, lines, alive = 13, 5, {}, false
	for i = 0, 3 do
		local e = at[i]
		local ws = e and EX.wand_slots( e )
		local n = ws and #ws.perms + ws.cap or 0
		if e and e == focus then alive = true end
		for l = 0, math.max( 0, math.ceil( n / COLS ) - 1 ) do lines[#lines+1] = { i = i, e = e, ws = ws, l = l, n = n } end
	end
	if not alive then focus = at[0] or at[1] or at[2] or at[3] end
	label( x, y, "Посохи" )
	UI.text( x + 299, y, "заклинания внутри", C.off, { al = "r" } )
	local off = UI.scroller( "wands", x, y + 13, 299, ROWS * 23, #lines, ROWS )
	for k = off + 1, math.min( #lines, off + ROWS ) do
		local ln, ly = lines[k], y + 13 + ( k - 1 - off ) * 23
		local e, it = ln.e, ln.e and wands[ln.e]
		if ln.l == 0 or k == off + 1 then
			local ref = e and it and { k = "wand", i = ln.i, e = e, it = it }
			-- на значок посоха можно бросить и посох, и заклинание
			local to_wand = drop_to( player, { k = "wand", i = ln.i } )
			local _, _, hov = UI.cell( "w" .. ln.i, x, ly, { it = it, ref = ref, sel = e and e == focus, quick = quick( player ), hint = HINT,
				drop = function( d ) if d.it.kind == "card" and e then return drop_to( player, { k = "slot", w = e } )( d ) end return to_wand( d ) end } )
			if hov and e then focus = e end
		end
		if not e then UI.text( x + 28, ly + 5, "пусто: перетащи сюда посох", C.off )
		else
			UI.rect( x + 22, ly + 9, 3, 1, C.dim, 1, 40 )
			for c = 0, math.min( COLS, ln.n - ln.l * COLS ) - 1 do
				local cx, s = x + 26 + c * 21, ln.l * COLS + c - #ln.ws.perms
				local _, hov
				if s < 0 then
					local perm = ln.ws.perms[s + #ln.ws.perms + 1]
					_, _, hov = UI.cell( "wp" .. ln.i .. "_" .. s, cx, ly, { it = perm.it, note = { s = "Срабатывает при каждом выстреле, вынуть нельзя", c = C.gold } } )
					UI.img( cx, ly, INV .. "item_bg_purchase_2.png", { z = 21 } )
				else
					local q = ln.ws.slots[s]
					_, _, hov = UI.cell( "ws" .. ln.i .. "_" .. s, cx, ly, { it = q and q.it, ref = q and { k = "slot", w = e, i = s, e = q.e, it = q.it }, drop = drop_to( player, { k = "slot", w = e, i = s } ), quick = quick( player ), hint = HINT } )
				end
				if hov then focus = e end
			end
		end
	end

	UI.panel( x, y + 130, 310, 29, "card" )
	local fit = focus and wands[focus]
	if fit then wand_line( x + 8, y + 134, 76, fit ) else UI.text( x + 155, y + 139, "Ты без посоха: перетащи его из сундука", C.bad, { al = "c" } ) end

	label( x, y + 164, TF( "Сумка заклинаний {1}/16", #bag.cards ) )
	own_cells( player, "b", "bag", bag.cards, 16, 8, x, y + 176 )
	label( x + 184, y + 164, "Предметы" )
	own_cells( player, "it", "item", bag.items, 4, 4, x + 184, y + 176 )
	UI.cell( "pocket", x + 184, y + 197, { it = p.pocket, ref = p.pocket and { k = "pocket", it = p.pocket }, drop = drop_to( player, { k = "pocket" } ), quick = quick( player ), hint = { HINT[1], { "ПКМ", "достать в сумку" } }, tip = { { s = "Карман", c = C.good }, { s = "Одно заклинание, которое останется у тебя после смерти" } } } )
	UI.text( x + 209, y + 197, "Карман", C.good ); label( x + 209, y + 207, "не пропадёт при смерти" )

	if UI.btn( "all", x, y + 224, 168, 16, { label = "Сумку - в сундук", why = #bag.cards == 0 and "В сумке пусто" or nil } ) then act( function() return EX.store_cards( player ) end ) end
	local fn = focus and EX.wand_slots( focus ).n or 0
	if UI.btn( "clear", x + 184, y + 224, 126, 16, { label = "Разобрать посох", why = fn == 0 and "Посох пуст" or nil, tip = { { s = "Вынуть все заклинания из выбранного посоха" } } } ) then act( function() return EX.wand_clear( player, focus ) end, "item_remove" ) end

	-- сундук
	local x2, size = x + 324, EX.stash_size()
	UI.zone( x2, y, 216, 240, drop_to( player, { k = "stash" } ), function() return "в сундук" end )
	label( x2, y, "Сундук" )
	UI.text( x2 + 210, y, #p.stash .. "/" .. size, #p.stash >= size and C.bad or C.text, { al = "r" } )
	UI.bar( x2 + 44, y + 4, 126, 3, #p.stash / size, #p.stash >= size and C.bad or C.gold )
	stash_filter = UI.tabs( "sf", x2, y + 13, KINDS, stash_filter )
	local top, rows, keep = y + 33, 9, kind_keep( stash_filter )
	if stash_filter == 3 then
		spell_filter = UI.tabs( "sp", x2, y + 30, SHORT, spell_filter )
		top, rows = y + 50, 8
		local sk = spell_keep( spell_filter )
		keep = function( it ) return it.kind == "card" and ( not sk or sk( it ) ) end
	end
	local list = stacks( stash_list(), keep )
	local free = stash_filter == 1 and math.max( 0, size - #p.stash ) or 0
	UI.grid( "stash", x2, top, 10, rows, #list + free, 21, 21, function( i, cx, cy )
		local g = list[i]
		if not g then return UI.cell( nil, cx, cy, {} ) end
		local all = {}
		for n, s in ipairs( g.all ) do all[n] = { k = "stash", it = s.it } end
		local hint = { HINT[1], { "ПКМ", ( g.it.kind == "card" and "в сумку" or "взять с собой" ) } }
		if #all > 1 then hint[3] = { "Shift", TF( "вся стопка: {1}", #all ) } end
		UI.cell( "s" .. i, cx, cy, { it = g.it, n = #all, ref = all[1], all = all, quick = quick( player ), hint = hint } )
	end )
	if #list == 0 and stash_filter > 1 then UI.text( x2 + 105, top + 30, "Здесь пусто", C.off, { al = "c" } ) end
	label( x2, y + 228, "Порядок" ); sort_button( x2 + 140, y + 225 )
end

------------------------------------------------------------------ 2. торговец

local sell_tab = 1
-- строка товара: ячейка, название, цена; ref делает её перетаскиваемой
function UI.lot( key, x, y, w, it, name, price, gold, icon, tip, ref, buy )
	local l, r, hov = UI.hit( key, x, y, w, 22 )
	local o = { ref = ref, tap = buy, quick = buy }
	if ref then UI.grab( key, x + 1, y + 1, o, l, r, hov ) elseif l and buy then UI.click(); buy() end
	UI.panel( x, y, w, 22, hov and not UI.drag and "card_h" or "card", 40 )
	UI.cell( nil, x + 1, y + 1, { it = it, icon = icon, off = o.off } )
	local pw = UI.price( x + w - 7, y + 6, price, gold >= price, "r" )
	UI.text( x + 26, y + 6, UI.fit( name, w - 38 - pw ), hov and C.white or C.text )
	if hov then UI.tip( x, y, w, 22, it and UI.item_tip( it, { { "ЛКМ", TF( "купить за {1}", price ) }, ref and { "Тащи", "к своим вещам" } or nil }, gold < price and { s = TF( "Не хватает золота: ещё {1}", price - gold ), c = C.bad } or nil ) or tip ) end
	return l
end

local function sell( player, list )
	local price, sum = EX.item_price( list[1].it ), 0
	if price == 0 then UI.say( "Торговцу это не нужно", false ); return end
	act( function()
		for _, s in ipairs( list ) do
			if s.k == "stash" then if EX.sell( player, stash_index( s.it ) ) then sum = sum + price end
			elseif EntityGetIsAlive( s.e ) and EX.sell_carried( player, s.e ) then sum = sum + price end
		end
		return sum > 0, TF( "Продано за {1}", sum )
	end, "buy" )
end

local function page_shop( player, x, y, w, h, bag )
	local p, gold, W1, x2 = EX.profile(), EX.get_gold( player ), 244, x + 270
	local function mine( d ) return d.ref.k == "stash" or d.ref.k == "bag" or d.ref.k == "wand" or d.ref.k == "item" end
	UI.zone( x, y, W1, 240, function( d )
		if not mine( d ) then return nil end
		if EX.item_price( d.it ) == 0 then return nil, "Торговцу это не нужно" end
		return function() sell( player, d.all ) end
	end, function( d ) return TF( "продать за {1}", EX.item_price( d.it ) * #d.all ) end )
	UI.zone( x2, y, w - 270, 240, function( d )
		if d.ref.k ~= "shop" then return nil end
		if gold < d.ref.price then return nil, "Не хватает золота" end
		return d.ref.buy
	end, function( d ) return TF( "купить за {1}", d.ref.price ) end )

	UI.text( x, y, "Товар торговца", C.gold ); UI.text( x + W1, y, "новый после вылазки", C.off, { al = "r" } )
	UI.grid( "shop", x, y + 13, 1, 7, #p.shop, W1 - 8, 23, function( i, cx, cy )
		local lot = p.shop[i]
		local price = EX.lot_price( p.shop, lot )
		local buy = function() act( function() return EX.buy( player, p.shop, i ) end, "buy" ) end
		UI.lot( "lot" .. i, cx, cy, W1 - 8, lot.it, EX.item_name( lot.it ), price, gold, nil, nil, { k = "shop", it = lot.it, price = price, buy = buy }, buy )
	end )
	if #p.shop == 0 then UI.text( x + W1 / 2, y + 60, "Всё распродано", C.off, { al = "c" } ) end
	if UI.btn( "reroll", x, y + 178, W1 - 8, 17, { label = "Новый товар сейчас", price = EX.SHOP.reroll_price, gold = gold } ) then act( function() return EX.reroll_shop( player ) end, "buy" ) end
	label( x, y + 202, "Вернуть проданное (до вылазки)" )
	for i = 1, EX.SHOP.buyback do
		local lot, cx = p.buyback[i], x + ( i - 1 ) * 21
		if not lot then UI.cell( nil, cx, y + 214, {} )
		else
			local buy = function() act( function() return EX.buy( player, p.buyback, i ) end, "buy" ) end
			UI.cell( "bb" .. i, cx, y + 214, { it = lot.it, hint = { { "ЛКМ", TF( "вернуть за {1}", lot.price ) } }, off = gold < lot.price, ref = { k = "shop", it = lot.it, price = lot.price, buy = buy }, tap = buy, quick = buy } )
		end
	end

	UI.text( x2, y, "Твои вещи", C.gold ); UI.text( x2 + 264, y, "под вещью - сколько дадут", C.off, { al = "r" } )
	sell_tab = UI.tabs( "st", x2, y + 13, { "Из сундука", "При себе" }, sell_tab )
	sort_button( x2 + 194, y + 13 )
	local src = {}
	if sell_tab == 1 then for _, s in ipairs( stash_list() ) do src[#src+1] = { k = "stash", it = s.it } end
	else for k, name in pairs( { wand = "wands", item = "items", bag = "cards" } ) do for _, s in ipairs( bag[name] ) do src[#src+1] = { k = k, e = s.e, it = s.it } end end end
	local list = stacks( src )
	UI.grid( "sell", x2, y + 34, 11, 7, #list, 24, 29, function( i, cx, cy )
		local g = list[i]
		local price, n = EX.item_price( g.it ), #g.all
		local hint = price > 0 and { { "ЛКМ", TF( "продать за {1}", price ) }, { "Тащи", "на прилавок" } } or nil
		if hint and n > 1 then hint[3] = { "Shift", TF( "вся стопка: {1} за {2}", n, price * n ) } end
		local go = function( l ) sell( player, l ) end
		UI.cell( "sl" .. i, cx, cy, { it = g.it, n = n, off = price == 0, hint = hint, ref = g.all[1], all = g.all, tap = go, quick = go, note = price == 0 and { s = "Торговцу это не нужно", c = C.bad } or nil } )
		UI.text( cx + 10, cy + 21, price, price > 0 and C.gold or C.off, { font = UI.NUM, al = "c" } )
	end )
	if #list == 0 then UI.text( x2 + 132, y + 60, "Продавать нечего", C.off, { al = "c" } ) end
end

------------------------------------------------------------------ 3. верстак

local bench = { pick = 1, tab = 1 }

local function no_wand( x, y, w )
	UI.icon( x + w / 2 - 16, y + 80, D .. "i_bench.png", 32, { k = 2, a = 0.5 } )
	UI.text( x + w / 2, y + 122, "Возьми посох в разделе «Снаряжение»", C.dim, { al = "c" } )
end

local function bench_upgrades( player, x, y, w, wand, it )
	local gold = EX.get_gold( player )
	for i, u in ipairs( EX.BENCH ) do
		local cx, cy = x + ( ( i - 1 ) % 2 ) * 272, y + math.floor( ( i - 1 ) / 2 ) * 45
		local price, _, now, nxt = EX.bench_offer( wand, u )
		UI.panel( cx, cy, 268, 41, "card" )
		UI.icon( cx + 7, cy + 6, INV .. u.icon .. ".png", 10, { c = price and C.gold or C.off } )
		UI.text( cx + 22, cy + 5, u.name )
		local tw = UI.text( cx + 22, cy + 22, now, price and C.dim or C.good )
		if price then
			UI.img( cx + 26 + tw, cy + 24, D .. "next.png", { c = C.gold } )
			UI.text( cx + 38 + tw, cy + 22, nxt, C.good )
			if UI.btn( "up" .. i, cx + 204, cy + 20, 58, 16, { price = price, gold = gold } ) then act( function() return pass( TR( u.name ) .. ": " .. nxt, EX.bench_upgrade( player, wand, u ) ) end, "buy" ) end
		else UI.text( cx + 260, cy + 22, "предел", C.off, { al = "r" } ) end
	end
	local cy = y + 139
	UI.panel( x, cy, w, 41, "card" )
	UI.icon( x + 7, cy + 6, D .. "shield.png", 10 )
	UI.text( x + 22, cy + 5, "Страховка на одну вылазку" )
	label( x + 22, cy + 18, "Погибнешь - посох вернётся в сундук с улучшениями," )
	label( x + 22, cy + 28, "а его заклинания будут ждать в могиле" )
	if EX.is_insured( wand ) then
		UI.icon( x + w - 94, cy + 16, D .. "check.png", 9, { c = C.good } ); UI.text( x + w - 82, cy + 15, "застрахован", C.good )
	elseif UI.btn( "insure", x + w - 108, cy + 12, 102, 17, { label = "Взять", price = EX.insure_price( wand ), gold = gold } ) then act( function() return EX.insure( player, wand ) end, "buy" ) end
end

local function spell_names( ids )
	local r = {}
	for _, s in ipairs( ids ) do local a = EX.action( s ); r[#r+1] = a and T( a.name ) or s end
	return table.concat( r, ", " )
end

local function bench_blueprints( player, x, y, w, wand )
	local list = EX.profile().blueprints
	local ws = EX.wand_slots( wand )
	if UI.btn( "savebp", x, y, 170, 16, { label = TF( "Запомнить этот посох {1}/{2}", #list, EX.BLUEPRINTS.max ), why = ws.n == 0 and "Посох пуст" or #list >= EX.BLUEPRINTS.max and TF( "Чертежей уже {1}, сотри лишний", EX.BLUEPRINTS.max ) or nil } ) then act( function() return EX.save_blueprint( wand ) end ) end
	label( x + 180, y + 3, "потом такой же посох соберётся одной кнопкой" )
	y = y + 21
	if #list == 0 then UI.text( x + w / 2, y + 50, "Чертежей пока нет", C.off, { al = "c" } ); return end
	for i, ids in ipairs( list ) do
		local cy = y + ( i - 1 ) * 28
		local plan = EX.blueprint_plan( player, wand, ids )
		local lack = {}
		for _, s in ipairs( plan.missing ) do lack[s] = ( lack[s] or 0 ) + 1 end
		local _, _, hov = UI.hit( "bp" .. i, x, cy, 440, 26 )
		UI.panel( x, cy, w, 26, hov and "card_h" or "card" )
		for n, s in ipairs( ids ) do
			if n > 17 then UI.text( x + 364, cy + 8, "+" .. #ids - 17, C.dim ); break end
			local miss = ( lack[s] or 0 ) > 0
			if miss then lack[s] = lack[s] - 1 end
			UI.cell( nil, x + 4 + ( n - 1 ) * 21, cy + 3, { it = { kind = "card", id = s }, off = miss } )
		end
		local full = #plan.missing == 0 and plan.no_room == 0
		if full then UI.text( x + 384, cy + 8, "всё есть", C.good )
		else UI.text( x + 384, cy + 8, #plan.missing > 0 and TF( "нет {1}", #plan.missing ) or "мало ячеек", C.orange ) end
		if hov then
			local t = { { s = spell_names( ids ) } }
			if #plan.missing > 0 then t[#t+1] = { s = TF( "Не хватает: {1}", spell_names( plan.missing ) ), c = C.orange } end
			if plan.no_room > 0 then t[#t+1] = { s = TF( "Не поместятся, мало ячеек: {1}", plan.no_room ), c = C.orange } end
			UI.tip( x, cy, 440, 26, t )
		end
		if UI.btn( "bpgo" .. i, x + w - 90, cy + 5, 62, 17, { label = "Собрать", kind = full and "ok" or "btn", why = #plan.use == 0 and "Нет ни одного нужного заклинания" or nil } ) then act( function() return EX.build_blueprint( player, wand, ids ) end, "item_equipped" ) end
		if UI.btn( "bpx" .. i, x + w - 24, cy + 5, 18, 17, { icon = D .. "close.png", ic = C.bad, tip = { { s = "Стереть чертёж" } } } ) then act( function() return pass( "Чертёж стёрт", EX.delete_blueprint( i ) ) end, "item_remove" ) end
	end
end

local function page_bench( player, x, y, w, h, bag )
	if #bag.wands == 0 then return no_wand( x, y, w ) end
	bench.pick = math.min( bench.pick, #bag.wands )
	label( x, y + 5, "Посох" )
	for i, s in ipairs( bag.wands ) do
		if UI.cell( "bw" .. i, x + 36 + ( i - 1 ) * 21, y, { it = s.it, sel = i == bench.pick, hint = i ~= bench.pick and { { "ЛКМ", "выбрать" } } or nil } ) then bench.pick = i end
	end
	local s = bag.wands[bench.pick]
	wand_line( x + 150, y - 1, 98, s.it )
	UI.rect( x, y + 26, w, 1, { 0.24, 0.18, 0.16 }, 1, 40 )
	if bench.tab == 2 then bench_blueprints( player, x, y + 32, w, s.e ) else bench_upgrades( player, x, y + 32, w, s.e, s.it ) end
end

------------------------------------------------------------------ 4. слияние

local merge = { sel = {}, filter = 1, last = nil }

local function page_merge( player, x, y, w, h )
	local need, pool = EX.MERGE.count, EX.merge_pool( player )
	local list, on = {}, {}
	for _, key in ipairs( merge.sel ) do for _, s in ipairs( pool ) do if s.key == key then list[#list+1] = s; on[key] = true end end end
	if #list ~= #merge.sel then merge.sel = {}; for _, s in ipairs( list ) do merge.sel[#merge.sel+1] = s.key end end

	UI.panel( x, y, w, 62, "card" )
	local cx = x + 16
	for i = 1, need do
		local s = list[i]
		UI.cell( "ms" .. i, cx, y + 12, { it = s and s.it, lvl = s and EX.spell_level( s.it.id ), hint = { { "ЛКМ", "убрать" } }, ref = s and { k = "merged", it = s.it, key = s.key }, tap = function() table.remove( merge.sel, i ) end, quick = function() table.remove( merge.sel, i ) end,
			drop = function( d )
				if d.ref.k ~= "merge" or not d.ref.key then return nil end
				return function() if s then merge.sel[i] = d.ref.key else merge.sel[#merge.sel+1] = d.ref.key end merge.last = nil end
			end } )
		cx = cx + 20
		if i < need then UI.img( cx + 4, y + 19, D .. "plus.png", { c = C.dim } ); cx = cx + 13 end
	end
	UI.arrow( cx + 9, y + 18, 1, 0, #list == need and C.gold or C.off )
	cx = cx + 28
	if #list == need then
		local l = EX.merge_level( list )
		local q = UI.rarity_of( l )
		UI.cell( nil, cx, y + 12, { q = true } )
		UI.text( cx + 28, y + 10, "случайное заклинание" )
		UI.text( cx + 28, y + 22, TF( "уровень {1}, {2}", l, q[1] ), q[2] )
	elseif merge.last then
		UI.cell( "mlast", cx, y + 12, { it = merge.last } )
		UI.text( cx + 28, y + 10, "получилось:", C.dim )
		UI.text( cx + 28, y + 22, UI.fit( EX.item_name( merge.last ), 150 ), UI.rarity( merge.last.id )[2] )
	else
		UI.cell( nil, cx, y + 12, {} )
		UI.text( cx + 28, y + 10, TF( "{1} заклинания превратятся", need ), C.dim )
		UI.text( cx + 28, y + 22, "в одно уровнем выше", C.dim )
	end
	local loose = {}
	for _, s in ipairs( pool ) do if not s.w then loose[#loose+1] = s end end
	if UI.btn( "auto", x + 16, y + 40, 116, 16, { label = "Взять самые слабые", why = #loose < need and TF( "Нужно хотя бы {1} заклинания вне посохов", need ) or nil } ) then
		local r = {}
		for _, s in ipairs( loose ) do r[#r+1] = { s.key, EX.spell_level( s.it.id ), EX.item_value( s.it ) } end
		table.sort( r, function( a, b ) if a[2] ~= b[2] then return a[2] < b[2] end if a[3] ~= b[3] then return a[3] < b[3] end return tostring( a[1] ) < tostring( b[1] ) end )
		merge.sel, merge.last = {}, nil
		for i = 1, need do merge.sel[i] = r[i][1] end
	end
	if UI.btn( "merge", x + 136, y + 40, 96, 16, { label = "Слить", kind = "ok", why = #list < need and TF( "Выбери ещё {1}", need - #list ) or nil } ) then
		act( function()
			local ok, note, it = EX.merge( player, list )
			if ok then merge.sel, merge.last = {}, it end
			return ok, note
		end, "item_equipped" )
	end

	UI.zone( x, y + 69, w, h - 72, function( d ) if d.ref.k == "merged" then return function() for n, key in ipairs( merge.sel ) do if key == d.ref.key then table.remove( merge.sel, n ); break end end end end end, function() return "убрать" end )
	merge.filter = UI.tabs( "mf", x, y + 69, SPELLS, merge.filter )
	sort_button( x + w - 72, y + 69 )
	local gs = stacks( pool, spell_keep( merge.filter ) )
	UI.grid( "mpool", x, y + 89, 25, 6, #gs, 21, 21, function( i, gx, gy )
		local g = gs[i]
		local free
		local left, refs = 0, {}
		for _, s in ipairs( g.all ) do if not on[s.key] then left = left + 1; refs[#refs+1] = s; if not free or not s.e then free = s end end end
		local add = function()
			if not free then UI.say( "Все такие заклинания уже добавлены", false )
			elseif #list >= need then UI.say( TF( "Уже выбрано {1}", need ), false )
			else merge.sel[#merge.sel+1] = free.key; merge.last = nil; UI.click() end
		end
		UI.cell( "mp" .. i, gx, gy, { it = g.it, n = left, off = left == 0, sel = left < #g.all, lvl = EX.spell_level( g.it.id ), hint = { { "ЛКМ", left > 0 and "добавить или перетащить" or "уже добавлено" } }, ref = { k = "merge", it = g.it, key = free and free.key }, tap = add, quick = add,
			note = g.all[1].w and { s = "Сейчас в посохе. При слиянии вынется само", c = C.orange } or nil } )
		if g.all[1].w then UI.img( gx - 1, gy - 1, D .. "dot.png", { c = C.orange, z = 20 } ) end
	end )
	if #loose < #pool then UI.img( x, y + h - 9, D .. "dot.png", { c = C.orange } ); UI.text( x + 9, y + h - 12, "сейчас в посохе", C.off ) end
	if #pool == 0 then UI.text( x + w / 2, y + 120, "Нет заклинаний: принеси их из вылазки", C.off, { al = "c" } )
	elseif #gs == 0 then UI.text( x + w / 2, y + 120, "Таких заклинаний нет", C.off, { al = "c" } ) end
end

------------------------------------------------------------------ 5. перки

local perk_sel, perk_tab = nil, 1
local function perk_kind( c ) return c.own and 1 or string.sub( EX.perk_data( c.id ).ui_icon, 1, 5 ) == "mods/" and 3 or 2 end

local function page_perks( player, x, y, w, h )
	local p, P, gold = EX.profile(), EX.PERKS, EX.get_gold( player )
	label( x, y, TF( "Действуют {1} из {2}", #p.perks, EX.perk_slots() ) )
	local show
	local n = EX.perk_slots()
	local pw = n > 4 and 38 or 48
	for i = 1, n do
		local a = p.perks[i]
		local d = a and EX.perk_data( a.id )
		local cx = x + ( i - 1 ) * pw
		UI.panel( cx, y + 12, pw - 4, 38, "card" )
		if d then
			local l, _, hov = UI.cell( "pa" .. i, cx + pw / 2 - 12, y + 14, { icon = d.ui_icon } )
			UI.pips( cx + pw / 2 - 12, y + 41, a.left, P.raids, C.good )
			if l then perk_sel = a.id end
			if hov then show = a.id end
		else UI.cell( nil, cx + pw / 2 - 12, y + 14, {} ) end
	end
	local list, all = {}, {}
	for _, c in ipairs( P.list ) do if EX.perk_data( c.id ) then all[#all+1] = c; if perk_kind( c ) == perk_tab then list[#list+1] = c end end end
	table.sort( list, function( a, b ) if a.price ~= b.price then return a.price > b.price end return a.id < b.id end )
	perk_tab = UI.tabs( "pt", x, y + 56, { "Для вылазок", "Обычные", "Из модов" }, perk_tab )
	UI.grid( "perks" .. perk_tab, x, y + 76, 8, 4, #list, 24, 32, function( i, cx, cy )
		local c = list[i]
		local d, a = EX.perk_data( c.id ), EX.active_perk( c.id )
		local l, _, hov = UI.cell( "pk" .. i, cx, cy, { icon = d.ui_icon, sel = perk_sel == c.id, off = not a and gold < c.price } )
		if a then UI.img( cx + 13, cy + 13, D .. "check.png", { c = C.good, z = 21 } ) end
		UI.text( cx + 10, cy + 21, c.price, gold >= c.price and C.gold or C.bad, { font = UI.NUM, al = "c" } )
		if l then perk_sel = c.id end
		if hov then show = c.id end
	end )
	if #list == 0 then UI.text( x + 96, y + 100, "Нет подходящих модов", C.off, { al = "c" } ) end
	label( x, y + h - 12, "Смерть забирает перки", C.off )

	show = show or perk_sel or all[1].id
	local cfg
	for _, c in ipairs( all ) do if c.id == show then cfg = c end end
	local d, a, x2 = EX.perk_data( show ), EX.active_perk( show ), x + 206
	UI.panel( x2, y, w - 206, h, "card" )
	UI.icon( x2 + 10, y + 10, d.ui_icon, 32, { k = 2 } )
	local yy = y + 12
	for _, l in ipairs( UI.wrap( T( d.ui_name ), w - 266 ) ) do UI.text( x2 + 50, yy, l, C.gold ); yy = yy + 11 end
	UI.text( x2 + 50, yy + 1, a and TF( "осталось: {1}", raids_word( a.left ) ) or TF( "на {1}", raids_word( P.raids ) ), a and C.good or C.dim )
	UI.para( x2 + 10, y + 54, w - 226, T( d.ui_description ), C.text, 12 )
	local ok, why = EX.perk_offer( show )
	if UI.btn( "perkbuy", x2 + 10, y + h - 28, w - 226, 19, { label = a and "Продлить" or "Взять", price = cfg.price, gold = gold, kind = "ok", why = not ok and why or nil } ) then act( function() return pass( "Перк действует", EX.buy_perk( player, show ) ) end, "buy" ) end
	if not ok then UI.text( x2 + ( w - 206 ) / 2, y + h - 42, why, C.orange, { al = "c" } ) end
end

------------------------------------------------------------------ 6. улучшения

local ask_reset = false

local function page_upgrade( player, x, y, w, h )
	local p, gold = EX.profile(), EX.get_gold( player )
	label( x, y, "Остаются навсегда, даже после смерти" )
	local function card( cx, icon, title, cfg, key, now, nxt )
		UI.panel( cx, y + 14, 266, 86, "card" )
		UI.icon( cx + 10, y + 22, icon, 28, { k = 2 } )
		UI.text( cx + 48, y + 21, title, C.gold )
		UI.pips( cx + 48, y + 35, p[key], cfg.max_level, C.good )
		local tw = UI.text( cx + 10, y + 58, now )
		if p[key] >= cfg.max_level then UI.text( cx + 256, y + 58, "предел", C.good, { al = "r" } ); return end
		UI.img( cx + 15 + tw, y + 60, D .. "next.png", { c = C.gold } )
		UI.text( cx + 28 + tw, y + 58, nxt, C.good )
		local price = cfg.price * ( p[key] + 1 )
		if UI.btn( "u" .. key, cx + 10, y + 75, 246, 18, { label = "Улучшить", price = price, gold = gold, kind = "ok" } ) then
			act( function()
				local ok, err = EX.pay( player, price )
				if not ok then return false, err end
				p[key] = p[key] + 1
				EX.save()
				EX.set_health( player, true )
				return true, TR( title ) .. ": " .. nxt
			end, "buy" )
		end
	end
	local hp = ( EX.HEALTH.base + p.hp * EX.HEALTH.per_level ) * 25
	card( x, D .. "i_upgrade.png", "Здоровье", EX.HEALTH, "hp", math.floor( hp + 0.5 ), math.floor( hp + EX.HEALTH.per_level * 25 + 0.5 ) )
	card( x + 274, D .. "i_stash.png", "Сундук", EX.STASH, "slots", TF( "{1} мест", EX.stash_size() ), TF( "{1} мест", EX.stash_size() + EX.STASH.slots_per_level ) )

	UI.panel( x, y + 116, w, 90, "card" )
	UI.text( x + 10, y + 122, "Прогресс", C.gold )
	if ask_reset then
		UI.para( x + 10, y + 136, w - 20, "Обнулится всё: золото, вещи, улучшения, зоны, журнал. Нынешний прогресс отложится, и его можно будет вернуть здесь же.", C.bad )
		if UI.btn( "resetyes", x + 250, y + 182, 150, 18, { label = "Да, начать сначала", kind = "bad" } ) then ask_reset = false; act( function() EX.start_over( player ); return true, "Всё начато сначала" end ) end
		if UI.btn( "resetno", x + 10, y + 182, 90, 18, { label = "Отмена" } ) then ask_reset = false end
	else
		UI.para( x + 10, y + 136, w - 20, TF( "Можно начать с нуля: нынешний прогресс не удалится, а отложится.{1}", ( EX.has_previous() and " Отложенный прогресс уже есть: новый сброс его заменит." or "" ) ), C.dim )
		if UI.btn( "reset", x + 10, y + 182, 150, 18, { label = "Начать всё сначала" } ) then ask_reset = true end
		if EX.has_previous() and UI.btn( "restore", x + 166, y + 182, 170, 18, { label = "Вернуть прежний прогресс", tip = { { s = "Нынешний прогресс займёт место прежнего, так что вернуться можно и обратно" } } } ) then act( function() return EX.restore_previous( player ) end ) end
	end
end

------------------------------------------------------------------ 7. заказы

local ORDER_ICON = { bring = "i_stash", fast = "clock", kills = "skull", loot = "coin", vault = "t_vault", cond = "i_orders" }

local function page_orders( player, x, y, w, h )
	local p, gold = EX.profile(), EX.get_gold( player )
	label( x, y, "Условия выполняются за одну удачную вылазку" )
	for i, o in ipairs( p.orders ) do
		local cy = y + 13 + ( i - 1 ) * 71
		local ready = EX.order_ready( player, o )
		UI.panel( x, cy, w, 67, ready and "card_s" or "card" )
		UI.icon( x + 9, cy + 9, D .. ORDER_ICON[o.t] .. ".png", 14, { c = ( o.t == "fast" or o.t == "kills" ) and C.text or nil } )
		UI.text( x + 30, cy + 7, UI.fit( EX.order_text( o ), 250 ) )
		if o.t == "bring" then
			local have = #EX.order_items( player, o )
			UI.bar( x + 30, cy + 23, 150, 4, have / o.n, ready and C.good or C.gold )
			UI.text( x + 186, cy + 20, TF( "{1} из {2}", have, o.n ), ready and C.good or C.dim )
		else UI.text( x + 30, cy + 20, ready and "выполнен" or "ещё не выполнен", ready and C.good or C.dim ) end
		label( x + 30, cy + 40, "Награда" )
		if o.spell and EX.action( o.spell ) then
			UI.cell( "or" .. i, x + 78, cy + 36, { it = EX.new_card( o.spell ) } )
			UI.text( x + 104, cy + 40, UI.fit( T( EX.action( o.spell ).name ), 170 ), UI.rarity( o.spell )[2] )
		else UI.price( x + 78, cy + 40, o.gold or 200 ) end
		if ready then
			local t
			if o.t == "bring" then
				local names = {}
				for _, s in ipairs( EX.order_items( player, o ) ) do names[#names+1] = EX.item_name( s.it ) end
				t = { { s = TF( "Заберут самые дешёвые: {1}", table.concat( names, ", " ) ) } }
			end
			if UI.btn( "oc" .. i, x + w - 122, cy + 26, 112, 19, { label = o.t == "bring" and "Отдать" or "Забрать награду", kind = "ok", tip = t } ) then act( function() return EX.claim_order( player, i ) end, "buy" ) end
		elseif UI.btn( "ox" .. i, x + w - 122, cy + 26, 112, 19, { label = "Заменить", price = EX.ORDERS.replace_price, gold = gold } ) then act( function() return EX.replace_order( player, i ) end, "buy" ) end
	end
	if #p.orders == 0 then UI.text( x + w / 2, y + 100, "Новые заказы появятся после вылазки", C.off, { al = "c" } ) end
end

------------------------------------------------------------------ 8. журнал

local function page_journal( player, x, y, w, h )
	local p, s = EX.profile(), EX.profile().stats
	local cells = {
		{ "Вылазок", p.raids }, { "Вернулся", p.extracted }, { "Погиб", p.deaths },
		{ "Врагов убито", s.kills or 0 }, { "Стражей", s.guards or 0 }, { "Боссов", s.bosses or 0 },
		{ "Рекорд золота", s.loot or 0 }, { "Быстрый выход", s.fastest and UI.mmss( s.fastest ) or "-" }, { "Раненых спасено", s.saved or 0 },
		{ "Спусков за раз", s.descents or 0 }, { "Макс. глубина", s.depth or 0 }, { "Могил найдено", s.graves or 0 },
	}
	for i, c in ipairs( cells ) do
		local cx, cy = x + math.floor( ( i - 1 ) / 3 ) * 136, y + ( ( i - 1 ) % 3 ) * 12
		if ( i - 1 ) % 3 == 0 then UI.panel( cx, y - 2, 132, 41, "card" ) end
		UI.text( cx + 6, cy + 1, c[1], C.dim ); UI.text( cx + 126, cy + 1, c[2], C.text, { al = "r" } )
	end
	local n, list = EX.collection()
	local z = EX.COLLECTION[p.prizes + 1]
	UI.text( x, y + 47, TF( "Коллекция {1} из {2}", n, #list ), C.gold )
	if z then
		UI.bar( x + 112, y + 50, 200, 5, n / z.n, n >= z.n and C.good or C.gold )
		if n >= z.n then
			if UI.btn( "prize", x + 326, y + 44, w - 326, 17, { label = TF( "Забрать: {1}", EX.prize_text( z ) ), kind = "ok" } ) then act( function() return EX.claim_prize( player ) end, "buy" ) end
		else UI.text( x + 326, y + 47, TF( "за {1}: {2}", z.n, EX.prize_text( z ) ), C.dim ) end
	else UI.text( x + 326, y + 47, "все награды получены", C.good ) end
	UI.grid( "coll", x, y + 66, 25, 7, #list, 21, 21, function( i, cx, cy )
		local sid = list[i]
		if p.seen[sid] then UI.cell( "cl" .. i, cx, cy, { it = EX.new_card( sid ) } )
		else UI.cell( "cl" .. i, cx, cy, { q = true, tip = { { s = "Ещё не найдено", c = C.dim }, { s = TF( "Уровень {1}, {2}", EX.spell_level( sid ), UI.rarity( sid )[1] ), c = UI.rarity( sid )[2] } } } ) end
	end )
end

------------------------------------------------------------------ 9. вылазка

local zone_sel
local ANIMAL = "data/ui_gfx/animal_icons/"
local function animal( file ) return ANIMAL .. string.match( file, "([^/]+)%.xml$" ) .. ".png" end

local function page_portal( player, x, y, w, h, bag )
	local p, gold = EX.profile(), EX.get_gold( player )
	zone_sel = math.min( zone_sel or p.best > 0 and p.best or 1, #EX.ZONES )
	local d = math.min( p.depth, p.depth_max )
	for i, z in ipairs( EX.ZONES ) do
		local cy, open = y + ( i - 1 ) * 40, i <= p.unlocked
		local l, _, hov = UI.hit( "z" .. i, x, cy, 136, 37 )
		UI.panel( x, cy, 136, 37, zone_sel == i and "card_s" or hov and "card_h" or "card", 40 )
		if open then
			UI.icon( x + 6, cy + 10, animal( z.arena and "boss_limbs.xml" or z.guard.file ), 16 )
			UI.text( x + 28, cy + 7, z.name, zone_sel == i and C.gold or C.text )
			if z.fee > 0 then UI.price( x + 28, cy + 20, z.fee, gold >= z.fee ) else UI.text( x + 28, cy + 20, "бесплатно", C.good ) end
			local c = EX.CONDS[( p.conds or {} )[i] or ""]
			local bx = x + 126
			if p.grave and p.grave.zone == i then UI.img( bx - 6, cy + 20, D .. "t_grave.png" ); bx = bx - 13 end
			if c then UI.text( bx, cy + 20, "!", C.orange, { al = "r" } ) end
		else
			UI.icon( x + 9, cy + 13, D .. "lock.png", 10 )
			UI.text( x + 28, cy + 7, z.name, C.off ); UI.text( x + 28, cy + 20, "закрыто", C.off )
		end
		if l then zone_sel = i; UI.click() end
	end

	local i, z, x2, w2 = zone_sel, EX.ZONES[zone_sel], x + 144, w - 144
	UI.panel( x2, y, w2, 237, "card" )
	UI.text( x2 + 10, y + 7, z.name, C.gold, { font = UI.BIG } )
	local yy = y + 24
	if i > p.unlocked then
		UI.icon( x2 + w2 / 2 - 15, y + 80, D .. "lock.png", 30, { k = 3 } )
		UI.text( x2 + w2 / 2, y + 120, "Победи стража в зоне", C.dim, { al = "c" } )
		UI.text( x2 + w2 / 2, y + 132, TF( "«{1}» и вернись живым", EX.ZONES[i-1].name ), C.dim, { al = "c" } )
		return
	end
	-- глубина
	if p.depth_max > 0 then
		local DP = EX.DEPTH
		if UI.btn( "d-", x2 + 10, yy, 16, 15, { icon = D .. "left.png", why = d == 0 and "Это обычная сложность" or nil } ) then p.depth = d - 1; EX.save() end
		UI.text( x2 + 62, yy + 2, TF( "Глубина {1}", d ), d > 0 and C.violet or C.text, { al = "c" } )
		if UI.btn( "d+", x2 + 98, yy, 16, 15, { icon = D .. "right.png", why = d >= p.depth_max and TF( "Глубже пока закрыто: победи босса на глубине {1}", d ) or nil } ) then p.depth = d + 1; EX.save() end
		UI.text( x2 + 122, yy + 2, d == 0 and "обычная сложность" or string.format( TR( "враги +%d%%, золото +%d%%" ), DP.enemy_hp * d * 100, DP.gold * d * 100 ), C.dim )
		yy = yy + 20
	end
	-- враги
	label( x2 + 10, yy + 4, z.arena and "Босс" or "Враги" )
	local ex = x2 + 52
	if not z.arena then for _, f in ipairs( z.enemies ) do UI.icon( ex, yy, animal( f ), 16 ); ex = ex + 19 end end
	if not z.arena then label( ex + 8, yy + 4, "Страж" ); ex = ex + 42 end
	UI.icon( ex, yy, animal( z.arena and "boss_limbs.xml" or z.guard.file ), 16 )
	yy = yy + 21
	-- добыча
	local c = EX.CONDS[( p.conds or {} )[i] or ""]
	local add = d * EX.DEPTH.lvl + ( c and c.lvl_add or 0 )
	local function lvl( name, v )
		v = math.min( 10, v + add )
		label( x2 + 10, yy, name ); UI.text( x2 + 150, yy, TF( "уровень {1}", v ), UI.rarity_of( v )[2] )
		yy = yy + 11
	end
	if z.arena then lvl( "Награда за победу", 10 ); label( x2 + 10, yy, "Победа открывает следующую глубину" ); yy = yy + 11
	else lvl( "Тайники", z.cache_lvl ); lvl( "Хранилище стража", z.vault_lvl ) end
	yy = yy + 5
	-- условие и могила
	if c then
		UI.panel( x2 + 8, yy, w2 - 16, 16 + 10 * #UI.wrap( c.desc, w2 - 32 ), "bad", 38 )
		UI.text( x2 + 15, yy + 3, c.name, C.orange )
		UI.para( x2 + 15, yy + 13, w2 - 32, c.desc, C.text )
		yy = yy + 20 + 10 * #UI.wrap( c.desc, w2 - 32 )
	end
	if p.grave and p.grave.zone == i then
		UI.panel( x2 + 8, yy, w2 - 16, 17, "card_h", 38 )
		UI.img( x2 + 14, yy + 4, D .. "t_grave.png" )
		UI.text( x2 + 28, yy + 3, TF( "Здесь твоя могила, вещей: {1}", #p.grave.items ), C.blue )
		yy = yy + 21
	end
	-- сборы
	local by = y + 237 - 28
	local ins = 0
	for _, s in ipairs( bag.wands ) do if s.it and s.it.ins then ins = ins + 1 end end
	local ready = TF( "Посохов: {1}{2}   ключей: {3}   перков: {4}", #bag.wands, ( ins > 0 and TF( " (застраховано {1})", ins ) or "" ), p.keys, #p.perks )
	UI.text( x2 + 10, by - 14, #bag.wands == 0 and "Ты без посоха!" or ready, #bag.wands == 0 and C.bad or C.dim )
	if UI.btn( "launch", x2 + 10, by, w2 - 20, 20, { label = "Отправиться", price = z.fee > 0 and z.fee or nil, gold = gold, kind = "ok" } ) then
		act( function() return EX.launch( player, i ) end )
	end
end

------------------------------------------------------------------ список разделов

-- раздел из нескольких вкладок
local function tabbed( key, st, names, pages )
	return function( player, x, y, w, h, bag )
		st.tab = UI.tabs( key, x, y, names, st.tab )
		pages[st.tab]( player, x, y + 22, w, h - 22, bag )
	end
end
local craft, grow, tasks = bench, { tab = 1 }, { tab = 1 }
local function orders_ready( player ) for _, o in ipairs( EX.profile().orders ) do if EX.order_ready( player, o ) then return true end end end
local function prize_ready() local z = EX.COLLECTION[EX.profile().prizes + 1]; return z and EX.collection() >= z.n end

-- mark: показать точку у раздела, если там что-то ждёт
UI.PAGES = {
	{ id = "stash", icon = "i_stash", name = "Снаряжение", draw = page_loadout, hint = "ЛКМ - тащить,  ПКМ - быстро переложить,  Shift - вся стопка" },
	{ id = "shop", icon = "i_shop", name = "Торговец", draw = page_shop, hint = "ЛКМ - купить или продать,  можно и перетащить,  Shift - вся стопка" },
	{ id = "craft", icon = "i_bench", name = "Мастерская", draw = tabbed( "ct", craft, { "Улучшить посох", "Чертежи", "Слияние заклинаний" }, { page_bench, page_bench, page_merge } ) },
	{ id = "hide", icon = "i_hide", name = "Убежище", draw = UI.page_hideout, mark = function() return EX.hide_ready() end },
	{ id = "grow", icon = "i_perks", name = "Развитие", draw = tabbed( "gt", grow, { "Перки на время", "Улучшения навсегда" }, { page_perks, page_upgrade } ) },
	{ id = "tasks", icon = "i_orders", name = "Задания", draw = tabbed( "tt", tasks, { "Цепочки", "Заказы", "Журнал" }, { UI.page_quests, page_orders, page_journal } ), mark = function( player ) return orders_ready( player ) or prize_ready() or EX.quest_ready() end },
	{ id = "portal", icon = "i_portal", name = "Вылазка", draw = page_portal, main = true },
}
-- предметы на базе открывают раздел сразу на нужной вкладке
UI.ALIAS = { bench = { "craft", craft, 1 }, merge = { "craft", craft, 3 }, perks = { "grow", grow, 1 }, upgrade = { "grow", grow, 2 }, orders = { "tasks", tasks, 1 }, journal = { "tasks", tasks, 3 } }
for i, id in ipairs( { "alchemy", "forge", "scribe", "lookout", "mine", "anchor" } ) do UI.ALIAS["hide_" .. id] = { "hide", UI.hide_state, i } end
function UI.reset_pages() stash_filter, spell_filter = 1, 1; merge.sel, merge.last, ask_reset, UI.drag = {}, nil, false, nil end
