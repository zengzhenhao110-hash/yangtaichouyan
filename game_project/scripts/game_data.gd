class_name GameData
extends RefCounted

const FACTION_NAMES := {
	"tech": "科技风口",
	"wealth": "暴富凡尔赛",
	"jianghu": "江湖沧桑",
	"abstract": "抽象整活",
}

const FACTION_COLORS := {
	"tech": Color(0.24, 0.72, 1.0, 1.0),
	"wealth": Color(1.0, 0.78, 0.24, 1.0),
	"jianghu": Color(0.22, 0.85, 0.68, 1.0),
	"abstract": Color(0.84, 0.44, 1.0, 1.0),
}

const RARITY_NAMES := {
	"common": "普通",
	"rare": "稀有",
	"epic": "史诗",
	"legendary": "传说",
	"mythic": "神话",
}

const TALENTS := [
	{
		"id": "watch_glint",
		"name": "名表反光",
		"desc": "红区弹灰暴击倍率额外 +0.5x，暴富派卡牌逼格 +25%",
	},
	{
		"id": "iron_lung",
		"name": "铁肺老烟枪",
		"desc": "深吸时呛咳积累速度降低 35%，气场上限 +2",
	},
	{
		"id": "wind_palm",
		"name": "古法防风掌",
		"desc": "烟灰韧性大幅提升，掉灰阈值提高到 25mm，悬灰倍率更快拉满",
	},
	{
		"id": "social_aura",
		"name": "社牛大心脏",
		"desc": "每打出一张卡露馅增量 -20%，吐烟圈冻结时间延长至 6 秒",
	},
	{
		"id": "abstract_king",
		"name": "抽象带师",
		"desc": "抽象派卡牌全部 -1 气场消耗（最低 0），连招更丝滑",
	},
]

var levels: Array = []
var cards: Array = []
var quizzing_questions: Array = []
var easter_eggs: Array = []


func load_all() -> void:
	var lv := _load_json("res://resources/data/levels.json")
	if lv.has("levels"):
		levels = lv["levels"]
	var cd := _load_json("res://resources/data/cards.json")
	if cd.has("cards"):
		cards = cd["cards"]
	var qz := _load_json("res://resources/data/quizzing_dialogues.json")
	if qz.has("questions"):
		quizzing_questions = qz["questions"]
	var ee := _load_json("res://resources/data/easter_eggs.json")
	if ee.has("easter_eggs"):
		easter_eggs = ee["easter_eggs"]


func _load_json(path: String) -> Dictionary:
	if not FileAccess.file_exists(path):
		push_warning("Missing JSON file: " + path)
		return {}
	var f := FileAccess.open(path, FileAccess.READ)
	if f == null:
		return {}
	var txt := f.get_as_text()
	var parsed = JSON.parse_string(txt)
	if parsed is Dictionary:
		return parsed
	return {}


func get_level_1() -> Dictionary:
	for lv in levels:
		if int(lv.get("id", 0)) == 1:
			return lv
	return {
		"id": 1,
		"name": "城中村握手楼阳台",
		"target_score": 2500,
		"wind": 1,
	}


func get_quiz_level_1() -> Dictionary:
	for q in quizzing_questions:
		if int(q.get("level_id", 0)) == 1:
			return q
	return {
		"npc": "阿强",
		"question": "哥，你真在华尔街扫过货啊？那咱俩咋还合租城中村握手楼呢？",
		"fail_penalty_suspicion": 25,
	}


func get_card_by_id(card_id: String) -> Dictionary:
	for c in cards:
		if str(c.get("id", "")) == card_id:
			return c
	return {}
