class_name CardConfig extends Resource

## 扑克牌配置数据

@export var suit: int = Globals.Suit.HEARTS     # 花色（引用 Globals.Suit）
@export var rank: int = 2                        # 点数 2~14（J=11 Q=12 K=13 A=14）

## 获取点数显示字符
func get_rank_display() -> String:
    match rank:
        11: return "J"
        12: return "Q"
        13: return "K"
        14: return "A"
        _:  return str(rank)

## 获取筹码值（Balatro 规则）
func get_chip_value() -> int:
    match rank:
        11, 12, 13: return 10   # J/Q/K
        14: return 11            # A
        _: return rank           # 2~10
