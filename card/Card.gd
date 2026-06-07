class_name Card extends Control

## 扑克牌实例节点 — 圆角卡牌 + 悬停动画 + 点击反馈

var config: CardConfig                    # 引用配置数据
var selected: bool = false :              # 选中状态
	set(val):
		selected = val
		_update_visual()

# 子节点引用
var _bg: Panel
var _rank_label: Label
var _suit_label: Label
var _select_highlight: ColorRect
var _hover_highlight: ColorRect

const CARD_W := 110
const CARD_H := 154

func _ready() -> void:
	mouse_filter = Control.MOUSE_FILTER_STOP
	_build_ui()
	if config:
		_apply_config_to_ui()

func _build_ui() -> void:
	size = Vector2(CARD_W, CARD_H)
	custom_minimum_size = size

	# 卡片背景（Panel + StyleBoxFlat 实现圆角+阴影）
	_bg = Panel.new()
	var style := StyleBoxFlat.new()
	style.bg_color = Color(0.97, 0.97, 0.95)
	style.set_corner_radius_all(6)
	style.border_width_left = 1
	style.border_width_right = 1
	style.border_width_top = 1
	style.border_width_bottom = 1
	style.border_color = Color(0.45, 0.45, 0.45)
	style.shadow_color = Color(0, 0, 0, 0.18)
	style.shadow_size = 4
	style.shadow_offset = Vector2(1, 2)
	_bg.add_theme_stylebox_override("panel", style)
	_bg.size = size
	_bg.mouse_filter = Control.MOUSE_FILTER_IGNORE
	add_child(_bg)

	# 悬停高亮
	_hover_highlight = ColorRect.new()
	_hover_highlight.size = size
	_hover_highlight.color = Color(1, 1, 1, 0)
	_hover_highlight.mouse_filter = Control.MOUSE_FILTER_IGNORE
	add_child(_hover_highlight)

	# 点数标签
	_rank_label = Label.new()
	_rank_label.position = Vector2(8, 4)
	_rank_label.add_theme_font_size_override("font_size", 22)
	add_child(_rank_label)

	# 花色标签
	_suit_label = Label.new()
	_suit_label.position = Vector2(8, 30)
	_suit_label.add_theme_font_size_override("font_size", 20)
	add_child(_suit_label)

	# 选中高亮
	_select_highlight = ColorRect.new()
	_select_highlight.size = size
	_select_highlight.color = Color(1, 0.84, 0, 0.2)
	_select_highlight.visible = false
	_select_highlight.mouse_filter = Control.MOUSE_FILTER_IGNORE
	add_child(_select_highlight)

func setup(cfg: CardConfig) -> void:
	config = cfg
	if _rank_label:
		_apply_config_to_ui()
	selected = false

## 将配置数据刷新到 UI 控件
func _apply_config_to_ui() -> void:
	_rank_label.text = config.get_rank_display()
	_suit_label.text = Globals.SUIT_SYMBOLS[config.suit]
	var is_red = config.suit in [Globals.Suit.HEARTS, Globals.Suit.DIAMONDS]
	var color = Color(0.85, 0.1, 0.1) if is_red else Color(0.1, 0.1, 0.1)
	_rank_label.add_theme_color_override("font_color", color)
	_suit_label.add_theme_color_override("font_color", color)

	# 右上角小点数（可选）
	_rank_label.add_theme_color_override("font_shadow_color", Color(0, 0, 0, 0.05))

func _update_visual() -> void:
	if not _select_highlight:
		return
	_select_highlight.visible = selected
	position.y = -16 if selected else 0

func set_hovered(hovered: bool) -> void:
	# 悬停高亮 + 缩放动画
	_hover_highlight.color = Color(1, 1, 1, 0.12) if hovered else Color(1, 1, 1, 0)
	var tween = create_tween().set_trans(Tween.TRANS_BOUNCE).set_ease(Tween.EASE_OUT)
	tween.tween_property(self, "scale", Vector2(1.06, 1.06) if hovered else Vector2(1.0, 1.0), 0.12)

## 点击脉冲反馈
func play_click_feedback() -> void:
	var tween = create_tween().set_trans(Tween.TRANS_BOUNCE).set_ease(Tween.EASE_OUT)
	tween.tween_property(self, "scale", Vector2(0.94, 0.94), 0.06)
	tween.tween_property(self, "scale", Vector2(1.06 if selected else 1.0, 1.06 if selected else 1.0), 0.1)

func _gui_input(event: InputEvent) -> void:
	if event is InputEventMouseMotion:
		set_hovered(true)
	if event is InputEventMouseButton and event.pressed and event.button_index == MOUSE_BUTTON_LEFT:
		play_click_feedback()
		EventBus.card_clicked.emit(self)

func _mouse_exit() -> void:
	set_hovered(false)
