extends Node

## 全局枚举定义

# 扑克花色
enum Suit { HEARTS, DIAMONDS, CLUBS, SPADES }
const SUIT_SYMBOLS := ["♥", "♦", "♣", "♠"]
const SUIT_NAMES := ["红桃", "方块", "梅花", "黑桃"]

# 牌型
enum HandType { HIGH_CARD, PAIR, TWO_PAIR, THREE_OF_KIND, STRAIGHT, FLUSH, FULL_HOUSE, FOUR_OF_KIND, STRAIGHT_FLUSH }
const HAND_TYPE_NAMES := ["高牌", "对子", "两对", "三条", "顺子", "同花", "葫芦", "四条", "同花顺"]
