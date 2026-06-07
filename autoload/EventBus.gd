extends Node

## 全局事件总线 — 解耦 UI 与核心逻辑

# === 卡片事件 ===
@warning_ignore("unused_signal")
signal card_clicked(card)              # 玩家点击了某张牌
@warning_ignore("unused_signal")
signal hand_dealt()                    # 发牌完成

# === 出牌/弃牌事件 ===
@warning_ignore("unused_signal")
signal cards_played(cards)             # 玩家确认出牌（cards: Array[Card]）
@warning_ignore("unused_signal")
signal cards_discarded(cards)          # 玩家弃牌
@warning_ignore("unused_signal")
signal plays_changed(remaining: int)
@warning_ignore("unused_signal")
signal discards_changed(remaining: int)

# === 分数事件 ===
@warning_ignore("unused_signal")
signal score_calculated(chips: int, mult: int, final_score: int)  # 单次出牌结算详情
@warning_ignore("unused_signal")
signal round_score_updated(total: int, target: int)               # 累计分数更新
@warning_ignore("unused_signal")
signal round_cleared()                                             # 本关达标

# === 商店事件 ===
@warning_ignore("unused_signal")
signal shop_opened()
@warning_ignore("unused_signal")
signal shop_closed()
@warning_ignore("unused_signal")
signal joker_bought(joker_cfg)         # 购买了小丑牌

# === 游戏事件 ===
@warning_ignore("unused_signal")
signal game_over(won: bool)
@warning_ignore("unused_signal")
signal next_round_started()
