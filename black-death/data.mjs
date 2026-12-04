// 黑死病：续更版（v9.61.2）Wiki 数据，全部核对自 server_mods/black_death_continued 源码。
export const bdMeta = {
  version: '9.61.2',
  workshop: 'https://steamcommunity.com/sharedfiles/filedetails/?id=3842536399',
  originalWorkshop: 'https://steamcommunity.com/sharedfiles/filedetails/?id=1982562290',
};

export const bdCategories = [
  { id: 'mechanics', name: '核心机制', icon: 'tiddlevirus', description: '瘟疫传播、免疫力、放血治疗与植物病害。' },
  { id: 'characters', name: '角色', icon: 'tiddlewade', description: '专属角色清洁工韦德的属性与能力。' },
  { id: 'items', name: '物品与建筑', icon: 'tiddleward', description: '疫气净化器、防疫装备、小动物发射器与清洁工具。' },
  { id: 'creatures', name: '生物与首领', icon: 'chesspiece_tiddler', description: '利爪与尖啸、僵尸猪人、疫鼠与好医生。' },
  { id: 'world', name: '世界与环境', icon: 'tiddletree', description: '疫染沼泽、受污染地面与完全健康的树。' },
];

export const bdConfigs = [
  {
    key: 'enable_creatures',
    group: '患病生物',
    title: '生物感染',
    enTitle: 'Creature Disease',
    desc: '开启后，瘟疫会在生物和玩家之间传播。',
    default: true,
    options: [
      { label: '关闭', value: false },
      { label: '开启', value: true },
    ],
  },
  {
    key: 'creature_chance',
    group: '患病生物',
    title: '初始感染数量',
    enTitle: 'Starting Infection',
    desc: '控制生物生成时带有瘟疫的概率（判定阈值越低，初始染疫生物越多）。',
    default: 90,
    options: [
      { label: '罕见', value: 99 },
      { label: '较少', value: 95 },
      { label: '正常', value: 90 },
      { label: '经典', value: 80 },
      { label: '较多', value: 60 },
      { label: '极多', value: 30 },
      { label: '全部', value: 0 },
    ],
  },
  {
    key: 'enable_land',
    group: '患病生物',
    title: '受污染的环境',
    enTitle: 'Diseased Environment',
    desc: '疫情扩散时改变附近地面的外观，可能影响性能。',
    default: true,
    options: [
      { label: '关闭', value: false },
      { label: '开启', value: true },
    ],
  },
  {
    key: 'deadly_disease',
    group: '患病生物',
    title: '致命瘟疫',
    enTitle: 'Deadly Disease',
    desc: '瘟疫造成的属性惩罚达到上限后，患者仍会继续受到伤害。',
    default: true,
    options: [
      { label: '关闭', value: false },
      { label: '开启', value: true },
    ],
  },
  {
    key: 'enable_plants',
    group: '患病植物',
    title: '植物感染',
    enTitle: 'Plant Disease',
    desc: '生成世界时，部分植物会带病，供玩家获取腐烂物。',
    default: true,
    options: [
      { label: '关闭', value: false },
      { label: '开启', value: true },
    ],
  },
  {
    key: 'plant_chance',
    group: '患病植物',
    title: '患病植物数量',
    enTitle: 'Diseased Plant Amount',
    desc: '控制植物生成时带病的概率。',
    default: 90,
    options: [
      { label: '正常', value: 90 },
      { label: '较多', value: 60 },
      { label: '极多', value: 30 },
      { label: '全部', value: 0 },
    ],
  },
  {
    key: 'harbinger_spawnrate',
    group: '利爪与尖啸',
    title: '首领出现频率',
    enTitle: 'Boss Spawn Rate',
    desc: '控制玩家保持未感染多久后，首领利爪与尖啸才会出现。',
    default: 1,
    options: [
      { label: '关闭', value: 'none' },
      { label: '较少', value: 2 },
      { label: '默认', value: 1 },
      { label: '较多', value: 0.5 },
      { label: '频繁', value: 0.25 },
    ],
  },
];

export const bdRecipes = [
  { id: 'tiddlestick', name: '熏香棒', group: '疫病学通用', tech: '无需科技', icon: 'tiddlestick', ingredients: [['树枝', 4], ['采下的草', 3], ['腐烂物', 2]], article: 'protective-gear', note: '随身携带抵御空气中的疫气。' },
  { id: 'tiddlelog', name: '腐根', group: '疫病学通用', tech: '无需科技', icon: 'tiddlelog', ingredients: [['病弱菌盖', 1], ['活木', 1]], article: 'plague-materials', note: '制作疫气净化器、小动物发射器与饥饿腐根溶液的基础材料。' },
  { id: 'hat_tiddlevirus', name: '防疫鸟嘴面具', group: '疫病学通用', tech: '科学机器', icon: 'hat_tiddlevirus', ingredients: [['花瓣', 6], ['猪皮', 1], ['金块', 2]], article: 'protective-gear', note: '保质期 7.2 天，大幅减少空气疫气侵蚀。' },
  { id: 'tiddle_detector', name: '瘟疫探测器', group: '疫病学通用', tech: '科学机器', icon: 'tiddle_detector', ingredients: [['电子元件', 1], ['石砖', 1], ['腐烂物', 2]], article: 'blight-catcher', note: '4 天燃料，测量附近疫气浓度。' },
  { id: 'armor_tiddlesapron', name: '防污围裙', group: '疫病学通用', tech: '炼金引擎', icon: 'armor_tiddlesapron', ingredients: [['触手皮', 1], ['蜘蛛丝', 2]], article: 'protective-gear', note: '60% 护甲减伤，防溅射污垢。' },
  { id: 'tiddleward', name: '疫气净化器', group: '疫病学通用', tech: '暗影操控器', icon: 'tiddleward', ingredients: [['石砖', 1], ['大理石', 3], ['腐根', 2]], article: 'blight-catcher', note: '净化营地周边疫气，需要定期补充燃料。' },
  { id: 'tiddlecannon', name: '小动物发射器', group: '疫病学通用', tech: '遗失蓝图', icon: 'tiddlecannon', ingredients: [['“解药”', 1], ['腐根', 1], ['绳子', 2]], article: 'critter-cannon', note: '75 次耐久，装填小动物发射造成伤害与减速。' },
  { id: 'chesspiece_tiddler_builder', name: '利爪与尖啸雕像', group: '疫病学通用', tech: '陶轮（草图）', icon: 'chesspiece_tiddler', ingredients: [['雕刻材料', 2], ['石头', 2]], article: 'scratch-and-squawk', note: '击败利爪与尖啸后获得草图雕刻。' },
  { id: 'tiddlesoap', name: '吊绳肥皂', group: '韦德专属', tech: '韦德专属', icon: 'tiddlesoap', ingredients: [['花瓣', 8], ['烤病弱菌盖', 2], ['绳子', 1]], article: 'wade-tools', note: '7 次耐久，擦洗自身或目标清除污物。' },
  { id: 'tiddle_broom', name: '简易扫帚', group: '韦德专属', tech: '韦德专属', icon: 'tiddle_broom', ingredients: [['采下的芦苇', 3], ['树枝', 2], ['蜘蛛丝', 2]], article: 'wade-tools', note: '75 次耐久，27.2 伤害，清扫污渍并有概率眩晕目标。' },
  { id: 'tiddle_sponge', name: '泡沫清洁棒', group: '韦德专属', tech: '韦德专属', icon: 'tiddle_sponge', ingredients: [['花瓣', 4], ['硝石', 1], ['海带叶', 2]], article: 'wade-tools', note: '清理海面上的瘟疫团块。' },
  { id: 'tiddleperfumer', name: '加压喷雾枪', group: '韦德专属', tech: '韦德专属', icon: 'tiddleperfumer', ingredients: [['金块', 1], ['木板', 1], ['格罗姆翅膀', 1]], article: 'wade-tools', note: '装载 4 种香氛/功能溶液向区域喷洒。' },
  { id: 'tiddleperfumer_med', name: '无菌溶液', group: '韦德专属', tech: '韦德专属', icon: 'tiddleperfumer_med', ingredients: [['吊绳肥皂', 1], ['绿蘑菇', 3], ['药剂', 1]], article: 'wade-tools', note: '4 次使用，持续 0.4 天，驱散与抑制疫气。' },
  { id: 'tiddleperfumer_heal', name: '钢铁意志', group: '韦德专属', tech: '韦德专属', icon: 'tiddleperfumer_heal', ingredients: [['告密的心', 1], ['大理石', 3], ['药剂', 1]], article: 'wade-tools', note: '3 次使用，持续 45 秒，提供短暂抗倒地/增益效果。' },
  { id: 'tiddleperfumer_pot', name: '馅饼香氛', group: '韦德专属', tech: '韦德专属', icon: 'tiddleperfumer_pot', ingredients: [['格罗姆黏液', 1], ['肉丸', 1], ['药剂', 1]], article: 'wade-tools', note: '3 次使用，持续 100 秒，吸引饥饿生物靠近。' },
  { id: 'tiddleperfumer_tree', name: '饥饿腐根', group: '韦德专属', tech: '韦德专属', icon: 'tiddleperfumer_tree', ingredients: [['腐根', 1], ['药剂', 1]], article: 'wade-tools', note: '4 次使用，持续 60 秒，吸走瘟疫并造成攻击效果。' },
];

export const bdArticles = [
  {
    id: 'plague-mechanics',
    title: '瘟疫、免疫力与传播',
    category: 'mechanics',
    icon: 'tiddlevirus',
    summary: '免疫力上限、空气/接触/生肉传播规则、病症惩罚与致命瘟疫开关。',
    aliases: ['黑死病机制', '免疫力', '染疫', '病恹恹'],
    configs: ['enable_creatures', 'creature_chance', 'deadly_disease', 'enable_land'],
    sections: [
      {
        title: '免疫力与感染判定',
        text: '普通角色的基础免疫力上限为 10，开局初始为一半（5）；韦德的免疫力上限为 20，但承受疫气的倍率也翻倍。当你接触空气疫气、染疫生物或吃下生肉时，免疫力会被消耗；免疫力见底就会感染瘟疫。',
      },
      {
        title: '主要传播途径',
        text: '瘟疫通过空气（范围分 6 / 9 / 12 格三档）、近战接触（空手攻击或被染疫生物抓咬）与食物传播。吃下未烤熟的可烹饪肉类时极易触发病毒冲击；没有穿戴防疫装备直接靠近瘟疫团块或染疫群落会迅速掉光免疫力。',
      },
      {
        title: '病症发展与致命瘟疫',
        text: '染疫后病度最高累积至 175，伴随生命上限惩罚、间歇咳嗽与视觉斑点，生物名称前缀会依次变为“病恹恹的”和“染疫的”。默认开启「致命瘟疫」时，属性惩罚达到上限后仍会持续扣血直至死亡；关闭该选项则只保留上限惩罚。',
      },
      {
        title: '免疫目标与恢复',
        text: '影怪、月灵、发条、船只、墙体与建筑天然免疫瘟疫。远离污染源 60 秒（韦德为 30 秒）后，未感染玩家的免疫力会自动缓慢恢复。',
      },
    ],
  },
  {
    id: 'bloodletting-and-cures',
    title: '放血、解药与配药',
    category: 'mechanics',
    icon: 'tiddle_realcure',
    summary: '通过放血缓解病度、用曼德拉草直接治愈，或找好医生交易换取药剂与解药。',
    aliases: ['放血', '解药', '假解药', '药剂', '曼德拉草'],
    configs: ['enable_creatures', 'deadly_disease'],
    sections: [
      {
        title: '放血缓解病情',
        text: '染疫时可使用尖锐物品放血降低病度并换取瘟疫提取物：常规放血每次扣 20 血、减轻 5 点病度并带来 5% 生命上限惩罚；用蜂刺放血扣 10 血、减轻 2 点病度与 2% 上限惩罚；用狗牙放血的失血倍率是常规的 3 倍。',
      },
      {
        title: '曼德拉草与真假解药',
        text: '吃下曼德拉草可以直接清除身上的瘟疫。好医生与探索中会遇到真「解药」与「“解药”」（假解药）：真解药能直接治愈瘟疫，假解药则不会根治，但可作为材料用于制作小动物发射器。',
      },
      {
        title: '好医生的随机药剂',
        text: '用瘟疫样本与病弱菌盖向好医生交易可换取「药剂」。药剂饮用消耗 10 理智，随机恢复 20～30 生命或减轻 10～15 病度，同时也是韦德调配 4 种喷雾溶液的核心原料。',
      },
    ],
  },
  {
    id: 'plant-disease',
    title: '植物感染与腐烂物',
    category: 'mechanics',
    icon: 'tiddlebungus_cap',
    summary: '恢复世界生成时的植物带病机制，为营地提供腐烂物与病弱素材来源。',
    aliases: ['患病植物', '植物病害'],
    configs: ['enable_plants', 'plant_chance'],
    sections: [
      {
        title: '世界生成带病植物',
        text: '开启「植物感染」后，新世界生成时会按「患病植物数量」概率让部分野生植物带病（默认阈值 90，越高越少；0 为全部）。移植过的植物不会因为这项初始判定直接生病。',
      },
      {
        title: '实用价值',
        text: '患病植物会快速腐败并产出大量腐烂物，正好用来制作熏香棒、瘟疫探测器，以及给疫气净化器补充燃料。',
      },
    ],
  },
  {
    id: 'mod-fixes',
    title: '续更版修复与改动说明',
    category: 'mechanics',
    icon: 'cover-icon',
    summary: '9.61.1 与 9.61.2 的崩溃修复、内置中文及与淬炼/永不妥协的兼容情况。',
    aliases: ['更新日志', '修复记录', '续更版'],
    configs: [],
    sections: [
      {
        title: '非官方修复维护声明',
        text: '本模组基于原版《黑死病》9.61（工坊 1982562290）制作。因原版崩档报错较多且原开发组已沉寂许久，在未取得授权的情况下私自尝试复活并修复维护；如涉及侵权可随时联系下架，所有修复内容均欢迎合并回原作。',
      },
      {
        title: '9.61.2 修复内容',
        text: '将免疫力与病度网络变量钳制到 0～255，修复越界断言直接崩服的问题；补齐 TiddleVirus 进食与近战传染回调的空值及无效目标检查，防止空手打墙或建筑时错误挂瘟疫；修复客户端悬浮提示 HUD 大小写拼写错误与空格子刷新 tooltip 崩溃。',
      },
      {
        title: '9.61.1 修复内容',
        text: '修复关闭「生物感染」后选角崩溃的问题；修复其他模组返回空动作列表导致瘟疫团块高亮崩溃的问题；新增内置简体中文（模组配置、物品与配方、动作、韦德角色资料与主要台词）。',
      },
      {
        title: '联机与大型模组兼容',
        text: '已在隔离环境实机验证同时开启《淬炼之季》与《永不妥协》（正式版及公开测试版），服务端与图形客户端选角（韦德/威尔逊）、瘟疫传播、净化器、Boss 生成与存档读写均无报错。',
      },
    ],
  },
  {
    id: 'wade',
    title: '韦德 · 清洁工',
    category: 'characters',
    icon: 'tiddlewade',
    summary: '150 血 / 150 饱食 / 200 理智，自带肥皂与无菌喷雾，擅长清扫污物与调配功能香氛。',
    aliases: ['Wade', '清洁工', 'tiddlewade'],
    configs: ['enable_creatures'],
    sections: [
      {
        title: '基础属性与初始物品',
        text: '韦德拥有 150 生命、150 饱食与 200 理智，最爱的食物是鲜果莎莎酱。开局自带「吊绳肥皂」和一把「无菌溶液」初始喷雾枪。',
      },
      {
        title: '洁癖与免疫机制',
        text: '韦德的免疫力上限为 20（普通角色为 10），但承受疫气的倍率也是 2 倍；远离疫源后 30 秒即开始自动恢复免疫力。由于极度挑剔卫生，食用不新鲜食物会受到 -25% 生命倍率惩罚，变质食物为 -50% 生命倍率惩罚。',
      },
      {
        title: '专属制造路线',
        text: '韦德在专属栏位可制作吊绳肥皂、简易扫帚、泡沫清洁棒、加压喷雾枪以及 4 种功能溶液（无菌溶液、钢铁意志、馅饼香氛、饥饿腐根），既能控场清污，也能为队友提供辅助。',
      },
    ],
  },
  {
    id: 'blight-catcher',
    title: '疫气净化器与瘟疫探测器',
    category: 'items',
    icon: 'tiddleward',
    summary: '基地防线的核心建筑与手持检测仪：净化营地空气并提前预警高浓度疫区。',
    aliases: ['净化器', '探测器', 'tiddleward', 'tiddle_detector'],
    configs: ['enable_creatures', 'enable_land'],
    sections: [
      {
        title: '疫气净化器',
        text: '在暗影操控器解锁，消耗 1 石砖、3 大理石、2 腐根建造。放置在营地可吸收并净化周边空气中的疫气，需要定期添加腐烂物等燃料维持运转；燃料耗尽后会散发恶臭并失去保护作用。',
      },
      {
        title: '瘟疫探测器',
        text: '在科学机器解锁，消耗 1 电子元件、1 石砖、2 腐烂物制作。拥有 4 天燃料，随身携带或装备时会根据附近疫气浓度发出不同等级的提示，攻击动作会额外损耗燃料。',
      },
      {
        title: '未开放配方的遗留物品',
        text: '※ 模组源码中还保留了空气清新器（范围 14、持续 1.5 天）与木质防污甲（与防污围裙同属性）的定义，但当前 9.61 配方表未开放制作。',
      },
    ],
  },
  {
    id: 'protective-gear',
    title: '防疫装备与熏香棒',
    category: 'items',
    icon: 'hat_tiddlevirus',
    summary: '防疫鸟嘴面具、防污围裙与熏香棒的耐久、减伤与防传染定位。',
    aliases: ['鸟嘴面具', '防污围裙', '熏香棒'],
    configs: ['enable_creatures'],
    sections: [
      {
        title: '熏香棒',
        text: '无需科技，4 树枝 + 3 草 + 2 腐烂物制作。前期就能入手的基础防护工具，用来抵御空气中的轻度疫气。',
      },
      {
        title: '防疫鸟嘴面具',
        text: '科学机器解锁，6 花瓣 + 1 猪皮 + 2 金块制作。保质期 7.2 天，佩戴后大幅削弱空气疫气对免疫力的侵蚀，是进入疫染沼泽和应对染疫生物的标配头部装备。',
      },
      {
        title: '防污围裙',
        text: '炼金引擎解锁，1 触手皮 + 2 蜘蛛丝制作。提供 60% 护甲减伤（约 735 耐久），专门抵御飞溅的污垢与染疫近战伤害。',
      },
    ],
  },
  {
    id: 'critter-cannon',
    title: '小动物发射器',
    category: 'items',
    icon: 'tiddlecannon',
    summary: '通过遗失蓝图解锁的特色远程武器，把小动物当弹药发射并留下减速毒痕。',
    aliases: ['发射器', 'tiddlecannon'],
    configs: [],
    sections: [
      {
        title: '配方与耐久',
        text: '需要遗失蓝图解锁，材料为 1 个“解药”（假解药）、1 腐根与 2 绳子，总计 75 次使用耐久。',
      },
      {
        title: '弹药与伤害',
        text: '内置 1 格弹药槽：可堆叠小动物弹药造成 42 伤害，常规小动物造成 82 伤害，特殊强化弹药造成 90 伤害。命中后会留下持续 90 秒的粘液痕迹（每秒造成伤害）并施加持续 100 秒的 1/3 减速效果。',
      },
    ],
  },
  {
    id: 'wade-tools',
    title: '韦德专属清洁用品',
    category: 'items',
    icon: 'tiddleperfumer',
    summary: '吊绳肥皂、简易扫帚、泡沫清洁棒与加压喷雾枪 4 种溶液的详细数值。',
    aliases: ['吊绳肥皂', '简易扫帚', '泡沫清洁棒', '加压喷雾枪', '无菌溶液', '钢铁意志', '馅饼香氛', '饥饿腐根'],
    configs: [],
    sections: [
      {
        title: '日常清洁三件套',
        text: '吊绳肥皂（7 次耐久）用于擦洗污垢；简易扫帚（75 次耐久，27.2 伤害）可清扫污渍，攻击普通生物有 60% 概率眩晕、对首领有 30% 概率眩晕；泡沫清洁棒专门用来清理海面上的瘟疫团块。',
      },
      {
        title: '加压喷雾枪与 4 种溶液',
        text: '加压喷雾枪装填不同溶液发挥不同效果：无菌溶液（4 次，持续 0.4 天）净化疫气；钢铁意志（3 次，持续 45 秒）提供战斗续航与意志防护；馅饼香氛（3 次，持续 100 秒）吸引饥饿生物；饥饿腐根（4 次，持续 60 秒）吸附瘟疫并压制敌人。',
      },
    ],
  },
  {
    id: 'plague-materials',
    title: '瘟疫素材与病弱蘑菇',
    category: 'items',
    icon: 'tiddlelog',
    summary: '病弱蘑菇、腐根、瘟疫提取物与污浊脑浆的获取和用途。',
    aliases: ['病弱蘑菇', '病弱菌盖', '腐根', '瘟疫提取物', '污浊脑浆'],
    configs: ['enable_creatures'],
    sections: [
      {
        title: '病弱蘑菇与腐根',
        text: '病弱蘑菇生长在污染地带，采集获得病弱菌盖，烤熟后可用于韦德制作吊绳肥皂；1 个生病弱菌盖 + 1 活木可合成为「腐根」，是建造疫气净化器和小动物发射器的核心材料。',
      },
      {
        title: '瘟疫提取物与污浊脑浆',
        text: '清理瘟疫团块或放血可获得瘟疫提取物，击败僵尸猪人可获得污浊脑浆，这两类样本都可以交给好医生换取药剂与解药。',
      },
    ],
  },
  {
    id: 'scratch-and-squawk',
    title: '利爪与尖啸',
    category: 'creatures',
    icon: 'chesspiece_tiddler',
    summary: '黑死病双人组首领：各 3250 生命，由玩家长期未感染触发来袭。',
    aliases: ['利爪', '尖啸', '黑死病Boss', 'tiddle_scratch', 'tiddle_squawk'],
    configs: ['harbinger_spawnrate', 'enable_creatures'],
    sections: [
      {
        title: '触发条件',
        text: '每位玩家拥有独立的计时器：保持未感染状态越久，越容易引来利爪与尖啸；染疫或治愈会重置节奏。可在设置中调整「首领出现频率」或直接关闭。',
      },
      {
        title: '数值与技能',
        text: '利爪与尖啸各拥有 3250 生命和 8 移速。猛击伤害对生物 100、对玩家 50；尖啸每 11 秒远程吐痰造成 25 伤害（射程 1～9），落地留下持续 900 秒的毒痕；利爪拥有半径 16 格的周期腐化效果，会加速周围食物与物品腐烂。',
      },
      {
        title: '击败奖励',
        text: '击败后可获得「利爪与尖啸雕像草图」，在陶轮雕刻雕像留作纪念。',
      },
    ],
  },
  {
    id: 'pig-zombies',
    title: '僵尸猪人与废弃猪屋',
    category: 'creatures',
    icon: 'tiddle_zombiebrain',
    summary: '三种染疫僵尸猪的血量与伤害、复活延迟及废弃猪屋的刷新机制。',
    aliases: ['僵尸猪人', '僵尸疯猪', '带疫僵尸猪', '废弃猪屋'],
    configs: ['enable_creatures'],
    sections: [
      {
        title: '三种僵尸猪数值',
        text: '僵尸猪人：200 血、26 伤、夜间跑速 6；僵尸疯猪：300 血、36 伤、夜间跑速 9；带疫僵尸猪（胖型）：400 血、20 伤、跑速 3，带有强烈疫气传播能力。',
      },
      {
        title: '废弃猪屋与尸变',
        text: '每座废弃猪屋最多容纳 3 只僵尸猪，再生周期 30 秒，有 6% 概率刷出稀有变体。倒下后 30 秒内若未妥善处理（如焚烧），可能会再次爬起；彻底击败后可掉落污浊脑浆。',
      },
    ],
  },
  {
    id: 'plague-critters',
    title: '疫鼠、警戒乌鸦与瘟疫团块',
    category: 'creatures',
    icon: 'tiddle_plaguerat',
    summary: '疫鼠复活特性、警戒乌鸦与陆地/海面瘟疫团块的清理方式。',
    aliases: ['疫鼠', '警戒乌鸦', '瘟疫团块', 'tiddle_decay'],
    configs: ['enable_creatures', 'enable_land'],
    sections: [
      {
        title: '疫鼠与警戒乌鸦',
        text: '疫鼠群聚生成（每组约 4 只，跑速 5），倒下后 3 秒有复活机制，需要彻底清理；警戒乌鸦常出现在污染区域或首领战周边，会静静监视玩家。',
      },
      {
        title: '瘟疫团块',
        text: '染疫生物死亡或治愈后会吐出瘟疫团块（分陆地与海面两种），持续向周围扩散空气疫气。及时用扫帚、泡沫清洁棒或采集提取清除，可以防止疫情在基地蔓延。',
      },
    ],
  },
  {
    id: 'good-doctor',
    title: '好医生与好心的陌生人',
    category: 'creatures',
    icon: 'tiddlepighouse',
    summary: '在好医生的宅邸交易瘟疫样本与蘑菇换取药剂，以及野外偶遇好心的陌生人。',
    aliases: ['好医生', '好心的陌生人', 'tiddledoctor'],
    configs: ['enable_creatures'],
    sections: [
      {
        title: '好医生与实验室',
        text: '好医生住在专属宅邸并守护自己的实验室（靠近触碰工具会被驱赶）。你可以把瘟疫提取物、污浊脑浆和病弱蘑菇交给他换取药剂；如果送给他曼德拉草，他会视作真正的解药。',
      },
      {
        title: '好心的陌生人',
        text: '探索世界时会偶遇神秘的「好心的陌生人」，他会触发陨石、蜘蛛宠物挑战或临时照明等随机小事件，战胜他的宠物可赢取奖励。',
      },
    ],
  },
  {
    id: 'vanilla-creature-changes',
    title: '原版生物的瘟疫变化',
    category: 'creatures',
    icon: 'hat_tiddlevirus',
    summary: '乌鸦无法入笼并变传染源、皮弗娄牛与草壁虎秃毛、猪人偶戴鸟嘴面具、沼泽猎犬易尸变。',
    aliases: ['原版生物改动', '染疫乌鸦', '秃毛牛', '草壁虎'],
    configs: ['enable_creatures'],
    sections: [
      {
        title: '乌鸦：无法关进鸟笼',
        text: '乌鸦染疫后会切换成病态外观并获得传染源标签，持续向周围扩散疫气，且无法放进鸟笼；治愈后才会恢复原版外观和入笼能力。',
      },
      {
        title: '皮弗娄牛与草壁虎：脱皮秃毛',
        text: '皮弗娄牛进入病症阶段后会掉光牛毛、无法刷毛并停止生长新毛，治愈后恢复生长；草壁虎进入病症阶段同样会切换为秃皮带病外观，治愈后复原。',
      },
      {
        title: '猪人与猎犬',
        text: '普通猪人生成时有约 1% 概率自带一顶「防疫鸟嘴面具」。猎犬在疫染沼泽中死亡时，即使不在月岛也能按变异猎犬概率转化为恐怖猎犬。',
      },
    ],
  },
  {
    id: 'blighted-bogs',
    title: '疫染沼泽、墓地与奇遇',
    category: 'world',
    icon: 'tiddletree',
    summary: '疫染沼泽地貌、滤镜、疫染墓地挖掘掉落、雕像遗迹以及完全健康的树。',
    aliases: ['疫染沼泽', '完全健康的树', '疫染墓地', '不祥的洞穴', 'tiddletree'],
    configs: ['enable_land', 'enable_plants'],
    sections: [
      {
        title: '疫染沼泽与色调滤镜',
        text: '新世界会生成疫染沼泽等黑死病专属奇遇地形，内含废弃猪屋、墓地、病弱蘑菇、雕像遗迹与好医生宅邸。进入疫染沼泽会触发偏灰暗的专属色调滤镜。',
      },
      {
        title: '疫染墓地与雕像遗迹',
        text: '疫染沼泽中分布着大量疫染墓碑与坟堆，挖掘可获得猪皮、骨片、金块、噩梦燃料、小饰品或唱片，也可能惊动僵尸猪人与蝙蝠；区域内还能找到被毁坏的雕像、鼠像、鸟像以及不祥的洞穴。',
      },
      {
        title: '完全健康的树',
        text: '名字看似正常但实为诡异伪装树，也会随机刷新在深林、沼泽与墓地中。靠近会持续消耗理智（-5），被惊动后具有攻击性，是获取腐根与瘟疫素材的特殊来源之一。',
      },
    ],
  },
];
