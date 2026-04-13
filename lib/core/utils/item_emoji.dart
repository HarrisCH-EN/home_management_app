import 'package:home_management_app/core/constants/app_constants.dart';

/// Keyword → emoji mapping, checked in order (first match wins).
/// Put more specific keywords before generic ones.
const _keywordEmojis = [
  // Snacks
  (['饼干', 'cookie', 'biscuit'], '🍪'),
  (['巧克力', 'chocolate', 'cocoa'], '🍫'),
  (['糖果', 'candy', 'sweets'], '🍬'),
  (['薯片', 'chips', 'crisps'], '🥔'),
  (['瓜子', '葵花籽', 'sunflower seed'], '🌻'),
  (['坚果', '核桃', '杏仁', '腰果', 'nut', 'almond', 'walnut', 'cashew'], '🥜'),
  (['冰淇淋', '雪糕', 'ice cream'], '🍦'),
  (['果冻', 'jelly', 'pudding', '布丁'], '🍮'),
  (['爆米花', 'popcorn'], '🍿'),

  // Staple / Grains
  (['面包', '吐司', 'bread', 'toast'], '🍞'),
  (['米', '大米', 'rice'], '🍚'),
  (['面条', '挂面', '面线', '拉面', 'noodle', 'ramen', 'pasta', 'spaghetti'], '🍜'),
  (['饺子', '馄饨', '水饺', 'dumpling'], '🥟'),
  (['蛋糕', 'cake'], '🎂'),
  (['披萨', 'pizza'], '🍕'),
  (['汉堡', 'burger'], '🍔'),
  (['薯条', 'fries', 'french fries'], '🍟'),
  (['寿司', 'sushi'], '🍣'),
  (['三明治', 'sandwich'], '🥪'),
  (['玉米', 'corn'], '🌽'),
  (['红薯', '地瓜', '番薯', 'sweet potato'], '🍠'),

  // Fruits
  (['苹果', 'apple'], '🍎'),
  (['香蕉', 'banana'], '🍌'),
  (['橙', '橘', '柑', 'orange', 'tangerine'], '🍊'),
  (['葡萄', 'grape'], '🍇'),
  (['西瓜', 'watermelon'], '🍉'),
  (['草莓', 'strawberry'], '🍓'),
  (['柠檬', 'lemon'], '🍋'),
  (['桃', 'peach'], '🍑'),
  (['樱桃', 'cherry'], '🍒'),
  (['芒果', 'mango'], '🥭'),
  (['梨', 'pear'], '🍐'),
  (['菠萝', '凤梨', 'pineapple'], '🍍'),
  (['椰子', 'coconut'], '🥥'),
  (['猕猴桃', '奇异果', 'kiwi'], '🥝'),
  (['蓝莓', 'blueberry'], '🫐'),

  // Vegetables
  (['番茄', '西红柿', 'tomato'], '🍅'),
  (['辣椒', 'pepper', 'chili'], '🌶️'),
  (['蘑菇', '香菇', 'mushroom'], '🍄'),
  (['白菜', '青菜', '蔬菜', '生菜', 'cabbage', 'lettuce', 'vegetable'], '🥬'),
  (['胡萝卜', '萝卜', 'carrot'], '🥕'),
  (['洋葱', 'onion'], '🧅'),
  (['大蒜', '蒜', 'garlic'], '🧄'),
  (['黄瓜', 'cucumber'], '🥒'),
  (['茄子', 'eggplant'], '🍆'),
  (['西兰花', '花椰菜', 'broccoli'], '🥦'),
  (['豆', '豆腐', 'bean', 'tofu'], '🫘'),

  // Meat & Dairy
  (['牛肉', 'beef', 'steak'], '🥩'),
  (['鸡', 'chicken'], '🍗'),
  (['鱼', 'fish', 'salmon', '三文鱼'], '🐟'),
  (['虾', 'shrimp', 'prawn'], '🦐'),
  (['螃蟹', '蟹', 'crab'], '🦀'),
  (['蛋', 'egg'], '🥚'),
  (['牛奶', '纯奶', 'milk'], '🥛'),
  (['酸奶', 'yogurt'], '🥛'),
  (['奶酪', '芝士', 'cheese'], '🧀'),
  (['黄油', '奶油', 'butter', 'cream'], '🧈'),
  (['培根', '腊肉', '火腿', 'bacon', 'ham'], '🥓'),
  (['香肠', '腊肠', 'sausage'], '🌭'),

  // Seasonings
  (['酱油', '生抽', '老抽', 'soy sauce'], '🫗'),
  (['醋', 'vinegar'], '🫗'),
  (['盐', 'salt'], '🧂'),
  (['蜂蜜', 'honey'], '🍯'),
  (['罐头', 'canned'], '🥫'),
  (['油', '食用油', '橄榄油', 'oil', 'olive oil'], '🫒'),
  (['番茄酱', 'ketchup', 'tomato sauce'], '🍅'),

  // Drinks
  (['可乐', 'cola', 'soda', '汽水', '碳酸'], '🥤'),
  (['咖啡', 'coffee', 'latte', '拿铁', '美式'], '☕'),
  (['茶', 'tea', '绿茶', '红茶', '乌龙'], '🍵'),
  (['啤酒', 'beer', 'ale'], '🍺'),
  (['红酒', '葡萄酒', 'wine'], '🍷'),
  (['白酒', '威士忌', '伏特加', 'whisky', 'vodka', 'liquor'], '🥃'),
  (['果汁', 'juice'], '🧃'),
  (['水', 'water', '矿泉水'], '💧'),
  (['奶茶', 'milk tea', 'bubble tea'], '🧋'),

  // Medicine
  (['创可贴', 'bandaid', 'band-aid', '止血贴'], '🩹'),
  (['药', '感冒', '止痛', 'medicine', 'pill', 'drug'], '💊'),
  (['维生素', 'vitamin'], '💊'),
  (['体温计', '温度计', 'thermometer'], '🌡️'),
  (['口罩', 'mask'], '😷'),

  // Home - Cleaning & Paper
  (['纸巾', '卫生纸', '抽纸', '厕纸', 'tissue', 'toilet paper'], '🧻'),
  (['洗衣', '洗涤', 'detergent', 'laundry'], '🧴'),
  (['肥皂', '香皂', 'soap'], '🧼'),
  (['海绵', 'sponge', '百洁布'], '🧽'),
  (['垃圾袋', 'trash bag', 'garbage bag'], '🗑️'),
  (['拖把', '扫帚', 'mop', 'broom'], '🧹'),

  // Home - Tools
  (['工具', '扳手', 'tool', 'wrench'], '🔧'),
  (['螺丝', 'screw'], '🪛'),
  (['灯泡', '灯', 'bulb', 'light'], '💡'),
  (['电池', 'battery'], '🔋'),
  (['蜡烛', 'candle'], '🕯️'),
  (['胶带', '胶水', 'tape', 'glue'], '📎'),
  (['钥匙', 'key'], '🔑'),
  (['锁', 'lock'], '🔒'),
  (['剪刀', 'scissors'], '✂️'),
  (['绳', '绳子', 'rope'], '🪢'),

  // Pet
  (['猫粮', '猫', 'cat food', 'cat'], '🐱'),
  (['狗粮', '狗', 'dog food', 'dog'], '🐶'),
  (['鱼缸', '鱼食', 'fish tank', 'fish food'], '🐠'),

  // Personal Care
  (['牙膏', '牙刷', 'toothpaste', 'toothbrush'], '🪥'),
  (['洗发', '洗头', 'shampoo'], '🧴'),
  (['面膜', '护肤', '面霜', 'skincare', 'cream', 'mask'], '🧴'),
  (['香水', 'perfume', 'cologne'], '🧴'),
  (['防晒', 'sunscreen'], '🧴'),

  // Clothing
  (['衬衫', '上衣', 'shirt', 'blouse', 't-shirt'], '👕'),
  (['裤', 'pants', 'trousers', 'jeans'], '👖'),
  (['鞋', 'shoe', 'sneaker', 'boot'], '👟'),
  (['帽', 'hat', 'cap'], '🧢'),
  (['袜', 'sock'], '🧦'),
  (['手套', 'glove'], '🧤'),
  (['围巾', 'scarf'], '🧣'),
  (['外套', '夹克', '大衣', 'jacket', 'coat'], '🧥'),
  (['裙', 'dress', 'skirt'], '👗'),

  // Stationery
  (['荧光笔', 'highlighter'], '🖍️'),
  (['钢笔', '签字笔', '圆珠笔', 'pen', 'ballpoint'], '🖊️'),
  (['铅笔', 'pencil'], '✏️'),
  (['本子', '笔记本', 'notebook', 'notepad'], '📓'),
  (['书', 'book'], '📖'),
  (['文件夹', 'folder', 'binder'], '📁'),

  // Electronics
  (['充电器', 'charger'], '🔌'),
  (['耳机', 'earphone', 'headphone', 'airpod'], '🎧'),
  (['数据线', 'cable', 'usb'], '🔌'),
  (['手机壳', 'phone case'], '📱'),

  // Misc
  (['雨伞', '伞', 'umbrella'], '☂️'),
  (['毛巾', '浴巾', 'towel'], '🧖'),
  (['枕头', 'pillow'], '🛏️'),
  (['被子', '毯子', 'blanket', 'quilt'], '🛏️'),
  (['花', '花盆', 'flower', 'plant'], '🌱'),
];

/// Category parent group → fallback emoji when no keyword matches.
const _categoryFallback = {
  'Food': '🍽️',
  'Drinks': '🥤',
  'Medicine': '💊',
  'Home': '🏠',
  'Pet': '🐾',
  'Care': '💄',
  'Clothing': '👕',
};

/// Returns an emoji that best represents the given item.
///
/// Matches [name] against a keyword table first, then falls back
/// to the category's parent-group emoji, and finally to 📦.
String getItemEmoji(String name, String category) {
  final lower = name.toLowerCase();

  for (final entry in _keywordEmojis) {
    final keywords = entry.$1;
    final emoji = entry.$2;
    for (final kw in keywords) {
      if (lower.contains(kw)) return emoji;
    }
  }

  // Fallback: match by category parent group
  final parentKey = CategoryGroup.parentKeyOf(category);
  if (parentKey != null && _categoryFallback.containsKey(parentKey)) {
    return _categoryFallback[parentKey]!;
  }

  return '📦';
}
