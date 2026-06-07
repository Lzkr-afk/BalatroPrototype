class_name JokerUI extends Control

## 小丑牌装备栏 — 显示已装备的小丑牌（最多5张）

const MAX_JOKERS := 5
var _slots: Array = []

var _container: HBoxContainer
var _empty_hint: Label

func _ready() -> void:
    _build_base_ui()
    _build_slots()

func _build_base_ui() -> void:
    _container = HBoxContainer.new()
    _container.name = "Container"
    _container.size = Vector2(550, 100)
    add_child(_container)

    _empty_hint = Label.new()
    _empty_hint.name = "EmptyHint"
    _empty_hint.text = "（尚未装备小丑牌）"
    _empty_hint.position = Vector2(20, 30)
    _empty_hint.add_theme_font_size_override("font_size", 14)
    _empty_hint.add_theme_color_override("font_color", Color(0.5, 0.5, 0.5))
    add_child(_empty_hint)

func _build_slots() -> void:
    for i in range(MAX_JOKERS):
        var slot = VBoxContainer.new()
        slot.custom_minimum_size = Vector2(100, 80)
        slot.size = Vector2(100, 80)
        slot.alignment = BoxContainer.ALIGNMENT_CENTER

        var bg = ColorRect.new()
        bg.size = Vector2(100, 80)
        bg.color = Color(0.25, 0.15, 0.3, 0.5)
        bg.mouse_filter = Control.MOUSE_FILTER_IGNORE
        slot.add_child(bg)

        var name_lbl = Label.new()
        name_lbl.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
        name_lbl.add_theme_font_size_override("font_size", 11)
        name_lbl.add_theme_color_override("font_color", Color(0.9, 0.6, 0.2))
        slot.add_child(name_lbl)

        var desc_lbl = Label.new()
        desc_lbl.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
        desc_lbl.add_theme_font_size_override("font_size", 9)
        desc_lbl.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
        slot.add_child(desc_lbl)

        slot.visible = false
        _container.add_child(slot)
        _slots.append({ "node": slot, "name_lbl": name_lbl, "desc_lbl": desc_lbl, "bg": bg })

func update_jokers(joker_configs: Array) -> void:
    _empty_hint.visible = joker_configs.is_empty()

    for i in range(MAX_JOKERS):
        if i < _slots.size():
            var slot = _slots[i]
            if i < joker_configs.size():
                var cfg = joker_configs[i]
                slot.name_lbl.text = cfg.name
                slot.desc_lbl.text = cfg.description
                slot.bg.color = Color(0.3, 0.18, 0.35, 0.8)
                slot.node.visible = true
            else:
                slot.node.visible = false
