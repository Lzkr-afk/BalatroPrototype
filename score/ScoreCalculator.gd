class_name ScoreCalculator extends RefCounted

## 分数计算器 — 识别牌型、计算基础分

## 识别牌型
static func identify_hand(cards: Array) -> Dictionary:
    if cards.is_empty():
        return { "hand_type": Globals.HandType.HIGH_CARD }

    var ranks: Array[int] = []
    for c in cards:
        ranks.append(c.config.rank)
    ranks.sort()

    var suits: Array[int] = []
    for c in cards:
        suits.append(c.config.suit)

    var is_flush: bool = false
    var is_straight: bool = false
    var rank_counts: Dictionary = {}
    var counts: Array[int] = []

    # 统计各点数出现次数
    for r in ranks:
        rank_counts[r] = rank_counts.get(r, 0) + 1

    for v in rank_counts.values():
        counts.append(v)
    counts.sort()

    # 同花判断（至少5张同花色 或 选了5张同花色）
    if cards.size() >= 5:
        # 统计出现最多的花色
        var suit_counts: Dictionary = {}
        for s in suits:
            suit_counts[s] = suit_counts.get(s, 0) + 1
        for v in suit_counts.values():
            if v >= 5:
                is_flush = true
                break

    # 顺子判断（5张连续点数）
    if cards.size() >= 5:
        is_straight = _check_straight(ranks)

    # 根据counts识别牌型
    var hand_type: int

    if is_flush and is_straight:
        hand_type = Globals.HandType.STRAIGHT_FLUSH
    elif 4 in counts:
        hand_type = Globals.HandType.FOUR_OF_KIND
    elif 3 in counts and 2 in counts:
        hand_type = Globals.HandType.FULL_HOUSE
    elif is_flush:
        hand_type = Globals.HandType.FLUSH
    elif is_straight:
        hand_type = Globals.HandType.STRAIGHT
    elif 3 in counts:
        hand_type = Globals.HandType.THREE_OF_KIND
    elif counts.count(2) == 2:
        hand_type = Globals.HandType.TWO_PAIR
    elif 2 in counts:
        hand_type = Globals.HandType.PAIR
    else:
        hand_type = Globals.HandType.HIGH_CARD

    return {
        "hand_type": hand_type,
        "ranks": ranks,
        "rank_counts": rank_counts,
        "is_flush": is_flush,
        "is_straight": is_straight,
    }

## 检查是否顺子（5张连续）
static func _check_straight(ranks: Array) -> bool:
    # 去重取前5张
    var unique = ranks.duplicate()
    unique.reverse()

    # A-2-3-4-5 特殊处理（ wheel ）
    if 14 in unique and 2 in unique and 3 in unique and 4 in unique and 5 in unique:
        return true

    # 取最高的5张检查连续性
    unique = _unique_sorted_desc(ranks)
    if unique.size() < 5:
        return false
    for i in range(4):
        if unique[i] != unique[i + 1] + 1:
            return false
    return true

static func _unique_sorted_desc(arr: Array) -> Array:
    var result: Array = []
    var seen = {}
    var sorted = arr.duplicate()
    sorted.sort()
    sorted.reverse()
    for v in sorted:
        if not seen.has(v):
            seen[v] = true
            result.append(v)
    return result

# ===== 基础分数据 =====

static func get_hand_base(hand_type: int) -> Dictionary:
    match hand_type:
        Globals.HandType.HIGH_CARD:        return { "chips": 5, "mult": 1 }
        Globals.HandType.PAIR:             return { "chips": 10, "mult": 2 }
        Globals.HandType.TWO_PAIR:         return { "chips": 20, "mult": 2 }
        Globals.HandType.THREE_OF_KIND:    return { "chips": 30, "mult": 3 }
        Globals.HandType.STRAIGHT:         return { "chips": 30, "mult": 4 }
        Globals.HandType.FLUSH:            return { "chips": 35, "mult": 4 }
        Globals.HandType.FULL_HOUSE:       return { "chips": 40, "mult": 4 }
        Globals.HandType.FOUR_OF_KIND:     return { "chips": 60, "mult": 7 }
        Globals.HandType.STRAIGHT_FLUSH:   return { "chips": 100, "mult": 8 }
        _:                                 return { "chips": 0, "mult": 0 }

## 计算出牌总筹码（卡牌筹码 + 牌型基础筹码）
static func calculate_total_chips(hand_type: int, cards: Array) -> int:
    var base = get_hand_base(hand_type)
    var card_chips := 0
    for c in cards:
        card_chips += c.config.get_chip_value()
    return card_chips + base.chips
