-- Раздел «Цепочки»: слева четыре персонажа, справа выбранный. Область 540x228.
local C, D = UI.C, UI.DIR
local sel -- id выбранной цепочки

local function card( q, x, y )
	local l, _, hov = UI.hit( "qc" .. q.id, x, y, 150, 55 )
	UI.panel( x, y, 150, 55, sel == q.id and "card_s" or hov and "card_h" or "card", 40 )
	UI.img( x + 6, y + 7, q.icon )
	UI.text( x + 35, y + 8, UI.fit( q.name, 100 ), sel == q.id and C.gold or C.text )
	UI.text( x + 35, y + 20, q.finished and "пройдено" or TF( "шаг {1} из {2}", q.step, q.total ), q.finished and C.good or C.dim )
	UI.bar( x + 8, y + 38, 134, 4, q.finished and 1 or q.have / q.need, ( q.ready or q.finished ) and C.good or C.gold )
	if not q.finished then UI.text( x + 142, y + 42, TF( "{1} из {2}", q.have, q.need ), q.ready and C.good or C.off, { al = "r" } ) end
	if q.ready then UI.img( x + 137, y + 6, D .. "dot.png", { c = C.good } ) end
	if l then sel = q.id; UI.click() end
end

-- ячейка награды 20x20 с подсказкой
local function reward_cell( key, x, y, r, off )
	local tip = { { s = r.name, c = r.special and C.gold or C.text } }
	if r.desc and r.t == "perk" then tip[2] = { s = r.desc, c = C.dim } end
	if r.t == "wand" then UI.cell( key, x, y, { it = r.it, off = off } )
	elseif r.t == "spell" then
		UI.cell( key, x, y, { q = true, tip = tip } )
		UI.img( x + 15, y + 1, D .. "corner.png", { z = 24, c = UI.rarity_of( r.lvl )[2], a = off and 0.4 or 1 } )
	else UI.cell( key, x, y, { icon = r.icon, tip = tip, off = off } ) end
end

local function color( r ) return r.t == "spell" and UI.rarity_of( r.lvl )[2] or r.special and C.gold or C.text end

local function head( q, x, y, w )
	UI.img( x + 8, y + 8, q.icon, { sx = 2 } )
	UI.text( x + 64, y + 6, q.name, C.gold, { font = UI.BIG } )
	UI.text( x + w - 10, y + 9, q.finished and "пройдено" or TF( "шаг {1} из {2}", q.step, q.total ), q.finished and C.good or C.dim, { al = "r" } )
	UI.para( x + 64, y + 26, w - 74, TF( "«{1}»", q.speech ), C.text, 3 )
	UI.rect( x + 8, y + 60, w - 16, 1, { 0.30, 0.22, 0.18 }, 1, 36 )
end

local function steps_line( q, x, y )
	for i = 1, q.total do
		local done, cur = q.finished or i < q.step, not q.finished and i == q.step
		local sx = x + ( i - 1 ) * 28
		UI.rect( sx, y + 2, 24, 5, done and C.good or cur and C.gold or { 0.25, 0.20, 0.19 }, 1, 30 )
		local _, _, hov = UI.hit( "qs" .. q.id .. i, sx, y, 26, 9 )
		if hov then UI.tip( sx, y, 24, 9, { { s = TF( "Шаг {1}", i ), c = C.gold }, { s = ( done or cur ) and q.goals[i] or "Откроется после предыдущих", c = ( done or cur ) and C.text or C.dim } } ) end
	end
end

local function finished_view( q, x, y, w )
	UI.text( x + 10, y + 65, "Цепочка пройдена. Получено:", C.good )
	local cw = math.floor( ( w - 20 ) / 2 )
	for i, r in ipairs( q.earned ) do
		local cx, cy = x + 10 + ( ( i - 1 ) % 2 ) * cw, y + 79 + math.floor( ( i - 1 ) / 2 ) * 24
		reward_cell( "qe" .. q.id .. i, cx, cy, r )
		local full = r.t == "spell" or r.t == "boon" or r.t == "perk"
		UI.text( cx + 24, cy + 5, UI.fit( r.short, cw - 30 ), color( r ) )
		if full and UI.over( cx + 24, cy, cw - 26, 20 ) then UI.tip( cx + 24, cy, cw - 26, 20, { { s = r.name } } ) end
	end
	steps_line( q, x + 10, y + 208 )
end

local function active_view( player, q, x, y, w )
	UI.text( x + 10, y + 64, "Задача", C.dim )
	UI.para( x + 10, y + 75, w - 20, q.text, q.ready and C.good or C.white, 2 )
	UI.bar( x + 10, y + 99, w - 100, 5, q.have / q.need, q.ready and C.good or C.gold )
	UI.text( x + w - 10, y + 96, TF( "{1} из {2}", q.have, q.need ), q.ready and C.good or C.text, { al = "r" } )

	UI.text( x + 10, y + 108, "Награда", C.dim )
	for i, r in ipairs( q.rewards ) do
		if i > 2 then break end
		local ry = y + 119 + ( i - 1 ) * 23
		reward_cell( "qr" .. q.id .. i, x + 10, ry, r )
		local lines = UI.wrap( r.name, w - 44 )
		for n = 1, math.min( 2, #lines ) do UI.text( x + 35, ry + ( #lines == 1 and 5 or ( n - 1 ) * 10 ), lines[n], color( r ) ) end
	end
	UI.rect( x + 8, y + 167, w - 16, 1, { 0.30, 0.22, 0.18 }, 1, 36 )

	steps_line( q, x + 10, y + 172 )
	-- приманка: что ждёт в конце
	if q.step < q.total then
		UI.text( x + 10, y + 184, "В конце цепочки", C.off )
		local f = q.final
		for i, r in ipairs( f ) do
			if i > 2 then break end
			reward_cell( "qf" .. q.id .. i, x + 10 + ( i - 1 ) * 22, y + 197, r, true )
		end
		UI.text( x + 14 + math.min( 2, #f ) * 22, y + 202, UI.fit( f[1].short, w - 140 - 14 - math.min( 2, #f ) * 22 ), C.dim )
	else
		UI.text( x + 10, y + 184, "Это последний шаг", C.gold )
	end

	local bring = q.goal.t == "bring"
	local tip
	if bring and #q.items > 0 then
		local names = {}
		for _, s in ipairs( q.items ) do names[#names+1] = EX.item_name( s.it ) end
		tip = { { s = TF( "Заберут самые дешёвые: {1}", table.concat( names, ", " ) ) } }
	end
	if UI.btn( "qclaim", x + w - 126, y + 200, 116, 19, { label = bring and "Отдать" or "Забрать награду", kind = "ok", tip = tip, why = not q.ready and "Задание ещё не выполнено" or nil } ) then
		UI.act( function() return EX.quest_claim( player, q.id ) end, "buy" )
	end
end

function UI.page_quests( player, x, y, w, h )
	local list = EX.quest_list( player )
	local q
	for _, e in ipairs( list ) do if e.id == sel then q = e end end
	if not q then
		for _, e in ipairs( list ) do if e.ready then q = e; break end end
		q = q or list[1]
		sel = q.id
	end
	for i, e in ipairs( list ) do card( e, x, y + ( i - 1 ) * 57 ) end

	local x2, w2 = x + 156, w - 156
	UI.panel( x2, y, w2, 226, "card", 45 )
	head( q, x2, y, w2 )
	if q.finished then finished_view( q, x2, y, w2 ) else active_view( player, q, x2, y, w2 ) end
end
