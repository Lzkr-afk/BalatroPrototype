class_name Deck extends RefCounted

## 牌库 — 管理52张牌的洗牌、发牌、弃牌堆

var cards: Array[CardConfig] = []          # 牌库剩余牌
var discard_pile: Array[CardConfig] = []   # 弃牌堆

## 创建标准52张牌并洗牌
func create_standard_deck() -> void:
    cards.clear()
    discard_pile.clear()
    for suit in [Globals.Suit.HEARTS, Globals.Suit.DIAMONDS, Globals.Suit.CLUBS, Globals.Suit.SPADES]:
        for rank in range(2, 15):  # 2~14
            var cfg = CardConfig.new()
            cfg.suit = suit
            cfg.rank = rank
            cards.append(cfg)
    shuffle()

## 洗牌
func shuffle() -> void:
    cards.shuffle()

## 抽取 N 张牌
func draw(count: int) -> Array[CardConfig]:
    var drawn: Array[CardConfig] = []
    for _i in range(count):
        if cards.is_empty():
            _reshuffle_discard()
            if cards.is_empty():
                break
        drawn.append(cards.pop_back())
    return drawn

## 将牌加入弃牌堆
func add_to_discard(configs: Array[CardConfig]) -> void:
    discard_pile.append_array(configs)

## 弃牌堆洗回牌库
func _reshuffle_discard() -> void:
    if discard_pile.is_empty():
        return
    cards.append_array(discard_pile)
    discard_pile.clear()
    shuffle()
