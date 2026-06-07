class_name ScoreUI extends Control

## 分数面板 — 构建全部 UI 在代码中

var total_score: int = 0
var target_score: int = 0

var round_score_label: Label
var target_label: Label
var breakdown_label: Label
var hand_type_label: Label

func _ready() -> void:
    _build_ui()
    EventBus.round_score_updated.connect(_on_score_updated)
    EventBus.score_calculated.connect(_on_score_calculated)
    EventBus.round_cleared.connect(_on_round_cleared)
    EventBus.next_round_started.connect(_on_next_round)
    _update_display()

func _build_ui() -> void:
    round_score_label = Label.new()
    round_score_label.name = "RoundScoreLabel"
    round_score_label.text = "0"
    round_score_label.position = Vector2(16, 8)
    round_score_label.add_theme_font_size_override("font_size", 42)
    round_score_label.add_theme_color_override("font_color", Color(1, 1, 1))
    add_child(round_score_label)

    target_label = Label.new()
    target_label.name = "TargetLabel"
    target_label.text = "目标: 0"
    target_label.position = Vector2(16, 56)
    target_label.add_theme_font_size_override("font_size", 18)
    target_label.add_theme_color_override("font_color", Color(0.7, 0.7, 0.7))
    add_child(target_label)

    hand_type_label = Label.new()
    hand_type_label.name = "HandTypeLabel"
    hand_type_label.text = ""
    hand_type_label.position = Vector2(16, 78)
    hand_type_label.add_theme_font_size_override("font_size", 16)
    hand_type_label.add_theme_color_override("font_color", Color(0.5, 0.8, 1))
    add_child(hand_type_label)

    breakdown_label = Label.new()
    breakdown_label.name = "BreakdownLabel"
    breakdown_label.text = ""
    breakdown_label.position = Vector2(16, 100)
    breakdown_label.add_theme_font_size_override("font_size", 14)
    breakdown_label.add_theme_color_override("font_color", Color(0.6, 0.9, 0.6))
    breakdown_label.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
    breakdown_label.custom_minimum_size = Vector2(280, 200)
    add_child(breakdown_label)

func set_target(score: int) -> void:
    target_score = score
    _update_display()

func reset_score() -> void:
    total_score = 0
    _update_display()
    breakdown_label.text = ""
    hand_type_label.text = ""

func _on_score_updated(total: int, target: int) -> void:
    total_score = total
    target_score = target
    _update_display()

func _on_score_calculated(chips: int, mult: int, final_score: int) -> void:
    breakdown_label.text = "🧮 %d × %d = %d" % [chips, mult, final_score]

func _on_round_cleared() -> void:
    if breakdown_label.text:
        breakdown_label.text += "  ✅ 达标！"
    else:
        breakdown_label.text = "✅ 达标！"

func _on_next_round() -> void:
    reset_score()

func set_hand_type_text(text: String) -> void:
    hand_type_label.text = text

func _update_display() -> void:
    round_score_label.text = "%d" % total_score
    target_label.text = "目标: %d" % target_score

func show_scoring_breakdown(
    base_chips: int, base_mult: int,
    joker_chips: int, joker_mult: int,
    x_mults: Array, triggered_names: Array,
    final_chips: int, final_mult: int, final_score: int
) -> void:
    var text = "基础: %d × %d\n" % [base_chips, base_mult]
    if not triggered_names.is_empty():
        text += "小丑触发: %s\n" % [", ".join(triggered_names)]
        if joker_chips > 0: text += "  筹码+%d\n" % joker_chips
        if joker_mult > 0: text += "  倍率+%d\n" % joker_mult
        for x in x_mults:
            text += "  倍率×%d\n" % x
    text += "━━━━━━━━━\n"
    text += "最终: %d × %d = %d" % [final_chips, final_mult, final_score]
    breakdown_label.text = text
