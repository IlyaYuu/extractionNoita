-- Раздел «Убежище»: слева модули, справа выбранный. Размер страницы 540x250.
local C, D = UI.C, UI.DIR
local H = EX.HIDE

UI.hide_state = { tab = 1 }
local lab = { tab = 1 } -- вкладки лаборатории: варка, бак, модуль

local FLASK = "data/items_gfx/potion.png"

local function plural( n, a, b, c ) return EX.plural( n, a, b, c ) end

-- ячейка со значком фляги нужного цвета
local function flask_cell( key, x, y, m, tip, off )
	local l = UI.cell( key, x, y, { empty_ok = key ~= nil, tip = tip } )
	UI.icon( x + 1, y + 1, FLASK, 18, { c = EX.mat_color( m ), a = off and 0.35 or 1 } )
	return l
end

-- самая большая жидкость во фляге
local function main_mat( mats )
	local best, n = "water", -1
	for m, v in pairs( mats ) do if v > n then best, n = m, v end end
	return best
end

------------------------------------------------------------------ карточки слева

local function cards( x, y )
	local sel = UI.hide_state.tab
	for i, id in ipairs( H.order ) do
		local m, cy, l = H.mods[id], y + ( i - 1 ) * 42, EX.hide_level( id )
		local click, _, hov = UI.hit( "hm" .. i, x, cy, 112, 39 )
		UI.panel( x, cy, 112, 39, sel == i and "card_s" or hov and "card_h" or "card", 40 )
		UI.icon( x + 4, cy + 6, D .. "hm_" .. id .. ".png", 28, { k = 2, a = l == 0 and 0.45 or 1 } )
		UI.text( x + 36, cy + 7, UI.fit( m.short, 72 ), sel == i and C.gold or l == 0 and C.dim or C.text )
		UI.pips( x + 36, cy + 25, l, 3, C.good )
		if EX.hide_waiting( id ) then UI.img( x + 101, cy + 27, D .. "dot.png", { c = C.good, z = 25 } ) end
		if hov then UI.tip( x, cy, 112, 39, { { s = m.name, c = C.gold }, { s = l == 0 and "Не построено" or TF( "Уровень {1} из 3", l ), c = C.dim } } ) end
		if click then UI.hide_state.tab = i; UI.click() end
	end
end

------------------------------------------------------------------ постройка

local function build_block( player, x, y, w, id )
	local c, l = EX.hide_cost( id ), EX.hide_level( id )
	UI.rect( x + 8, y, w - 16, 1, { 0.35, 0.27, 0.19 }, 1, 34 )
	if not c then UI.text( x + w / 2, y + 26, "Построено полностью", C.good, { al = "c" } ); return end
	local list, items = EX.hide_spells( player, id ), {}
	for i, s in ipairs( list ) do items[i] = s.it end
	local enough = #list >= c.n
	UI.text( x + 10, y + 5, TF( "Нужны заклинания уровня {1}+:", c.lvl ), C.dim )
	UI.text( x + w - 10, y + 5, TF( "есть {1} из {2}", #list, c.n ), enough and C.good or C.bad, { al = "r" } )
	for i = 1, c.n do
		local it = items[i]
		UI.cell( "hbs" .. i, x + 10 + ( i - 1 ) * 21, y + 19, { it = it, q = not it, tip = not it and { { s = TF( "Не хватает заклинания уровня {1} и выше", c.lvl ), c = C.bad }, { s = "Вставленные в посохи не берутся", c = C.dim } } or nil } )
	end
	UI.text( x + 14 + c.n * 21, y + 24, "заберут самые дешёвые", C.off )
	local tip = #items > 0 and { { s = "Заберут эти заклинания:" }, { cells = items } } or nil
	local why = not enough and TF( "Не хватает заклинаний уровня {1}+", c.lvl ) or nil
	if UI.btn( "hbuild", x + w - 190, y + 19, 180, 20, { label = l == 0 and "Построить" or "Улучшить", price = c.gold, gold = EX.get_gold( player ), kind = "ok", why = why, tip = tip } ) then
		UI.act( function() return EX.hide_build( player, id ) end, "buy" )
	end
end

------------------------------------------------------------------ то, что у модуля внутри

local SHIFT = "Смена: вылазка от 90 с. Каждый спуск глубже даёт ещё смену."

local function collect_button( player, x, y, w, id, label )
	if UI.btn( "hget", x + w - 140, y, 130, 18, { label = label, kind = "ok", why = not EX.hide_waiting( id ) and "Пока ничего не готово" or nil } ) then
		UI.act( function() return EX.hide_collect( player, id ) end, "buy" )
	end
end

local MIDDLE = {}

function MIDDLE.forge( player, x, y, w, l )
	local f = EX.hide_data().forge
	local need, cap = H.forge.shifts[l], H.forge.cap[l]
	UI.text( x + 10, y + 4, TF( "Ключей на полке: {1} из {2}", f.ready, cap ), f.ready > 0 and C.good or C.text )
	UI.text( x + 10, y + 18, f.ready >= cap and "Полка полна, кузница стоит" or TF( "До следующего ключа: {1}", plural( math.max( 1, need - f.prog ), "смена", "смены", "смен" ) ), C.dim )
	UI.bar( x + 10, y + 31, 150, 4, f.ready >= cap and 1 or f.prog / need, C.gold )
	collect_button( player, x, y + 8, w, "forge", "Забрать ключи" )
	UI.text( x + 10, y + 44, SHIFT, C.off )
end

function MIDDLE.scribe( player, x, y, w, l )
	local list = EX.hide_data().scribe.ready
	local cap = H.scribe.cap[l]
	UI.text( x + 10, y + 4, TF( "Готовые свитки: {1} из {2}", #list, cap ), #list > 0 and C.good or C.text )
	for i = 1, math.max( cap, #list ) do
		local id = list[i]
		UI.cell( "hsc" .. i, x + 10 + ( i - 1 ) * 21, y + 18, { it = id and { kind = "card", id = id, uses = -1 } or nil } )
	end
	collect_button( player, x, y + 8, w, "scribe", "Забрать свитки" )
	UI.text( x + 10, y + 44, SHIFT, C.off )
end

function MIDDLE.mine( player, x, y, w, l )
	local m = EX.hide_data().mine
	UI.text( x + 10, y + 4, "Золото на складе:", C.text )
	UI.price( x + 110, y + 4, m.gold )
	UI.text( x + 10, y + 18, TF( "Занято смен: {1} из {2}", m.n, H.mine.cap ), m.n >= H.mine.cap and C.bad or C.dim )
	UI.bar( x + 10, y + 31, 150, 4, m.n / H.mine.cap, C.gold )
	collect_button( player, x, y + 8, w, "mine", "Забрать золото" )
	UI.text( x + 10, y + 44, SHIFT, C.off )
end

function MIDDLE.lookout( player, x, y, w )
	local p, gold = EX.profile(), EX.get_gold( player )
	local row = 0
	for i, z in ipairs( EX.ZONES ) do
		if not z.arena then
			local cy = y + row * 17
			row = row + 1
			local open = i <= p.unlocked
			UI.text( x + 10, cy + 3, UI.fit( z.name, 120 ), open and C.text or C.off )
			local c = open and EX.CONDS[( p.conds or {} )[i] or ""]
			UI.text( x + 140, cy + 3, not open and "закрыто" or c and c.name or "без условия", c and C.orange or C.off )
			if open then
				if c then
					local _, _, hov = UI.hit( "hzc" .. i, x + 140, cy + 2, 110, 12 )
					if hov then UI.tip( x + 140, cy + 2, 110, 12, { { s = c.name, c = C.orange }, { s = c.desc } } ) end
				end
				if UI.btn( "hzr" .. i, x + w - 130, cy, 120, 15, { label = "Сменить", price = H.reroll_price, gold = gold } ) then
					UI.act( function() return EX.hide_reroll( player, i ) end, "buy" )
				end
			end
		end
	end
end

function MIDDLE.anchor( player, x, y, w, l )
	UI.text( x + 10, y + 4, TF( "Ждать у портала: {1} с вместо {2}", ( EX.RAID.extract_time - ( EX.ANCHOR or 2 ) * l ), EX.RAID.extract_time ), C.good )
	UI.text( x + 10, y + 18, "Работает само, забирать нечего.", C.dim )
end

local ORDER = { "water", "blood", "oil", "alcohol", "radioactive_liquid", "acid", "lava", "slime" }
function MIDDLE.alchemy( player, x, y )
	UI.text( x + 10, y, "Где взять жидкости", C.gold )
	for i, m in ipairs( ORDER ) do
		UI.rect( x + 10, y + 3 + i * 10, 5, 5, EX.mat_color( m ), 1, 30 )
		UI.text( x + 19, y + i * 10, H.where[m], C.dim )
	end
end

-- общая страница модуля: что даёт, что внутри, постройка
local function module_page( player, x, y, w, h, id )
	local m, l = H.mods[id], EX.hide_level( id )
	UI.panel( x, y, w, h, "card", 45 )
	UI.text( x + 10, y + 5, UI.fit( m.name, 300 ), C.gold, { font = UI.BIG } )
	UI.text( x + w - 10, y + 7, l == 0 and "не построено" or TF( "уровень {1} из 3", l ), l == 0 and C.off or C.good, { al = "r" } )
	UI.para( x + 10, y + 22, w - 20, m.about, C.text, 2 )
	UI.text( x + 10, y + 45, "Сейчас:", C.dim )
	UI.text( x + 60, y + 45, UI.fit( l > 0 and m.effect[l] or "ничего", w - 70 ), l > 0 and C.good or C.off )
	UI.text( x + 10, y + 57, "Дальше:", C.dim )
	UI.text( x + 60, y + 57, UI.fit( m.effect[l + 1] or "это предел", w - 70 ), m.effect[l + 1] and C.blue or C.off )
	local mid = y + 72
	if id == "alchemy" then MIDDLE.alchemy( player, x, mid )
	elseif l > 0 then MIDDLE[id]( player, x, mid, w, l )
	elseif id ~= "lookout" and id ~= "anchor" then UI.text( x + 10, mid + 4, SHIFT, C.off ) end
	build_block( player, x, y + h - 45, w, id )
end

------------------------------------------------------------------ лаборатория: варка

local function brew_tip( r )
	local t = { { s = r.name, c = C.gold }, { s = r.desc }, { s = TF( "Во фляге будет {1} из {2}", ( r.amount or H.flask ), H.flask ), c = C.dim }, { hr = true } }
	local ms = {}
	for m in pairs( r.need ) do ms[#ms+1] = m end
	table.sort( ms )
	for _, m in ipairs( ms ) do t[#t+1] = { s = H.where[m] or EX.mat_name( m ), c = C.dim } end
	return t
end

local function brew_tab( player, x, y, w )
	local tank, gold, lvl = EX.hide_data().tank, EX.get_gold( player ), EX.hide_level( "alchemy" )
	UI.grid( "hbrew", x, y, 1, 7, #H.recipes, w - 8, 32, function( i, cx, cy )
		local r, rw = H.recipes[i], w - 8
		local why = EX.hide_brew_why( player, r )
		local locked = lvl < r.level
		UI.panel( cx, cy, rw, 30, not why and "card_s" or "card", 40 )
		flask_cell( "hrc" .. i, cx + 3, cy + 5, r.out, brew_tip( r ), locked )
		UI.text( cx + 28, cy + 3, UI.fit( r.name .. ( r.amount and " (неполная фляга)" or "" ), rw - 130 ), locked and C.off or C.text )
		-- ингредиенты: красным то, чего в баке мало
		local ms, ix, lim = {}, cx + 28, cx + rw - 100
		for m in pairs( r.need ) do ms[#ms+1] = m end
		table.sort( ms )
		for k, m in ipairs( ms ) do
			local num = " " .. r.need[m]
			local s = UI.fit( EX.mat_name( m ), math.max( 20, lim - ix - UI.tw( num ) - ( #ms - k ) * 70 ) ) .. num
			ix = ix + UI.text( ix, cy + 16, s, locked and C.off or ( tank[m] or 0 ) >= r.need[m] and C.good or C.bad ) + 10
		end
		if UI.btn( "hbr" .. i, cx + rw - 94, cy + 7, 90, 16, { label = locked and TF( "Ур. {1}", r.level ) or "Сварить", price = not locked and r.gold or nil, gold = gold, kind = "ok", why = why or nil } ) then
			UI.act( function() return EX.hide_brew( player, r.id ) end, "buy" )
		end
	end )
end

------------------------------------------------------------------ лаборатория: бак

local function tank_tab( player, x, y, w )
	local tank, cap, gold = EX.hide_data().tank, EX.hide_tank_cap(), EX.get_gold( player )
	local flasks = EX.hide_flasks( player )
	UI.text( x, y, "Фляги: щёлкни по фляге, чтобы слить её в бак", C.dim )
	if #flasks == 0 then UI.text( x, y + 17, "Фляг с жидкостью нет ни при себе, ни в сундуке", C.off )
	else
		UI.grid( "hflask", x, y + 11, 14, 1, #flasks, 21, 21, function( i, cx, cy )
			local f = flasks[i]
			local tip = UI.item_tip( f.it, { { "ЛКМ", "слить в бак" } }, { s = f.bag and "При себе" or "В сундуке", c = C.dim } )
			if flask_cell( "hfl" .. i, cx, cy, main_mat( f.it.mats ), tip ) then
				UI.act( function() return EX.hide_drain( player, f.bag and { e = f.e } or { it = f.it } ) end, "item_equipped" )
			end
		end )
	end
	if UI.btn( "hall", x + w - 108, y + 13, 108, 17, { label = "Слить всё", why = #flasks == 0 and "Сливать нечего" or nil, tip = { { s = "Все фляги, кроме волшебных жидкостей: их сливай по одной" } } } ) then
		UI.act( function() return EX.hide_drain_all( player ) end, "item_equipped" )
	end

	local list = {}
	for m in pairs( tank ) do list[#list+1] = m end
	table.sort( list )
	UI.text( x, y + 37, "Бак", C.gold )
	UI.text( x + w, y + 37, TF( "до {1} каждой, жидкостей {2} из {3}", cap, #list, H.kinds ), C.dim, { al = "r" } )
	UI.grid( "htank", x, y + 49, 2, 6, #list, 211, 27, function( i, cx, cy )
		local m = list[i]
		local name, known = EX.mat_name( m )
		local n = tank[m]
		UI.panel( cx, cy, 208, 25, "card", 40 )
		flask_cell( "htk" .. i, cx + 3, cy + 2, m, { { s = name, c = C.gold }, { s = TF( "В баке {1} из {2}", n, cap ) }, not known and { s = "Мод с этой жидкостью выключен", c = C.bad } or { s = H.where[m] or "", c = C.dim } }, not known )
		UI.text( cx + 27, cy + 2, UI.fit( name, 118 ), known and C.text or C.off )
		UI.bar( cx + 27, cy + 17, 80, 4, n / cap, EX.mat_color( m ) )
		UI.text( cx + 144, cy + 13, n, n >= cap and C.gold or C.dim, { al = "r" } )
		local why = not known and "Мод с этой жидкостью выключен" or gold < H.bottle_price and "Не хватает золота" or nil
		if UI.btn( "hbt" .. i, cx + 150, cy + 5, 54, 15, { label = "Разлить", why = why, tip = { { s = TF( "До {1} во флягу за {2} золота", H.flask, H.bottle_price ) }, { s = "Фляга ляжет в сундук", c = C.dim } } } ) then
			UI.act( function() return EX.hide_bottle( player, m ) end, "buy" )
		end
	end )
	if #list == 0 then UI.text( x + w / 2, y + 100, "Бак пуст: слей сюда фляги из вылазок", C.off, { al = "c" } ) end
	UI.text( x, y + 217, "Пустая фляга остаётся у тебя.", C.off )
end

------------------------------------------------------------------ страница

function UI.page_hideout( player, x, y, w, h, bag )
	cards( x, y )
	local id = H.order[UI.hide_state.tab] or H.order[1]
	local rx, rw = x + 118, w - 118
	if id == "alchemy" and EX.hide_level( id ) > 0 then
		lab.tab = UI.tabs( "hlab", rx, y, { "Варка", "Бак", "Модуль" }, lab.tab )
		UI.text( x + w, y + 3, TF( "лаборатория, уровень {1}", EX.hide_level( id ) ), C.dim, { al = "r" } )
		if lab.tab == 1 then brew_tab( player, rx, y + 20, rw )
		elseif lab.tab == 2 then tank_tab( player, rx, y + 20, rw )
		else module_page( player, rx, y + 20, rw, h - 20, id ) end
	else module_page( player, rx, y, rw, h, id ) end
end
