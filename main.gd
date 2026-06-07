extends Control

## 游戏主入口 — 状态机驱动核心循环

# ===== 状态枚举 =====
enum GameState { DEALING, PLAYER_TURN, SCORING, SHOP, GAME_OVER }

# ===== 状态属性 =====
var state: GameState = GameState.DEALING

# 核心系统
var _deck: Deck
var _hand_cards: Array[Card] = []        # 当前手牌中的 Card 节点
var _selected_cards: Array[Card] = []    # 当前选中的 Card 节点
var _equipped_jokers: Array[JokerConfig] = []
var _all_joker_configs: Array[JokerConfig] = []

# 关卡进度
var _levels: Array[LevelConfig] = []
var _current_level_idx: int = 0
var _current_level: LevelConfig

# 玩家状态
var _total_score: int = 0
var _remaining_plays: int = 3
var _remaining_discards: int = 2
var _gold: int = 10

# ===== UI 节点引用 =====
var _score_ui: ScoreUI
var _joker_ui: JokerUI
var _shop_ui: ShopUI
var _hand_container: HBoxContainer
var _play_btn: Button
var _discard_btn: Button
var _plays_label: Label
var _discards_label: Label
var _gold_label: Label
var _round_label: Label
var _selected_label: Label
var _game_over_panel: ColorRect
var _game_over_text: Label
var _restart_btn: Button
var _hand_type_label: Label  # 显示当前识别出的牌型
var _deck_count_label: Label  # 牌库剩余张数
var _status_bar: HBoxContainer

# ================================================================
#  启动
# ================================================================

func _ready() -> void:
	_build_ui()
	_load_levels()
	_load_joker_data()
	EventBus.card_clicked.connect(_on_card_clicked)
	EventBus.joker_bought.connect(_on_joker_bought)
	EventBus.shop_closed.connect(_on_shop_closed)
	_start_new_round()

# ================================================================
#  数据加载
# ================================================================

func _load_levels() -> void:
	var path = "res://resources/levels/levels.json"
	var file = FileAccess.open(path, FileAccess.READ)
	if file:
		var json_str = file.get_as_text()
		file.close()
		var json = JSON.new()
		var err = json.parse(json_str)
		if err == OK and json.data is Array:
			for d in json.data:
				var lv = LevelConfig.new()
				lv.level_name = d.get("level_name", "未知")
				lv.target_score = d.get("target_score", 300)
				lv.max_plays = d.get("max_plays", 3)
				lv.max_discards = d.get("max_discards", 2)
				lv.gold_award = d.get("gold_award", 4)
				_levels.append(lv)
			return

	# 备用：硬编码3关
	for data in [
		{ "name": "森林边缘", "score": 300, "plays": 4, "discards": 3, "gold": 4 },
		{ "name": "黑暗洞穴", "score": 500, "plays": 3, "discards": 2, "gold": 6 },
		{ "name": "巨龙之巅", "score": 800, "plays": 3, "discards": 2, "gold": 8 },
	]:
		var lv = LevelConfig.new()
		lv.level_name = data.name
		lv.target_score = data.score
		lv.max_plays = data.plays
		lv.max_discards = data.discards
		lv.gold_award = data.gold
		_levels.append(lv)

func _load_joker_data() -> void:
	var path = "res://resources/jokers/jokers.json"
	var file = FileAccess.open(path, FileAccess.READ)
	if file:
		var json_str = file.get_as_text()
		file.close()
		var json = JSON.new()
		var err = json.parse(json_str)
		if err == OK and json.data is Array:
			for d in json.data:
				var cfg = JokerConfig.new()
				cfg.id = d.get("id", "")
				cfg.name = d.get("name", "未知")
				cfg.description = d.get("description", "")
				cfg.trigger_condition = d.get("trigger", 0)
				cfg.effect_type = d.get("effect", 1)
				cfg.effect_value = d.get("value", 0)
				cfg.required_hand_type = d.get("hand_type", -1)
				cfg.price = d.get("price", 3)
				_all_joker_configs.append(cfg)
			return

	# 备用：内置小丑牌
	var defaults = [
		{ "id": "j_001", "name": "幸运对子", "desc": "打出对子时，倍率+10", "trigger": 0, "effect": 1, "value": 10, "hand": 1, "price": 4 },
		{ "id": "j_002", "name": "慷慨筹码", "desc": "所有出牌筹码+15", "trigger": 0, "effect": 0, "value": 15, "hand": -1, "price": 3 },
		{ "id": "j_003", "name": "贪婪倍率", "desc": "所有出牌倍率+6", "trigger": 0, "effect": 1, "value": 6, "hand": -1, "price": 4 },
		{ "id": "j_004", "name": "顺子大师", "desc": "打出顺子时，倍率×3", "trigger": 0, "effect": 2, "value": 3, "hand": 4, "price": 7 },
		{ "id": "j_005", "name": "同花恋人", "desc": "打出同花时，筹码+35", "trigger": 0, "effect": 0, "value": 35, "hand": 5, "price": 5 },
	]
	for d in defaults:
		var cfg = JokerConfig.new()
		cfg.id = d.id; cfg.name = d.name; cfg.description = d.desc
		cfg.trigger_condition = d.trigger; cfg.effect_type = d.effect
		cfg.effect_value = d.value; cfg.required_hand_type = d.hand; cfg.price = d.price
		_all_joker_configs.append(cfg)

# ================================================================
#  UI 构建（纯代码，无 .tscn 依赖）
# ================================================================

func _build_ui() -> void:
	# 窗口设置
	DisplayServer.window_set_size(Vector2i(1280, 720))
	anchor_right = 1.0
	anchor_bottom = 1.0
	var bg = ColorRect.new()
	bg.color = Color(0.06, 0.06, 0.10)
	bg.size = Vector2(1280, 720)
	bg.mouse_filter = Control.MOUSE_FILTER_IGNORE
	add_child(bg)
	bg.set_anchors_preset(Control.PRESET_FULL_RECT)

	# 装饰性顶栏分隔线
	var top_accent = ColorRect.new()
	top_accent.color = Color(0.20, 0.16, 0.30)
	top_accent.position = Vector2(0, 100)
	top_accent.size = Vector2(1280, 3)
	top_accent.mouse_filter = Control.MOUSE_FILTER_IGNORE
	add_child(top_accent)

	# 装饰性底部色条
	var bottom_accent = ColorRect.new()
	bottom_accent.color = Color(0.20, 0.16, 0.30)
	bottom_accent.position = Vector2(0, 717)
	bottom_accent.size = Vector2(1280, 3)
	bottom_accent.mouse_filter = Control.MOUSE_FILTER_IGNORE
	add_child(bottom_accent)

	# ========== 顶部信息栏 ==========
	var top_bar = HBoxContainer.new()
	top_bar.position = Vector2(0, 0)
	top_bar.size = Vector2(1280, 100)
	add_child(top_bar)

	# 左：分数
	_score_ui = ScoreUI.new()
	_score_ui.custom_minimum_size = Vector2(300, 100)
	_score_ui.size = Vector2(300, 100)
	top_bar.add_child(_score_ui)

	# 中：回合信息
	var info_box = VBoxContainer.new()
	info_box.custom_minimum_size = Vector2(280, 100)
	info_box.size = Vector2(280, 100)
	info_box.alignment = BoxContainer.ALIGNMENT_CENTER
	top_bar.add_child(info_box)

	_round_label = _add_label_to(info_box, "RoundLabel", "第 1 关 · 森林边缘", Vector2(0, 0), 18, Color(0.9, 0.9, 0.6))

	var stats_hbox = HBoxContainer.new()
	info_box.add_child(stats_hbox)

	_plays_label = _add_label_to(stats_hbox, "PlaysLabel", "出牌: 4/4", Vector2(0, 0), 16, Color(0.8, 0.8, 1))
	_discards_label = _add_label_to(stats_hbox, "DiscardsLabel", "  |  弃牌: 3/3", Vector2(0, 0), 16, Color(0.8, 0.8, 1))
	_gold_label = _add_label_to(stats_hbox, "GoldLabel", "  |  💰 10", Vector2(0, 0), 16, Color(1, 0.85, 0.3))

	# 右：小丑牌装备栏
	_joker_ui = JokerUI.new()
	_joker_ui.custom_minimum_size = Vector2(550, 100)
	_joker_ui.size = Vector2(550, 100)
	top_bar.add_child(_joker_ui)

	# ========== 手牌区域 ==========
	var hand_bg = Panel.new()
	hand_bg.position = Vector2(40, 180)
	hand_bg.size = Vector2(1200, 200)
	var hb_style := StyleBoxFlat.new()
	hb_style.bg_color = Color(0.12, 0.12, 0.18)
	hb_style.set_corner_radius_all(10)
	hb_style.border_color = Color(0.22, 0.16, 0.30)
	hb_style.border_width_left = 1
	hb_style.border_width_right = 1
	hb_style.border_width_top = 1
	hb_style.border_width_bottom = 1
	hand_bg.add_theme_stylebox_override("panel", hb_style)
	add_child(hand_bg)

	_hand_container = HBoxContainer.new()
	_hand_container.position = Vector2(60, 190)
	_hand_container.size = Vector2(1160, 200)
	_hand_container.alignment = BoxContainer.ALIGNMENT_CENTER
	add_child(_hand_container)

	# 牌型提示标签
	_hand_type_label = _make_label("请选择牌", Vector2(40, 380), 20, Color(0.6, 0.6, 0.8))
	add_child(_hand_type_label)

	# ========== 状态栏 ==========
	_selected_label = _make_label("已选: 0 张", Vector2(40, 410), 16, Color(0.7, 0.7, 0.7))
	add_child(_selected_label)

	# ========== 操作按钮 ==========
	var btn_bar = HBoxContainer.new()
	btn_bar.position = Vector2(390, 460)
	btn_bar.size = Vector2(500, 50)
	add_child(btn_bar)

	_play_btn = Button.new()
	_play_btn.text = "👉 出牌"
	_play_btn.disabled = true
	_play_btn.custom_minimum_size = Vector2(160, 44)
	_play_btn.pressed.connect(_on_play_pressed)
	btn_bar.add_child(_play_btn)

	btn_bar.add_spacer(true)

	_discard_btn = Button.new()
	_discard_btn.text = "🗑 弃牌"
	_discard_btn.disabled = true
	_discard_btn.custom_minimum_size = Vector2(160, 44)
	_discard_btn.pressed.connect(_on_discard_pressed)
	btn_bar.add_child(_discard_btn)

	# ========== 排序按钮 ==========
	var sort_bar = HBoxContainer.new()
	sort_bar.position = Vector2(390, 520)
	sort_bar.size = Vector2(500, 40)
	add_child(sort_bar)

	var sort_rank_btn = Button.new()
	sort_rank_btn.text = "♠ 按点数"
	sort_rank_btn.custom_minimum_size = Vector2(240, 36)
	sort_rank_btn.pressed.connect(_sort_hand_by_rank)
	sort_bar.add_child(sort_rank_btn)

	sort_bar.add_spacer(true)

	var sort_suit_btn = Button.new()
	sort_suit_btn.text = "♥ 按花色"
	sort_suit_btn.custom_minimum_size = Vector2(240, 36)
	sort_suit_btn.pressed.connect(_sort_hand_by_suit)
	sort_bar.add_child(sort_suit_btn)

	# 牌库计数
	_deck_count_label = _make_label("牌库: 0 张", Vector2(1080, 640), 16, Color(0.5, 0.5, 0.6))
	add_child(_deck_count_label)

	# ========== 商店覆盖层 ==========
	_shop_ui = ShopUI.new()
	_shop_ui.set_anchors_preset(Control.PRESET_FULL_RECT)
	add_child(_shop_ui)

	# ========== 游戏结束覆盖层 ==========
	_game_over_panel = ColorRect.new()
	_game_over_panel.color = Color(0, 0, 0, 0.85)
	_game_over_panel.mouse_filter = Control.MOUSE_FILTER_STOP
	_game_over_panel.set_anchors_preset(Control.PRESET_FULL_RECT)
	_game_over_panel.visible = false
	add_child(_game_over_panel)

	_game_over_text = _make_label("", Vector2(0, 280), 48, Color(1, 1, 1))
	_game_over_text.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	_game_over_text.anchor_left = 0.3
	_game_over_text.anchor_right = 0.7
	_game_over_panel.add_child(_game_over_text)

	var sub_text = _make_label("", Vector2(0, 340), 20, Color(0.7, 0.7, 0.7))
	sub_text.text = "点击重新开始"
	sub_text.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	sub_text.anchor_left = 0.3
	sub_text.anchor_right = 0.7
	_game_over_panel.add_child(sub_text)

	_restart_btn = Button.new()
	_restart_btn.text = "🔄 重新开始"
	_restart_btn.position = Vector2(540, 400)
	_restart_btn.custom_minimum_size = Vector2(200, 50)
	_restart_btn.pressed.connect(_restart_game)
	_game_over_panel.add_child(_restart_btn)


# UI 辅助函数
func _make_label(text: String, pos: Vector2, font_size: int, color: Color) -> Label:
	var lbl = Label.new()
	lbl.text = text
	lbl.position = pos
	lbl.add_theme_font_size_override("font_size", font_size)
	lbl.add_theme_color_override("font_color", color)
	return lbl

func _add_label_to(parent: Node, name: String, text: String, pos: Vector2, font_size: int, color: Color) -> Label:
	var lbl = _make_label(text, pos, font_size, color)
	lbl.name = name
	parent.add_child(lbl)
	return lbl

# ================================================================
#  回合生命周期
# ================================================================

func _start_new_round() -> void:
	_total_score = 0
	_current_level = _levels[_current_level_idx]
	_remaining_plays = _current_level.max_plays
	_remaining_discards = _current_level.max_discards

	_deck = Deck.new()
	_deck.create_standard_deck()

	_update_stats_ui()
	_round_label.text = "第 %d 关 · %s" % [_current_level_idx + 1, _current_level.level_name]
	_score_ui.set_target(_current_level.target_score)
	_score_ui.reset_score()
	_hand_type_label.text = "请选择牌 (最多5张)"
	_selected_label.text = "已选: 0 张"

	_deal_hand()
	_update_deck_count()
	state = GameState.PLAYER_TURN
	EventBus.hand_dealt.emit()
	EventBus.next_round_started.emit()

func _deal_hand() -> void:
	# 清除旧手牌
	for card in _hand_cards:
		if is_instance_valid(card):
			card.queue_free()
	_hand_cards.clear()
	_selected_cards.clear()

	# 发8张牌
	var configs = _deck.draw(8)
	for cfg in configs:
		var card = Card.new()
		card.setup(cfg)
		_hand_container.add_child(card)
		_hand_cards.append(card)

	_update_action_buttons()
	_update_deck_count()

# ================================================================
#  核心交互：选择 / 出牌 / 弃牌
# ================================================================

func _on_card_clicked(card: Card) -> void:
	if state != GameState.PLAYER_TURN:
		return

	if card.selected:
		# 取消选中
		card.selected = false
		_selected_cards.erase(card)
		AudioManager.play_sfx("deselect")
	else:
		# 选中（最多5张）
		if _selected_cards.size() >= 5:
			return
		card.selected = true
		_selected_cards.append(card)
		AudioManager.play_sfx("select")

	_selected_label.text = "已选: %d 张" % _selected_cards.size()

	# 动态预览牌型
	if _selected_cards.size() >= 1:
		var info = ScoreCalculator.identify_hand(_selected_cards)
		var name = Globals.HAND_TYPE_NAMES[info.hand_type]
		var base = ScoreCalculator.get_hand_base(info.hand_type)
		var chips = ScoreCalculator.calculate_total_chips(info.hand_type, _selected_cards)
		_hand_type_label.text = "%s  |  筹码 %d  ×  倍率 %d" % [name, chips, base.mult]
	else:
		_hand_type_label.text = "请选择牌 (最多5张)"

	_update_action_buttons()

func _update_action_buttons() -> void:
	_play_btn.disabled = _selected_cards.is_empty()
	_discard_btn.disabled = _selected_cards.is_empty() or _remaining_discards <= 0

func _on_play_pressed() -> void:
	if state != GameState.PLAYER_TURN or _selected_cards.is_empty():
		return
	state = GameState.SCORING
	AudioManager.play_sfx("play")

	var played = _selected_cards.duplicate()
	var hand_info = ScoreCalculator.identify_hand(played)
	var hand_type = hand_info.hand_type

	# 基础分
	var base = ScoreCalculator.get_hand_base(hand_type)
	var base_chips = ScoreCalculator.calculate_total_chips(hand_type, played)

	# 小丑效果
	var joker_result = JokerEffectResolver.resolve(_equipped_jokers, hand_type, played)
	var joker_chips = joker_result.chips_added
	var joker_mult = joker_result.mult_added
	var x_mults = joker_result.x_mult_list
	var triggered_names = joker_result.triggered_names

	# 最终计算
	var final_chips = base_chips + joker_chips
	var final_mult = base.mult + joker_mult
	for x in x_mults:
		final_mult *= x

	var round_score = final_chips * final_mult
	_total_score += round_score

	# 发送事件
	EventBus.score_calculated.emit(final_chips, final_mult, round_score)
	_score_ui.show_scoring_breakdown(
		base_chips, base.mult,
		joker_chips, joker_mult,
		x_mults, triggered_names,
		final_chips, final_mult, round_score
	)

	# 移除打出的牌
	for card in played:
		_hand_cards.erase(card)
		_hand_container.remove_child(card)
		card.queue_free()
	_selected_cards.clear()

	# 补牌
	var new_cfgs = _deck.draw(played.size())
	for cfg in new_cfgs:
		var card = Card.new()
		card.setup(cfg)
		_hand_container.add_child(card)
		_hand_cards.append(card)

		_update_deck_count()

	# 消耗出牌次数
	_remaining_plays -= 1
	EventBus.plays_changed.emit(_remaining_plays)
	_update_stats_ui()
	EventBus.round_score_updated.emit(_total_score, _current_level.target_score)

	# 检查胜负
	if _total_score >= _current_level.target_score:
		EventBus.round_cleared.emit()
		await get_tree().create_timer(0.8).timeout
		if _current_level_idx < _levels.size() - 1:
			_current_level_idx += 1
			_gold += _current_level.gold_award
			_update_stats_ui()
			_open_shop()
		else:
			_game_over(true)
	elif _remaining_plays <= 0:
		await get_tree().create_timer(0.5).timeout
		_game_over(false)
	else:
		state = GameState.PLAYER_TURN
		_hand_type_label.text = "请选择牌 (最多5张)"
		_update_action_buttons()

func _on_discard_pressed() -> void:
	if state != GameState.PLAYER_TURN or _selected_cards.is_empty() or _remaining_discards <= 0:
		return
	state = GameState.DEALING
	AudioManager.play_sfx("discard")

	var discarded = _selected_cards.duplicate()
	var discard_cfgs: Array[CardConfig] = []

	for card in discarded:
		discard_cfgs.append(card.config)
		_hand_cards.erase(card)
		_hand_container.remove_child(card)
		card.queue_free()
	_selected_cards.clear()
	_selected_label.text = "已选: 0 张"

	_deck.add_to_discard(discard_cfgs)

	# 补牌
	var new_cfgs = _deck.draw(discarded.size())
	for cfg in new_cfgs:
		var card = Card.new()
		card.setup(cfg)
		_hand_container.add_child(card)
		_hand_cards.append(card)

	_remaining_discards -= 1
	EventBus.discards_changed.emit(_remaining_discards)
	_update_stats_ui()

	state = GameState.PLAYER_TURN
	_hand_type_label.text = "请选择牌 (最多5张)"
	_update_action_buttons()
	_update_deck_count()

# ================================================================
#  商店
# ================================================================

func _open_shop() -> void:
	state = GameState.SHOP
	AudioManager.play_sfx("shop")
	_shop_ui.open(_all_joker_configs, _gold)
	_score_ui.breakdown_label.text = "🎉 通过！进入商店"

func _on_joker_bought(joker_cfg) -> void:
	if joker_cfg == null:
		# 刷新操作，只更新金币
		_gold -= 1
		_shop_ui.update_gold(_gold)
		_update_stats_ui()
		_shop_ui.open(_all_joker_configs, _gold)
		return

	if _gold < joker_cfg.price:
		return
	if _equipped_jokers.size() >= 5:
		return

	_gold -= joker_cfg.price
	_equipped_jokers.append(joker_cfg)
	_joker_ui.update_jokers(_equipped_jokers)
	_update_stats_ui()
	_shop_ui.update_gold(_gold)
	_shop_ui.refresh_button_states()

func _on_shop_closed() -> void:
	_start_new_round()

# ================================================================
#  游戏结束
# ================================================================

func _game_over(won: bool) -> void:
	state = GameState.GAME_OVER
	if won:
		_game_over_text.text = "🎉 恭喜通关！"
		AudioManager.play_sfx("win")
	else:
		_game_over_text.text = "💀 游戏结束\n得分: %d / %d" % [_total_score, _current_level.target_score]
		AudioManager.play_sfx("fail")
	_game_over_panel.visible = true
	EventBus.game_over.emit(won)

func _restart_game() -> void:
	_current_level_idx = 0
	_gold = 10
	_equipped_jokers.clear()
	_joker_ui.update_jokers(_equipped_jokers)
	_game_over_panel.visible = false
	_start_new_round()

# ================================================================
#  手牌排序
# ================================================================

func _sort_hand_by_rank() -> void:
	if _hand_cards.is_empty():
		return
	_hand_cards.sort_custom(_sort_rank_cmp)
	_reorder_hand_container()

func _sort_hand_by_suit() -> void:
	if _hand_cards.is_empty():
		return
	_hand_cards.sort_custom(_sort_suit_cmp)
	_reorder_hand_container()

static func _sort_rank_cmp(a: Card, b: Card) -> bool:
	return a.config.rank < b.config.rank

static func _sort_suit_cmp(a: Card, b: Card) -> bool:
	if a.config.suit != b.config.suit:
		return a.config.suit < b.config.suit
	return a.config.rank < b.config.rank

func _reorder_hand_container() -> void:
	for card in _hand_cards:
		_hand_container.move_child(card, -1)

# ================================================================
#  工具
# ================================================================

func _update_stats_ui() -> void:
	_plays_label.text = "出牌: %d/%d" % [_remaining_plays, _current_level.max_plays]
	_discards_label.text = "  |  弃牌: %d/%d" % [_remaining_discards, _current_level.max_discards]
	_gold_label.text = "  |  💰 %d" % [_gold]

func _update_deck_count() -> void:
	_deck_count_label.text = "牌库: %d 张" % _deck.cards.size()
