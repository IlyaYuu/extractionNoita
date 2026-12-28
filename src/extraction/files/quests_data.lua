-- Цепочки заданий: только данные, логика в quests.lua.
-- Шаг: { goal, text - слова персонажа, reward }. Прогресс копится по вылазкам, но только если вернуться живым.
-- goal.t: kills { zone = номер | min = номер и дальше }, guards, bosses, locked, saved, meteors, events (раненые и метеориты),
--   bought, gold (one = за одну вылазку), extract { z }, cond, descents, depth, time { sec, z }, build { id }, brew, merge, order, sell,
--   bring { min = уровень | cat = категория из EX.ORDERS.cats }. one / descents / depth не складываются по вылазкам.
-- reward: { t = "gold"|"keys", n }, { t = "spell", lvl }, { t = "perk", id }, { t = "boon", id }, { t = "wand", id }

EX.BOONS = {
	perk_slot = { name = "Лишнее место", desc = "можно держать на один перк больше" },
	haggle = { name = "Своя цена", desc = "товар у торговца на 15% дешевле, а платит он больше" },
	insure = { name = "Доверие страховщика", desc = "страховка посоха стоит вдвое дешевле" },
	gravekeeper = { name = "Смотритель могил", desc = "новая смерть не стирает могилу: вещи в ней копятся" },
	keen = { name = "Острый глаз", desc = "в каждом тайнике на одно заклинание больше" },
	breath = { name = "Второе дыхание", desc = "спуск глубже лечит 60% здоровья вместо 30%" },
}

-- именной посох в том же виде, что возвращает EX.read_item; вечное заклинание занимает одну из deck_capacity ячеек (свободных 10)
EX.QUEST_WANDS = {
	last = {
		kind = "wand",
		ab = { ui_name = "Последний довод", sprite_file = "data/items_gfx/wands/custom/good_02.xml", mana = 600, mana_max = 600, mana_charge_speed = 220 },
		gun = { actions_per_round = 1, reload_time = 15, deck_capacity = 11, shuffle_deck_when_empty = false },
		ga = { fire_rate_wait = 6, spread_degrees = 0, speed_multiplier = 1 },
		item = { item_name = "Последний довод", always_use_item_name_in_ui = true, is_frozen = false, uses_remaining = -1, ui_sprite = "" },
		cards = { { kind = "card", id = "CRITICAL_HIT", uses = -1, perm = true, frozen = false, sx = 0, sy = 0 } },
		sprite = "data/items_gfx/wands/custom/good_02.xml", ox = 0, oy = 0, tx = 15, ty = -0.5,
	},
}

local function gold( n ) return { t = "gold", n = n } end
local function keys( n ) return { t = "keys", n = n } end
local function spell( l ) return { t = "spell", lvl = l } end
local function perk( id ) return { t = "perk", id = id } end
local function boon( id ) return { t = "boon", id = id } end

EX.QUESTS = {
	{
		id = "trader", name = "Скупщик", icon = "q_trader",
		done = "Мы с тобой в расчёте, и неплохо. Теперь для тебя у всех торговцев своя цена.",
		steps = {
			{ goal = { t = "gold", n = 500 }, reward = { gold( 300 ) },
				text = "Мне нужны люди, что носят золото, а не теряют. Вынеси из шахт монет на пробу, и поговорим о делах." },
			{ goal = { t = "bought", n = 1 }, reward = { keys( 2 ), gold( 200 ) },
				text = "Мой племянник бродит по подземельям с лотком. Купи у него что угодно, пусть семья не голодает." },
			{ goal = { t = "sell", n = 8 }, reward = { perk( "EX_LUCK" ) },
				text = "Лавка пустеет. Тащи мне заклинания, любые, лишь бы за них давали монеты. Нюх у тебя появится сам." },
			{ goal = { t = "order", n = 3 }, reward = { spell( 8 ) },
				text = "Доска заказов не любит простоев. Закрой пару дел с неё, и я достану из-под прилавка кое-что редкое." },
			{ goal = { t = "gold", n = 1000, one = true }, reward = { boon( "haggle" ), gold( 800 ) },
				text = "Теперь всерьёз: тысяча золотых за один заход. Сделаешь, и мы станем партнёрами, а не клиентами." },
		},
	},
	{
		id = "alchemist", name = "Алхимик", icon = "q_alchemist",
		done = "Лаборатория в порядке, реактивы не взрываются. Почти. Заходи за советом, я всё равно не сплю.",
		steps = {
			{ goal = { t = "build", id = "alchemy", n = 1 }, reward = { gold( 200 ), spell( 4 ) },
				text = "Без колбы я не алхимик, а просто человек в очках. Поставь в убежище алхимию, и начнём работу." },
			{ goal = { t = "brew", n = 2 }, reward = { gold( 400 ), keys( 1 ) },
				text = "Теория ничего не стоит без пузырьков. Свари мне пару зелий и постарайся не дышать над котлом." },
			{ goal = { t = "bring", cat = "fire", n = 2 }, reward = { perk( "EX_REGEN" ), gold( 200 ) },
				text = "Мне не хватает жара. Принеси огненные заклинания: я вытяну из них пламя, а тебе дам живучести." },
			{ goal = { t = "merge", n = 4 }, reward = { spell( 8 ), gold( 400 ) },
				text = "Три слабых заклинания превращаются в одно сильное. Повтори это несколько раз, мне нужны записи." },
			{ goal = { t = "build", id = "alchemy", n = 3 }, reward = { boon( "keen" ), spell( 9 ) },
				text = "Моя мечта: алхимия высшей ступени. Доведи её до конца, и я научу тебя видеть то, что прячут тайники." },
		},
	},
	{
		id = "hunter", name = "Старый охотник", icon = "q_hunter",
		done = "Хозяин Логова мёртв, а ты всё ещё дышишь. Мне нечему тебя учить. Бери посох и не позорь его.",
		steps = {
			{ goal = { t = "kills", zone = 1, n = 40 }, reward = { gold( 300 ) },
				text = "Начнём с мелочи. Отстреляй мне слизней и шахтёров в верхних шахтах, посмотрю, стоит ли с тобой возиться." },
			{ goal = { t = "guards", n = 2 }, reward = { perk( "EX_GUARD" ), gold( 200 ) },
				text = "Мелочь бьёт любой. Теперь крупный зверь: стражи хранилищ. Найди их слабое место." },
			{ goal = { t = "cond", n = 2 }, reward = { spell( 7 ), keys( 1 ) },
				text = "В темноте и орде виден настоящий охотник. Вернись из вылазки с дурным условием, и не один раз." },
			{ goal = { t = "kills", min = 4, n = 60 }, reward = { boon( "perk_slot" ) },
				text = "Лаборатория и храм не прощают ошибок. Покажи мне, кто там охотник, а кто добыча." },
			{ goal = { t = "bosses", n = 1 }, reward = { { t = "wand", id = "last" }, gold( 1000 ) },
				text = "В Логове сидит тот, из-за кого я не выхожу из лагеря. Убей его и вернись. Тогда отдам свой посох." },
		},
	},
	{
		id = "mapper", name = "Картограф", icon = "q_mapper",
		done = "Карта дорисована до самого дна. Белых пятен нет, и это меня даже немного печалит.",
		steps = {
			{ goal = { t = "extract", z = 1, n = 2 }, reward = { keys( 2 ), gold( 200 ) },
				text = "Мне нужны глаза внизу. Сходи и вернись, дважды. Расскажешь, где был пол, а где дыра." },
			{ goal = { t = "locked", n = 1 }, reward = { boon( "gravekeeper" ) },
				text = "Запертый тайник на карте значится крестиком. Открой хоть один, ключи я тебе уже дал." },
			{ goal = { t = "descents", n = 1 }, reward = { boon( "breath" ) },
				text = "Карта кончается там, где кончается первый этаж. Не уходи в портал, а спустись глубже и вернись." },
			{ goal = { t = "events", n = 1 }, reward = { spell( 8 ), keys( 2 ) },
				text = "Иногда внизу кто-то кричит или с неба падает камень. Спаси раненого или дойди до метеорита." },
			{ goal = { t = "depth", n = 1 }, reward = { boon( "insure" ), spell( 10 ) },
				text = "Есть места глубже всех моих карт. Спускайся, пока зоны не кончатся, вернись, и я впишу твоё имя в угол карты." },
		},
	},
}
