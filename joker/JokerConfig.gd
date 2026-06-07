class_name JokerConfig extends Resource

## 小丑牌配置 — 数据驱动，每张牌由外部数据定义

enum TriggerCondition { ON_PLAY, ON_DISCARD, ON_ROUND_START }
enum EffectType { ADD_CHIPS, ADD_MULT, X_MULT }

@export var id: String = ""
@export var name: String = "未命名"
@export var description: String = ""
@export var trigger_condition: TriggerCondition = TriggerCondition.ON_PLAY
@export var effect_type: EffectType = EffectType.ADD_MULT
@export var effect_value: int = 0
## 限制特定牌型才能触发，-1 表示任意牌型
@export var required_hand_type: int = -1
@export var price: int = 3
