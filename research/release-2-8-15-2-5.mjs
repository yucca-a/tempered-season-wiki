// 2.8.15.2.5: Zhenwei Cuisine & Sour Spice & Moonshroom Bisque, Bamboo Lunchbox, Deerclops Plush & Hide,
// Rocky Hat, Scrap Gear Bat, 5 Ancient Enchanted Equipment skins (@萌星), redrawn Frosttooth & Eternal Boots,
// Lunar Observatory/Infuser/Moondust/Rainbow Glass Cutter rework, Frostazure Set & Frosttooth rework,
// Nirvana Set rework, Doom Spear rework, Winged Backpack 4x fish freshness, Alchemy Engine Lv20 Pure Brilliance,
// no collision on Frost Shrine/Tempering Shrine/Lunar Observatory, and full floating-on-water sprite fixes.
const version = '2.8.15.2.5';

export function refreshRelease250(articles, _notes) {
  const updated = [];
  const touch = (id) => {
    const a = articles.find((item) => item.id === id);
    if (!a) throw Error('Missing article ' + id);
    a.auditedVersion = version;
    updated.push(id);
    return a;
  };
  const addArticle = (article) => {
    if (articles.some((item) => item.id === article.id)) throw Error('Duplicate article ' + article.id);
    articles.push({
      keywords: '',
      source: [],
      configKeys: [],
      auditedVersion: version,
      ...article,
    });
    updated.push(article.id);
  };
  const addSources = (article, ...files) => {
    article.source = [...new Set([...(article.source ?? []), ...files])];
  };

  // 1. Dedicated article: Lunar Observatory & Infuser Pedestal
  addArticle({
    id: 'lunar-observatory',
    title: '观月仪与注能底座',
    category: 'buildings',
    tag: '新增',
    icon: 'lunar_observatory2hm',
    summary: '玻璃与虹能系列专属制作站与注能升级核心（专属美术 @萌星）。观月仪平时提供 1 级科技，满月或击败天体英雄后常驻 2 级科技；在观月仪 3 格内摆放 4 座注能底座可将普通玻璃制品升级为虹能制品。已移除观月仪物理碰撞体积。',
    keywords: '观月仪 注能底座 月尘 玻璃修复液 满月 天体英雄 玻璃科技 lunar_observatory2hm lunar_infuser2hm lunar_infuser2hm_item moondust2hm glass_repair_fluid2hm',
    source: [
      'content/common/lunar_observatory.lua',
      'content/scripts/lunarobservatory2hm.lua',
      'content/scripts/prefabs/lunar_observatory2hm.lua',
      'content/scripts/prefabs/lunar_infuser2hm.lua',
      'content/scripts/prefabs/moondust2hm.lua',
      'content/scripts/prefabs/glass_repair_fluid2hm.lua',
    ],
    configKeys: [],
    sections: [
      {
        title: '建造与科技等级',
        paragraphs: [
          '观月仪在天体科技解锁建造，尺寸接近炼金引擎，已移除物理碰撞体积。平时提供 1 级观月科技；满月之夜或击败天体英雄后常驻激活 2 级观月科技，解锁玻璃刀、月尘与空玻璃瓶配方。',
        ],
        table: {
          headers: ['建筑／材料', '制作站与等级', '配方与产出'],
          rows: [
            ['观月仪', '天体科技', '岩石 ×10、月亮碎片 ×4、月岩 ×6（×1，无碰撞体积）'],
            ['注能底座', '观月仪 1 级', '月岩 ×2、纯粹辉煌 ×1（一次 ×4，不可拆解）'],
            ['玻璃刀', '观月仪 2 级', '木头 ×1、月亮碎片 ×5（×1）'],
            ['月光玻璃斧', '观月仪 1 级', '树枝 ×2、月亮碎片 ×3（×1）'],
            ['月尘', '观月仪 2 级', '注能月亮碎片 ×1、月树花 ×1（一次 ×5）'],
            ['空玻璃瓶', '观月仪 2 级', '月亮碎片 ×16、绳子 ×1、触手皮 ×1（一次 ×2）'],
            ['玻璃修复液', '观月仪 1 级', '空玻璃瓶 ×4、注能月亮碎片 ×1、月尘 ×1（一次 ×4）'],
          ],
        },
      },
      {
        title: '注能底座升级规则',
        paragraphs: [
          '在观月仪周围 3 格（12 距离）内摆放 4 座注能底座，将玻璃锤镐、玻璃镰锄、玻璃刀或月光玻璃斧放入底座即可进行 8 秒注能，升级为对应的虹能玻璃制品。',
        ],
      },
      {
        title: '月尘与玻璃修复液',
        paragraphs: [
          '月尘与玻璃修复液均可直接修复普通玻璃制品（玻璃刀、月光玻璃斧、玻璃鞭、玻璃锤镐、玻璃镰锄）与全部虹能玻璃制品（不可修复注能玻璃刀）。使用玻璃修复液后会返还 1 个空玻璃瓶。',
        ],
        table: {
          headers: ['修复材料', '普通玻璃制品修复', '虹能玻璃制品修复', '附加说明'],
          rows: [
            ['月尘', '22.5% 最大耐久', '32.5% 最大耐久', '满月观月仪制作，一次 ×5'],
            ['玻璃修复液', '95% 最大耐久', '45% 最大耐久', '使用后返还空玻璃瓶 ×1'],
          ],
        },
        links: ['glass-series', 'equipment-repair', 'tempered-prefab-codes'],
      },
    ],
  });

  // 2. Dedicated article: Zhenwei Cuisine, Sour Powder & Moonshroom Bisque
  addArticle({
    id: 'zhenwei-cuisine',
    title: '臻味料理、酸酸粉与月菇浓汤',
    category: 'food',
    tag: '新增',
    icon: 'zhendumpling2hm',
    summary: '新增调味料「酸酸粉」（酸爽 Buff、沃利免重复惩罚）、6 道臻味系列料理（「臻味」Buff）以及恢复 40 点理智上限的「月菇浓汤」。',
    keywords: '臻味料理 臻味 酸酸粉 酸爽 臻-水饺 臻-肉包 臻-烧卖 臻-汤面 臻-馄饨 臻-烧饼 月菇浓汤 spice_sour2hm buff_sour2hm buff_zhenwei2hm zhendumpling2hm zhenmeatbun2hm zhenshaomai2hm zhennoodles2hm zhenwonton2hm zhenshaobing2hm moonshroomsoup2hm',
    source: [
      'content/scripts/prefabs/spice_sour2hm.lua',
      'content/scripts/prefabs/cuisinebuffs2hm.lua',
      'content/scripts/foodsdata2hm.lua',
      'content/scripts/prefabs/food2hm.lua',
      'content/common/food_util.lua',
    ],
    configKeys: [],
    sections: [
      {
        title: '酸酸粉（调味料）',
        paragraphs: [
          '沃利在便携研磨器中用 3 个石榴研磨出 2 份酸酸粉（落水会沉没）。所有可调味料理均可在便携调味站使用酸酸粉调味。',
          '食用酸酸粉调味料理后获得「酸爽」状态：移速 +12%、伤害 −4%，持续时间同攻击香料（240 秒）。沃利食用酸酸粉调味料理时不触发重复料理惩罚。',
        ],
      },
      {
        title: '臻味系列料理',
        paragraphs: [
          '6 道臻味料理在普通烹饪锅、便携烹饪锅与远古锅均可制作，保鲜时间均为 15 天。食用任意一道可获得 240 秒「臻味」状态：疯狂光环承受 −25%，并每秒回复理智（约 +6.6/分钟）。',
        ],
        table: {
          headers: ['料理', '配方要求', '烹时／类型', '饱食／理智／生命'],
          rows: [
            ['臻-水饺', '肉干×1 + 蛋×1 + 任意菜干×1 + 玉米×1（禁怪物/不可食）', '33s／肉', '28／28／58'],
            ['臻-肉包', '肉干×1 + 任意菜干×1 + 肉度≥1 + 菜度≥1（禁怪物/不可食）', '33s／肉', '38／28／38'],
            ['臻-烧卖', '肉干×1 + 玉米×1 + 干花瓣×1 + 菜度≥1（禁不可食）', '33s／肉', '58／18／38'],
            ['臻-汤面', '大蒜×1 + 辣椒×1 + 土豆×1 + 菜度≥3（禁不可食）', '22s／素', '98／8／28'],
            ['臻-馄饨', '肉干×1 + 冰×1 + 肉度≥1 + 菜度≥1（禁不可食）', '33s／肉', '18／38／8'],
            ['臻-烧饼', '干花瓣×1 + 干月树花×1 + 任意菜干×1 + 土豆×1（禁怪物/不可食）', '22s／素', '28／68／8'],
          ],
        },
      },
      {
        title: '月菇浓汤',
        paragraphs: [
          '配方：月亮蘑菇干 ×1 + 月树花干 ×1 + 叶肉干（大/小均可）×1 + 填充（肉度≥0.5，禁怪物/不可食）。烹时 60 秒，类型「好东西」，保鲜 12 天。',
          '回复 25 饱食、35 理智与 8 生命，并立即恢复 40 点理智上限惩罚。',
        ],
        links: ['dried-vegetables', 'leafy-meat-dried', 'role-warly'],
      },
    ],
  });

  // 3. Dedicated article: Bamboo Lunchbox
  addArticle({
    id: 'bamboo-lunchbox',
    title: '竹编餐盒',
    category: 'items',
    tag: '新增',
    icon: 'bamboo_lunchbox2hm',
    summary: '科学二本解锁的便携料理保鲜盒（专属美术 @萌星）。提供 4 格（2×2）空间，仅可放入料理，享有 3 倍保鲜；开合双贴图，溺水不掉、入海漂浮。',
    keywords: '竹编餐盒 餐盒 料理保鲜盒 bamboo_lunchbox2hm',
    source: [
      'content/scripts/prefabs/bamboo_lunchbox2hm.lua',
      'content/common/new_equipment2hm.lua',
    ],
    configKeys: [],
    sections: [
      {
        title: '制作配方与属性',
        table: {
          headers: ['项目', '数值／说明'],
          rows: [
            ['解锁与配方', '炼金引擎：绳子 ×1、啜食者皮 ×1、木板 ×2'],
            ['容量与限制', '4 格（2×2），只能放入料理（preparedfood）'],
            ['保鲜倍率', '3 倍保鲜（腐烂速度为 1/3）'],
            ['特性与安全', '开合双贴图；可燃（烧毁时掉落内容物）；不可打包、不可放入其他容器；溺水不掉、入海漂浮'],
          ],
        },
        links: ['containers', 'zhenwei-cuisine'],
      },
    ],
  });

  // 4. Dedicated article: Deerclops Plush & Hide
  addArticle({
    id: 'deerclops-plush',
    title: '独眼鹿玩偶与鹿皮',
    category: 'items',
    tag: '新增',
    icon: 'deerclops_plush2hm',
    summary: '击败独眼巨鹿掉落不可燃「鹿皮」与玩偶蓝图（专属美术 @萌星）。玩偶拥有 15 天使用耐久，随身携带或手持提供 +240 隔热、+3.3 理智/分钟、25% 疯狂光环抵抗与解冻速度翻倍。',
    keywords: '独眼鹿玩偶 巨鹿玩偶 鹿皮 deerclops_plush2hm deerclops_hide2hm',
    source: [
      'content/scripts/prefabs/deerclops_plush2hm.lua',
      'content/common/new_equipment2hm.lua',
    ],
    configKeys: [],
    sections: [
      {
        title: '获取与配方',
        paragraphs: [
          '击杀独眼巨鹿时掉落 1～3 张不可燃的「鹿皮」与 1 张「独眼鹿玩偶蓝图」（暗影分身不掉落）。学习蓝图后可制作：',
        ],
        table: {
          headers: ['材料', '数量'],
          rows: [
            ['鹿皮', '1'],
            ['告密的心', '1'],
            ['干月树花瓣', '10'],
            ['蓝宝石', '1'],
          ],
        },
      },
      {
        title: '玩偶属性',
        table: {
          headers: ['项目', '效果'],
          rows: [
            ['耐久', '15 天使用耐久（在存活玩家身上持续消耗）'],
            ['夏季隔热', '+240 隔热'],
            ['理智恢复', '+3.3 理智/分钟（物品栏与手持不重复叠加）'],
            ['疯狂光环抗性', '减少 25% 疯狂光环理智流失'],
            ['解冻速度', '携带期间冰冻解冻速度翻倍'],
            ['安全规则', '不可拆解、不可打包、不可燃；溺水不掉、入海漂浮'],
          ],
        },
        links: ['boss-deerclops', 'bearger-plush'],
      },
    ],
  });

  // 5. Dedicated article: Rocky Hat
  addArticle({
    id: 'rocky-hat',
    title: '虾头',
    category: 'items',
    tag: '新增',
    icon: 'rocky_hat2hm',
    summary: '石虾与石虾王掉落的重型头部防具（专属美术 @萌星）。825 耐久、90% 防御、移速 ×0.9，可用岩石 1:35 修复；穿戴期间石虾与石虾王不主动仇恨，并免疫地震落石与巨石枝掉落伤害。',
    keywords: '虾头 石虾头盔 石虾帽 rocky_hat2hm',
    source: [
      'content/scripts/prefabs/rocky_hat2hm.lua',
      'content/common/new_equipment2hm.lua',
    ],
    configKeys: [],
    sections: [
      {
        title: '获取与属性',
        table: {
          headers: ['项目', '数值／说明'],
          rows: [
            ['掉落来源', '石虾 25% 概率掉落；石虾王／暗影石虾王 100% 掉落（暗影分身不掉）'],
            ['防御与耐久', '头部重甲；825 耐久、90% 物理防御；移速 ×0.9'],
            ['修理方式', '岩石 ×1 修复 35 点耐久'],
            ['特殊效果', '穿戴时石虾与石虾王不主动仇恨；免疫地震落石（quakedebris）与巨石枝掉落伤害'],
          ],
        },
        links: ['equipment-repair'],
      },
    ],
  });

  // 6. Dedicated article: Scrap Gear Bat
  addArticle({
    id: 'scrap-gear-bat',
    title: '废料齿轮棒',
    category: 'items',
    tag: '新增',
    icon: 'scrap_gear_bat2hm',
    summary: '拾荒疯猪必掉的可成长武器（专属美术 @萌星）。基础 51 伤、射程 1、250 耐久（归零不消失），对发条生物 1.4 倍伤且击杀 40% 额外掉齿轮与烂电线；可吞食齿轮、烂电线与废料持续强化。',
    keywords: '废料齿轮棒 齿轮棒 拾荒齿轮棒 scrap_gear_bat2hm',
    source: [
      'content/scripts/prefabs/scrap_gear_bat2hm.lua',
      'content/common/new_equipment2hm.lua',
    ],
    configKeys: [],
    sections: [
      {
        title: '获取与基础属性',
        table: {
          headers: ['项目', '数值／说明'],
          rows: [
            ['掉落来源', '击败拾荒疯猪必掉（暗影分身不掉）'],
            ['耐久与修理', '250 次；归零进入损坏状态不消失，用 W.A.R.B.I.S. 修理包回满'],
            ['基础面板', '51 伤害、攻击射程 1'],
            ['发条克制', '对发条生物 1.4 倍伤害；手持击杀发条生物有 40% 概率额外掉落 1～3 齿轮与 1～3 烂电线'],
          ],
        },
      },
      {
        title: '吞食强化上限',
        table: {
          headers: ['强化材料', '上限', '每份效果／满级效果'],
          rows: [
            ['齿轮', '10 个', '每 +2.5 伤害（满强化基础伤害 76）'],
            ['烂电线', '10 个', '每 +0.05 射程（满强化射程 1.5）'],
            ['废料', '10 个', '需先填满齿轮与烂电线；满 10 个后攻击小型生物触发击退'],
          ],
        },
        links: ['boss-scrappy-werepig', 'equipment-repair'],
      },
    ],
  });

  // 7. Update Glass & Rainbow Series article
  const glass = touch('glass-series');
  glass.title = '玻璃与虹能系列装备';
  glass.summary = '由观月仪制作、经注能底座升级的玻璃与虹能武器工具（专属美术 @萌星）。虹能制品落地悬浮、击杀暗影生物恢复 20 理智；虹能刀基础 76 伤，右键跳劈改为 2 倍动态伤害（上限 380）。';
  glass.sections = [
    {
      title: '制作站与修复入口',
      paragraphs: [
        '观月仪、注能底座、月尘与玻璃修复液的完整配方与激活条件见「观月仪与注能底座」词条。普通玻璃与虹能制品均可使用月尘（玻璃 22.5%／虹能 32.5%）或玻璃修复液（玻璃 95%／虹能 45%，返还空瓶）修复。',
      ],
      links: ['lunar-observatory'],
    },
    {
      title: '普通玻璃制品',
      table: {
        headers: ['物品', '配方（观月仪 1 级）', '耐久／伤害／特性'],
        rows: [
          ['玻璃鞭', '月亮碎片 ×5、绳子 ×1、月岩 ×2', '75 次耐久；攻击距离 1.8；68 伤害（对暗影阵营 +10%）；每次攻击耗 1 耐久'],
          ['玻璃锤镐', '月亮碎片 ×10、树枝 ×8', '150 次耐久；34 伤害（对暗影阵营 +10%）；镐与锤双用，每次耗 1 耐久'],
          ['玻璃镰锄', '月亮碎片 ×10、树枝 ×8', '150 次耐久；34 伤害（对暗影阵营 +10%）；右键收割／耕地锄地，兼容永不妥协'],
        ],
      },
    },
    {
      title: '虹能玻璃制品（注能底座升级）',
      paragraphs: [
        '所有虹能制品落地悬浮在阴影上方，统一 150 次耐久、对暗影阵营 +15% 伤害，击杀暗影生物恢复 20 点理智；攻击、振波或跳劈附带月光玻璃碎裂音效与特效。',
      ],
      table: {
        headers: ['物品', '升级前置', '属性与特殊机制'],
        rows: [
          ['虹能锤镐', '玻璃锤镐', '51 伤害（对暗影 +15%）；采矿／锤击效率额外 +50%，每次工作附带同步振波'],
          ['虹能镰锄', '玻璃镰锄', '51 伤害（对暗影 +15%）；右键收割范围 ×2，耕地支持 3×3 挖坑（不额外多扣耐久）'],
          ['虹能刀', '玻璃刀', '76 伤害（对暗影 +15%）；右键最远 3 格地皮可越障 AoE 跳劈（2 倍动态伤害，上限 380，期间 25% 免伤）'],
          ['虹能斧', '月光玻璃斧', '51 伤害（对暗影 +15%）；砍伐效率额外 +50%，每次砍伐附带同步振波'],
        ],
      },
    },
    {
      title: '虹能刀右键跳劈惩罚',
      paragraphs: ['每次跳劈后 5 秒内再次施放会叠加消耗惩罚，超过 5 秒重置，最多 4 档（伤害改为 2 倍动态伤害，封顶 380）：'],
      table: {
        headers: ['档位', '饥饿消耗', '理智消耗'],
        rows: [
          ['第 1 次（重置后）', '3', '1'],
          ['第 2 次（5 秒内）', '6', '2'],
          ['第 3 次（5 秒内）', '9', '3'],
          ['第 4 次及以后（5 秒内）', '12', '4'],
        ],
      },
      links: ['lunar-observatory', 'infused-glass-cutter', 'equipment-repair', 'tempered-prefab-codes'],
    },
  ];
  addSources(glass, 'content/common/lunar_observatory.lua', 'content/scripts/lunarobservatory2hm.lua');

  // 8. Update Nirvana Set article
  const nirvana = touch('nirvana-set');
  nirvana.summary = '击败龙蝇掉落「涅槃龙鳞」制作的火焰重甲套装（专属美术 @萌星）。头盔与身甲均 1300 耐久、90% 防御、红宝石 1:650 修复，单件防火防冻；套装提供 100% 防雨、+20% 增伤、+15% 移速、自身 1.05 易伤、目标 1.1 易伤（4 秒）与安全火，受击触发龙蝇三连拍。';
  nirvana.sections = [
    {
      title: '基础属性与单件效果',
      table: {
        headers: ['项目', '涅槃龙鳞盔', '涅槃龙鳞甲'],
        rows: [
          ['物理防御与耐久', '90% 防御／1300 耐久', '90% 防御／1300 耐久'],
          ['修理方式', '红宝石 ×1 修复 650 耐久', '红宝石 ×1 修复 650 耐久'],
          ['单件效果', '20% 防雨；免疫火焰伤害与冻结', '免疫火焰伤害与冻结'],
        ],
      },
    },
    {
      title: '套装奖励（头甲同穿）',
      table: {
        headers: ['效果', '数值／规则'],
        rows: [
          ['防御与防护', '100% 防雨；免疫火焰与冻结'],
          ['战斗与机动', '+20% 增伤、+15% 移速、自身 1.05 倍易伤'],
          ['攻击附加', '对目标施加 1.1 倍易伤（持续 4 秒）并无视潮湿点燃（不蔓延安全火，不点建筑）'],
          ['受击反击', '触发龙蝇三连拍：半径 1 格地皮（4 距离）连续 3 次 34 火焰范围伤害（间隔 0.35 秒，冷却 8 秒）'],
        ],
      },
      links: ['boss-dragonfly', 'omega-set', 'equipment-repair'],
    },
  ];
  addSources(nirvana, 'content/common/nirvana_set.lua', 'content/scripts/nirvanaset2hm.lua', 'content/scripts/prefabs/nirvana_hat2hm.lua', 'content/scripts/prefabs/nirvana_armor2hm.lua');

  // 9. Update Tempering Shrine (no collision)
  const shrine = touch('tempering-shrine');
  shrine.sections = shrine.sections.map((s, idx) =>
    idx === 0
      ? { ...s, paragraphs: [...(s.paragraphs ?? []), '2.8.15.2.5 起已移除淬炼神龛的物理碰撞体积。'] }
      : s
  );
  addSources(shrine, 'content/scripts/prefabs/tempering_shrine2hm.lua');

  // 10. Update UM compat equipment (add charles_shadowfang2hm & floater note)
  const umEq = touch('um-compat-equipment');
  umEq.sections = [
    ...(umEq.sections ?? []),
    {
      title: '滑行手杖免费皮肤：暗影兽首',
      paragraphs: [
        '永不妥协正式版与测试版的滑行手杖（the_real_charles_t_horse）配有免费皮肤「暗影兽首」（charles_shadowfang2hm，专属美术 @萌星），可通过清洁扫把切换。',
        '2.8.15.2.5 已修复该皮肤及涡流免费皮肤、远古附魔装备落水变空气或回到陆地失效的问题。',
      ],
      links: ['horn-enchant', 'vortex-sword'],
    },
  ];
  addSources(umEq, 'content/common/frostshrine_skin.lua');

  // Touch & attach sources for editorial-backed articles updated in 2.8.15.2.5
  addSources(touch('omega-set'), 'content/common/frostazure_set.lua', 'content/scripts/frostazureset2hm.lua');
  addSources(touch('frosttooth'), 'content/common/frostazure_set.lua', 'content/scripts/frostazureset2hm.lua', 'content/anim/frosttooth2hm.zip');
  addSources(touch('doom-spear'), 'content/common/tempering_gear.lua', 'content/scripts/temperinggear2hm.lua', 'content/scripts/prefabs/doom_spear2hm.lua');
  addSources(touch('winged-backpack'), 'content/common/winged_backpack.lua', 'content/scripts/prefabs/winged_backpack2hm.lua');
  addSources(touch('alchemy-engine'), 'content/easy_other/easy_structures.lua');
  addSources(touch('frost-shrine'), 'content/scripts/prefabs/frostshrine2hm.lua');
  addSources(touch('eternal-boots'), 'content/anim/boots_eternal2hm.zip', 'content/anim/boots_eternal_recovering2hm.zip');
  addSources(touch('horn-enchant'), 'content/easy_other/easy_equipments.lua', 'content/common/frostshrine_skin.lua');
  addSources(touch('multitool'), 'content/easy_other/easy_equipments.lua');
  addSources(touch('thulecite-club'), 'content/easy_other/easy_equipments.lua');
  addSources(touch('vortex-sword'), 'content/scripts/prefabs/sword_vortex2hm.lua');
  addSources(touch('soul-bottle'), 'content/scripts/prefabs/player_soul_bottle2hm.lua');
  addSources(touch('cracked-ageless-watch'), 'content/scripts/prefabs/pocketwatch_heal2hm.lua');
  addSources(touch('tempered-prefab-codes'), 'content/scripts/prefabs2hm.lua');
  addSources(touch('about'), 'content/modinfo.lua');
  addSources(touch('getting-started'), 'content/modinfo.lua');
  addSources(touch('configuration'), 'content/modinfo.lua');

  return updated;
}
