class_name ShopUI extends Control

## 商店界面 — 全屏覆盖层，构建全部 UI 在代码中

var _all_joker_configs: Array = []
var _current_offers: Array = []
var _gold: int = 0
var _joker_slots: Array = []

# UI 引用（由 _build_ui 创建）
var _panel: ColorRect
var _title: Label
var _offers_container: HBoxContainer
var _refresh_btn: Button
var _next_btn: Button
var _gold_label: Label
var _empty_label: Label
var _buy_feedback: Label

func _ready() -> void:
    visible = false
    _build_ui()

func _build_ui() -> void:
    # 半透明背景
    _panel = ColorRect.new()
    _panel.color = Color(0.05, 0.05, 0.1, 0.95)
    _panel.set_anchors_preset(Control.PRESET_FULL_RECT)
    _panel.mouse_filter = Control.MOUSE_FILTER_IGNORE
    add_child(_panel)

    # 标题
    _title = Label.new()
    _title.text = "🏪 商  店"
    _title.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
    _title.position = Vector2(0, 30)
    _title.size = Vector2(1280, 50)
    _title.add_theme_font_size_override("font_size", 36)
    _title.add_theme_color_override("font_color", Color(1, 0.85, 0.3))
    add_child(_title)

    # 金币显示
    _gold_label = Label.new()
    _gold_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
    _gold_label.position = Vector2(0, 80)
    _gold_label.size = Vector2(1280, 30)
    _gold_label.add_theme_font_size_override("font_size", 20)
    _gold_label.add_theme_color_override("font_color", Color(1, 0.85, 0.3))
    add_child(_gold_label)

    # 空提示
    _empty_label = Label.new()
    _empty_label.text = "无可用的小丑牌"
    _empty_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
    _empty_label.position = Vector2(0, 200)
    _empty_label.size = Vector2(1280, 40)
    _empty_label.add_theme_font_size_override("font_size", 28)
    _empty_label.add_theme_color_override("font_color", Color(0.6, 0.6, 0.6))
    _empty_label.visible = false
    add_child(_empty_label)

    # 购买反馈
    _buy_feedback = Label.new()
    _buy_feedback.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
    _buy_feedback.position = Vector2(0, 130)
    _buy_feedback.size = Vector2(1280, 30)
    _buy_feedback.add_theme_font_size_override("font_size", 18)
    _buy_feedback.add_theme_color_override("font_color", Color(0.4, 0.9, 0.4))
    add_child(_buy_feedback)

    # 商品容器
    _offers_container = HBoxContainer.new()
    _offers_container.position = Vector2(190, 170)
    _offers_container.size = Vector2(900, 300)
    _offers_container.alignment = BoxContainer.ALIGNMENT_CENTER
    _offers_container.add_theme_constant_override("separation", 30)
    add_child(_offers_container)

    # 按钮栏
    var btn_box = HBoxContainer.new()
    btn_box.position = Vector2(390, 500)
    btn_box.size = Vector2(500, 50)
    add_child(btn_box)

    _refresh_btn = Button.new()
    _refresh_btn.text = "🔄 刷新 ($1)"
    _refresh_btn.custom_minimum_size = Vector2(180, 44)
    _refresh_btn.pressed.connect(_on_refresh_pressed)
    btn_box.add_child(_refresh_btn)

    btn_box.add_spacer(true)

    _next_btn = Button.new()
    _next_btn.text = "▶ 下一关"
    _next_btn.custom_minimum_size = Vector2(180, 44)
    _next_btn.pressed.connect(_on_next_round_pressed)
    btn_box.add_child(_next_btn)

    # 建造3个槽位
    for i in range(3):
        var slot = _create_joker_slot(i)
        _offers_container.add_child(slot)
        _joker_slots.append(slot)

func _create_joker_slot(index: int) -> Control:
    var container = VBoxContainer.new()
    container.custom_minimum_size = Vector2(240, 280)
    container.size = Vector2(240, 280)
    container.alignment = BoxContainer.ALIGNMENT_CENTER

    var bg = ColorRect.new()
    bg.size = Vector2(240, 280)
    bg.color = Color(0.15, 0.15, 0.2)
    bg.mouse_filter = Control.MOUSE_FILTER_IGNORE
    container.add_child(bg)

    var name_lbl = Label.new()
    name_lbl.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
    name_lbl.add_theme_font_size_override("font_size", 20)
    name_lbl.add_theme_color_override("font_color", Color(0.9, 0.6, 0.2))
    name_lbl.position = Vector2(0, 20)
    name_lbl.size = Vector2(240, 30)
    container.add_child(name_lbl)

    var desc_lbl = Label.new()
    desc_lbl.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
    desc_lbl.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
    desc_lbl.custom_minimum_size = Vector2(200, 80)
    desc_lbl.add_theme_font_size_override("font_size", 14)
    desc_lbl.add_theme_color_override("font_color", Color(0.8, 0.8, 0.9))
    desc_lbl.position = Vector2(20, 70)
    desc_lbl.size = Vector2(200, 80)
    container.add_child(desc_lbl)

    var price_lbl = Label.new()
    price_lbl.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
    price_lbl.add_theme_font_size_override("font_size", 22)
    price_lbl.add_theme_color_override("font_color", Color(1, 0.85, 0.3))
    price_lbl.position = Vector2(0, 160)
    price_lbl.size = Vector2(240, 30)
    container.add_child(price_lbl)

    var buy_btn = Button.new()
    buy_btn.text = "购买"
    buy_btn.custom_minimum_size = Vector2(140, 40)
    buy_btn.position = Vector2(50, 210)
    container.add_child(buy_btn)

    container.set_meta("name_lbl", name_lbl)
    container.set_meta("desc_lbl", desc_lbl)
    container.set_meta("price_lbl", price_lbl)
    container.set_meta("buy_btn", buy_btn)
    container.set_meta("bg", bg)
    container.set_meta("joker_cfg", null)

    buy_btn.pressed.connect(_on_buy_pressed.bind(index))

    return container

# ===== 公开接口 =====

func open(all_joker_configs: Array, player_gold: int) -> void:
    _all_joker_configs = all_joker_configs
    _gold = player_gold
    _refresh_offers()
    visible = true
    _buy_feedback.text = ""
    EventBus.shop_opened.emit()

func update_gold(gold: int) -> void:
    _gold = gold
    _gold_label.text = "💰 持有金币: %d" % _gold

## 仅刷新购买按钮状态（不重置商店、不清空反馈文字）
func refresh_button_states() -> void:
    for i in range(_joker_slots.size()):
        var slot = _joker_slots[i]
        var cfg = slot.get_meta("joker_cfg")
        if cfg:
            var buy_btn: Button = slot.get_meta("buy_btn")
            buy_btn.disabled = (_gold < cfg.price)

# ===== 内部逻辑 =====

func _refresh_offers() -> void:
    if _all_joker_configs.is_empty():
        _empty_label.visible = true
        return

    var pool = _all_joker_configs.duplicate()
    pool.shuffle()
    _current_offers = pool.slice(0, min(3, pool.size()))

    _gold_label.text = "💰 持有金币: %d" % _gold

    for i in range(min(_joker_slots.size(), 3)):
        var slot = _joker_slots[i]
        var cfg = _current_offers[i] if i < _current_offers.size() else null
        slot.set_meta("joker_cfg", cfg)

        var name_lbl: Label = slot.get_meta("name_lbl")
        var desc_lbl: Label = slot.get_meta("desc_lbl")
        var price_lbl: Label = slot.get_meta("price_lbl")
        var buy_btn: Button = slot.get_meta("buy_btn")
        var bg: ColorRect = slot.get_meta("bg")

        if cfg:
            name_lbl.text = cfg.name
            desc_lbl.text = cfg.description
            price_lbl.text = "💰 %d" % cfg.price
            buy_btn.disabled = (_gold < cfg.price)
            buy_btn.visible = true
            bg.color = Color(0.2, 0.2, 0.28)
        else:
            name_lbl.text = ""
            desc_lbl.text = ""
            price_lbl.text = ""
            buy_btn.visible = false
            bg.color = Color(0.1, 0.1, 0.12)

    _empty_label.visible = _current_offers.is_empty()

func _on_buy_pressed(index: int) -> void:
    if index >= _joker_slots.size():
        return
    var slot = _joker_slots[index]
    var cfg = slot.get_meta("joker_cfg")
    if cfg == null:
        return
    if _gold < cfg.price:
        _buy_feedback.text = "金币不足！"
        return

    EventBus.joker_bought.emit(cfg)
    _buy_feedback.text = "✅ 购买了「%s」！" % cfg.name

    # 从当前展示移除
    _current_offers[index] = null
    slot.set_meta("joker_cfg", null)
    slot.get_meta("buy_btn").visible = false
    slot.get_meta("name_lbl").text = "已售罄"

func _on_refresh_pressed() -> void:
    if _gold < 1:
        _buy_feedback.text = "金币不足，无法刷新！"
        return
    # 通知 main.gd 扣钱并刷新
    EventBus.joker_bought.emit(null)

func _on_next_round_pressed() -> void:
    visible = false
    EventBus.shop_closed.emit()
