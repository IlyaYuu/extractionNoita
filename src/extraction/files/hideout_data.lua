-- Убежище: модули, цены, производство, рецепты. Только данные.

EX.HIDE = {
	floor_y = 3388,
	min_time = 90,       -- вылазка короче этого производству не засчитывается
	bottle_price = 30,   -- разлить жидкость из бака во флягу
	reroll_price = 60,   -- сменить условие зоны (разведпост)
	flask = 1000,        -- вмещает одна фляга
	kinds = 12,          -- столько разных жидкостей помещается в бак
	tank = { 1000, 2000, 4000 }, -- вместимость на одну жидкость по уровню лаборатории
	-- сколько заклинаний и какого уровня просит каждый уровень модуля
	spells = { { n = 2, lvl = 2 }, { n = 3, lvl = 4 }, { n = 3, lvl = 6 } },
	forge = { shifts = { 3, 2, 1 }, cap = { 1, 2, 3 } },
	scribe = { lvl = { 2, 4, 6 }, cap = { 1, 2, 2 } },
	mine = { gold = { 40, 90, 160 }, cap = 3 },
	alchemy = { add = { 200, 300, 400 }, list = { "water", "blood", "slime", "oil", "alcohol" } },
	order = { "alchemy", "forge", "scribe", "lookout", "mine", "anchor" },
}

-- price - золото за уровни 1..3; effect - что даёт каждый уровень
EX.HIDE.mods = {
	alchemy = {
		name = "Алхимическая лаборатория", short = "Алхимия", x = -92, color = { 110, 235, 120 }, price = { 400, 1000, 1900 },
		about = "Сливай фляги в бак и вари из них зелья. После вылазок в бак капают простые жидкости.",
		effect = {
			"Бак: по 1000 каждой жидкости, 4 рецепта, +200 жидкости за смену",
			"Бак: по 2000, ещё 5 рецептов, +300 за смену",
			"Бак: по 4000, лечебное зелье и амброзия, +400 за смену",
		},
	},
	forge = {
		name = "Кузница ключей", short = "Кузница", x = -157, color = { 255, 140, 60 }, price = { 350, 900, 1800 },
		about = "Куёт ключи от запертых тайников, пока ты в вылазке.",
		effect = { "1 ключ за 3 смены, на полке 1", "1 ключ за 2 смены, на полке до 2", "1 ключ за смену, на полке до 3" },
	},
	scribe = {
		name = "Скрипторий", short = "Скрипторий", x = -222, color = { 180, 130, 255 }, price = { 400, 1000, 2000 },
		about = "Переписывает свитки: каждую смену готовит случайное заклинание.",
		effect = { "Заклинание 2 уровня за смену, хранит 1", "Заклинание 4 уровня за смену, хранит до 2", "Заклинание 6 уровня за смену, хранит до 2" },
	},
	lookout = {
		name = "Разведпост", short = "Разведпост", x = -290, color = { 100, 180, 255 }, price = { 300, 800, 1600 },
		about = "Разведчики следят за зонами и подсказывают дорогу.",
		effect = { "Можно сменить условие открытой зоны за 60 золота", "Ещё: ближайший тайник всегда виден", "Ещё: хранилище всегда видно" },
	},
	mine = {
		name = "Рудник", short = "Рудник", x = -355, color = { 255, 210, 90 }, price = { 450, 1100, 2100 },
		about = "Добывает золото, пока ты в вылазке. Чем дальше зона, тем больше.",
		effect = { "40 золота за смену (копит 3 смены)", "90 золота за смену (копит 3 смены)", "160 золота за смену (копит 3 смены)" },
	},
	anchor = {
		name = "Якорь портала", short = "Якорь", x = -420, color = { 110, 240, 255 }, price = { 300, 850, 1700 },
		about = "Крепче держит связь с базой: портал забирает тебя быстрее.",
		effect = { "Эвакуация на 2 с быстрее", "Эвакуация на 4 с быстрее", "Эвакуация на 6 с быстрее" },
	},
}

-- out - что получится, need - жидкости из бака, amount - сколько во фляге
EX.HIDE.recipes = {
	{ id = "speed", level = 1, name = "Зелье скорости", out = "magic_liquid_movement_faster", need = { water = 1000, oil = 500 }, gold = 40,
		desc = "Выпей: бежишь заметно быстрее." },
	{ id = "levity", level = 1, name = "Зелье левитации", out = "magic_liquid_faster_levitation", need = { water = 500, alcohol = 1000 }, gold = 40,
		desc = "Выпей: левитация быстрее." },
	{ id = "berserk", level = 1, name = "Зелье берсерка", out = "magic_liquid_berserk", need = { blood = 1000, alcohol = 500 }, gold = 60,
		desc = "Выпей: твои снаряды бьют намного сильнее, и взрывы тоже. Осторожно." },
	{ id = "blink", level = 1, name = "Нестабильный телепорт", out = "magic_liquid_unstable_teleportation", need = { radioactive_liquid = 1000, water = 500 }, gold = 40,
		desc = "Выпей: несколько коротких прыжков наугад. Пригодится, если зажали." },
	{ id = "mana", level = 2, name = "Зелье маны", out = "magic_liquid_mana_regeneration", need = { water = 1500, radioactive_liquid = 1000, alcohol = 500 }, gold = 150,
		desc = "Выпей: мана посоха восстанавливается гораздо быстрее." },
	{ id = "invis", level = 2, name = "Зелье невидимости", out = "magic_liquid_invisibility", need = { oil = 1500, blood = 1000 }, gold = 160,
		desc = "Выпей: враги тебя не видят, пока ты не стреляешь." },
	{ id = "charm", level = 2, name = "Приворотное зелье", out = "magic_liquid_charm", need = { blood = 1500, oil = 500 }, gold = 120,
		desc = "Облей врага: он встанет на твою сторону." },
	{ id = "swift", level = 2, name = "Зелье полёта", out = "magic_liquid_faster_levitation_and_movement", need = { alcohol = 1000, oil = 1000, water = 1000 }, gold = 200,
		desc = "Выпей или облейся: и бег, и левитация быстрее." },
	{ id = "acid", level = 2, name = "Кислота", out = "acid", need = { radioactive_liquid = 1500, alcohol = 500 }, gold = 100,
		desc = "Разъедает камень и врагов. Не пить и не лить на себя." },
	{ id = "ambrosia", level = 3, name = "Амброзия", out = "magic_liquid_protection_all", need = { blood = 1500, lava = 1000, oil = 1500 }, gold = 400,
		desc = "Выпей или облейся: на время почти неуязвим." },
	{ id = "heal", level = 3, name = "Лечебное зелье", out = "magic_liquid_hp_regeneration", need = { blood = 2000, acid = 1000, alcohol = 1000 }, gold = 600, amount = 300,
		desc = "Выпей: здоровье восстанавливается. Фляга неполная, зелье редкое." },
}

-- где взять жидкость (проверено по картам зон и крови врагов)
EX.HIDE.where = {
	water = "вода: есть во всех зонах",
	blood = "кровь: с врагов, особенно с шахтёров и солдат",
	oil = "масло: Шахты и Снежные глубины",
	alcohol = "спирт: в Шахтах",
	radioactive_liquid = "токсичная жижа: Шахты и Джунгли",
	acid = "кислота: Лаборатория, или свари сам",
	lava = "лава: Храм искусства",
	slime = "слизь: из найденных фляг и после вылазок",
}

-- русские названия: сама игра подписывает жидкости на своём языке. Чужие остаются как в моде
EX.HIDE.names = {
	water = "вода", blood = "кровь", slime = "слизь", oil = "масло", alcohol = "спирт", radioactive_liquid = "токсичная жижа", acid = "кислота", lava = "лава",
	urine = "моча", honey = "мёд", blood_fungi = "грибная кровь", blood_worm = "кровь червя", blood_cold = "ледяная кровь",
	magic_liquid_hp_regeneration = "лечебное зелье", magic_liquid_protection_all = "амброзия", magic_liquid_mana_regeneration = "зелье маны",
	magic_liquid_berserk = "зелье берсерка", magic_liquid_invisibility = "зелье невидимости", magic_liquid_movement_faster = "зелье скорости",
	magic_liquid_faster_levitation = "зелье левитации", magic_liquid_faster_levitation_and_movement = "зелье полёта",
	magic_liquid_teleportation = "жидкий телепорт", magic_liquid_unstable_teleportation = "нестабильный телепорт", magic_liquid_charm = "приворотное зелье",
	magic_liquid_polymorph = "превращающее зелье", magic_liquid_worm_attractor = "приманка для червей",
}

-- цвета жидкостей для значков; чужие получают цвет по имени
EX.HIDE.colors = {
	water = { 0.35, 0.55, 0.85 }, blood = { 0.72, 0.08, 0.08 }, slime = { 0.85, 0.45, 0.65 }, oil = { 0.42, 0.34, 0.24 }, alcohol = { 0.80, 0.95, 0.85 },
	radioactive_liquid = { 0.35, 1, 0.20 }, acid = { 0.75, 1, 0.10 }, lava = { 1, 0.45, 0 }, urine = { 0.95, 0.85, 0.15 }, honey = { 0.95, 0.70, 0.20 },
	blood_fungi = { 0.95, 0.40, 0.65 }, blood_worm = { 0.80, 0.72, 0.05 }, blood_cold = { 0.30, 0.45, 0.80 },
	magic_liquid_hp_regeneration = { 0.55, 1, 0.45 }, magic_liquid_protection_all = { 0.95, 0.62, 0.20 }, magic_liquid_mana_regeneration = { 0.10, 1, 0.90 },
	magic_liquid_berserk = { 1, 0.42, 0.42 }, magic_liquid_invisibility = { 0.30, 0.45, 0.80 }, magic_liquid_movement_faster = { 0.76, 0.86, 0.64 },
	magic_liquid_faster_levitation = { 0.85, 1, 0.92 }, magic_liquid_faster_levitation_and_movement = { 0.78, 0.97, 0.40 },
	magic_liquid_teleportation = { 0.50, 1, 0.92 }, magic_liquid_unstable_teleportation = { 0.05, 0.75, 0.90 }, magic_liquid_charm = { 0.76, 0.20, 0.34 },
	magic_liquid_polymorph = { 0.95, 0.55, 0.92 }, magic_liquid_worm_attractor = { 0.55, 0.62, 0.65 },
}
