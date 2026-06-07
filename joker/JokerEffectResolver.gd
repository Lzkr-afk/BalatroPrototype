class_name JokerEffectResolver extends RefCounted

## 小丑牌效果解析器 — 遍历已装备的小丑牌，判断触发条件并累计加成

## 返回值: { chips_added, mult_added, x_mult_list, triggered_names }
static func resolve(
    joker_configs: Array,
    hand_type: int,
    played_cards: Array
) -> Dictionary:
    var chips := 0
    var mult := 0
    var x_mults: Array[int] = []
    var triggered: Array[String] = []

    for cfg in joker_configs:
        if not _should_trigger(cfg, hand_type):
            continue

        triggered.append(cfg.name)
        match cfg.effect_type:
            JokerConfig.EffectType.ADD_CHIPS:
                chips += cfg.effect_value
            JokerConfig.EffectType.ADD_MULT:
                mult += cfg.effect_value
            JokerConfig.EffectType.X_MULT:
                x_mults.append(cfg.effect_value)

    return {
        "chips_added": chips,
        "mult_added": mult,
        "x_mult_list": x_mults,
        "triggered_names": triggered,
    }

## 判断某张小丑牌是否应该触发
static func _should_trigger(cfg: JokerConfig, hand_type: int) -> bool:
    if cfg.trigger_condition != JokerConfig.TriggerCondition.ON_PLAY:
        return false
    if cfg.required_hand_type != -1 and cfg.required_hand_type != hand_type:
        return false
    return true
