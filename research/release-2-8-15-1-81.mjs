// 2.8.15.1.77–2.8.15.1.81: Crashlands Fish full destiny fishing pipeline & Hermit Crab Lv10-15 questline,
// Tidegather Rod (lanyugui_rod2hm), Nirvana Dragonscale Set (nirvana_scale2hm / nirvana_hat2hm / nirvana_armor2hm),
// Tempering Shrine art/scale/offering-display/vanilla-parity/lighting overhaul, Omega Set full blueprint drop & unified recipe,
// Uncompromising Mode Gliding Cane free skin (charles_shadowfang2hm), Cartographer's Desk rare blueprint parity,
// Multi-Tool shaver restoration & fishing removal, WX-78 Speed Circuit per-chip/panel ramming toggle,
// Lunar/Shadow clone appearance overhaul (shadowappearance2hm), player ally & beefalo lunge/AoE/ram protection,
// UM rat check 4-tier colored announcements & Merm House / Offering Pot save-load regen fix.
const version = '2.8.15.1.81';

export function refreshRelease181(articles, notes) {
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

  // 1. New article: Tidegather Rod (揽余归)
  addArticle({
    id: 'lanyugui-rod',
    title: '揽余归',
    category: 'items',
    tag: '新增',
    icon: 'lanyugui_rod2hm',
    summary: '免切换形态的海陆双用钓竿。寄居蟹隐士好感度 11 级解锁兑换，100 点耐久、0 耐久不销毁且可用浮木桩修复；大幅缩短陆钓咬钩时间、增加海钓抛竿距离，并显著提升战鱼与神兵鱼钓取概率。',
    keywords: '揽余归 海陆双钓 海陆双钓竿 钓竿 鱼竿 寄居蟹隐士 战鱼 神兵鱼 神兵鱼鱼饵 浮木桩 外壳碎片 月岩 活木 钢丝绵 薇诺娜 校准观察镜 稀有蓝图 lanyugui_rod2hm',
    source: [
      'content/common/crashlands_fish.lua',
      'content/scripts/crashlandsfish2hm.lua',
      'content/scripts/prefabs/crashlands_fish2hm.lua',
      'content/easy_other/easy_structures.lua',
    ],
    configKeys: [],
    sections: [
      {
        title: '获取与配方',
        paragraphs: [
          '推进寄居蟹隐士新增支线「钓鱼狂潮」并将好感度提升至 11 级后，即可在隐士摊位直接兑换「揽余归」。',
          '兑换与制作配方为：浮木桩 ×4、外壳碎片 ×5、月岩 ×3、活木 ×2、钢丝绵 ×2。',
          '薇诺娜可使用校准观察镜扫描成品「揽余归」学会制作原型；学会原型后，也可在开启制图桌制蓝图时消耗莎草纸将其拓印为防火的稀有蓝图。',
        ],
      },
      {
        title: '海陆双钓与基础属性',
        table: {
          headers: ['项目', '规格与机制'],
          rows: [
            ['操作方式', '无需切换形态：对池塘/绿洲左键即可陆钓，对海面或冰钓洞右键即可海钓。'],
            ['陆钓效率', '等待咬钩 2～20 秒、拉扯 0～5 秒（原版 2 倍速，对齐永不妥协浮木钓杆），且陆钓绝不断竿销毁。'],
            ['海钓性能', '基础最大抛竿距离 7 格（较普通海钓竿 +2 格），自带 2 格容器，可装配普通浮标/鱼饵与神兵鱼鱼饵。'],
            ['耐久与修理', '100 点耐久，降至 0 时不会销毁（仅停用钓鱼与攻击）；向钓竿塞入浮木桩可修复耐久，每个浮木桩恢复 10 点。'],
            ['神兵鱼特权', '塞入神兵鱼鱼饵时，普通海钓竿仅支持海钓获取神兵鱼，而「揽余归」同时支持池塘、绿洲与海钓获取神兵鱼。'],
          ],
        },
        links: ['crashlands-fish', 'cartography-desk', 'multitool', 'tempered-prefab-codes'],
      },
    ],
  });

  // 2. New article: Nirvana Dragonscale Set (涅槃龙鳞套装)
  addArticle({
    id: 'nirvana-set',
    title: '涅槃龙鳞套装',
    category: 'items',
    tag: '新增',
    icon: 'nirvana_hat2hm',
    summary: '击杀龙蝇掉落涅槃龙鳞并在供奉纯粹恐惧的淬炼神龛合成的火焰防具套装（涅槃龙鳞盔、涅槃龙鳞甲）。单件抗火、免冻并可施加不蔓延安全火；成套免疫火焰伤害、浴火回血、过热不扣血量上限，并自带 16 分钟冷却的免死烈焰爆炸。',
    keywords: '涅槃龙鳞套装 涅槃龙鳞盔 涅槃龙鳞甲 涅槃龙鳞 龙蝇 淬炼神龛 纯粹恐惧 饼干切割机帽子 鳞甲 抗火 免疫火焰 免疫冻结 安全火 燃烧增伤 免死 爆炸 龙的怒火 热源回耐久 nirvana_scale2hm nirvana_hat2hm nirvana_armor2hm',
    source: [
      'content/common/nirvana_set.lua',
      'content/scripts/nirvanaset2hm.lua',
      'content/scripts/prefabs/nirvana_scale2hm.lua',
      'content/scripts/prefabs/nirvana_hat2hm.lua',
      'content/scripts/prefabs/nirvana_armor2hm.lua',
      'content/scripts/prefabs/eyeturret_safefire2hm.lua',
    ],
    configKeys: [],
    sections: [
      {
        title: '材料获取与制作站',
        paragraphs: [
          '击杀龙蝇（含原版、加强与新龙蝇，暗影分身除外）必定掉落 2～4 个「涅槃龙鳞」。',
          '向「为爽-淬炼神龛」供奉纯粹恐惧后，靠近神龛即可解锁制作涅槃龙鳞盔与涅槃龙鳞甲：',
        ],
        table: {
          headers: ['装备', '制作配方', '装备部位'],
          rows: [
            ['涅槃龙鳞盔', '涅槃龙鳞 ×1、饼干切割机帽子 ×1', '头部'],
            ['涅槃龙鳞甲', '涅槃龙鳞 ×1、鳞甲 ×1', '身体'],
          ],
        },
      },
      {
        title: '单件属性对比',
        table: {
          headers: ['项目', '涅槃龙鳞盔', '涅槃龙鳞甲'],
          rows: [
            ['物理防御', '80%', '85%'],
            ['最大耐久', '825', '1250'],
            ['防雨与干燥', '20% 防雨；干燥速度 +100%（×2）', '干燥速度 +100%（×2）'],
            ['龙蝇减伤', '龙蝇对你造成的伤害额外减免 10%', '龙蝇对你造成的伤害额外减免 10%'],
            ['火抗与免冻', '抗火（火焰伤害降至 30%）；免疫冻结', '抗火（火焰伤害降至 30%）；免疫冻结'],
            ['点燃与燃烧联动', '手持武器攻击目标施加不蔓延安全火；被点燃的目标对你伤害 -10%', '受近战攻击时反点燃攻击者（不蔓延安全火）；燃烧伤害 ×1.3'],
          ],
        },
        paragraphs: [
          '头盔攻击点燃、盔甲受击反点燃与套装免死爆炸点燃均采用眼睛炮塔同款不蔓延安全火，仅灼烧命中的生物目标，绝不蔓延到建筑、植物或烧毁战利品掉落物。',
        ],
      },
      {
        title: '套装奖励与涅槃免死',
        table: {
          headers: ['套装效果', '具体数值与规则'],
          rows: [
            ['火焰免疫', '完全免疫火焰伤害（替代单件 70% 火焰减伤）。'],
            ['龙蝇减伤', '龙蝇对你造成的伤害额外减免 25%（替代单件 10%）。'],
            ['急速干燥', '干燥速度 +400%（×5）。'],
            ['浴火回复', '沐浴在火焰中时，每 4 秒回复 1 点生命。'],
            ['过热保护', '过热不再扣除生命上限（兼容永不妥协的过热血上限惩罚）。'],
            ['点燃压制与增伤', '攻击已被点燃的目标时，6 秒内其对你造成的近距伤害（来源距离 ≤ 2.5 格）额外减少 10%；目标承受的燃烧伤害提升至 ×1.8。'],
            ['致命伤免疫爆炸', '受到致命伤害时免疫该次死亡，立刻触发半径 5 格的 200 点范围烈焰爆炸并点燃周围敌对生物（不蔓延安全火），同时涅槃龙鳞盔与涅槃龙鳞甲脱落在地（手持武器不脱落），进入 16 分钟（960 秒）冷却；冷却随存档保存，期间无法穿戴涅槃龙鳞套装。'],
          ],
        },
      },
      {
        title: '龙的怒火：热源修复耐久',
        paragraphs: [
          '穿戴涅槃龙鳞盔或涅槃龙鳞甲任一件即可免疫冻结。',
          '将涅槃龙鳞套装护甲脱落在地面并置于温度 ≥ 60℃ 的热源附近时，每秒自动恢复 2 点耐久（装备在身上或存放在背包/容器内时不触发，仅脱落在地上生效）。',
        ],
        links: ['tempering-shrine', 'boss-dragonfly', 'scalemail', 'eyeturret', 'tempered-prefab-codes'],
      },
    ],
  });

  // 3. Refresh Crashlands Fish: pre-rolled pure RNG fishing pipeline & Hermit Crab Lv10-15 questline
  const fish = touch('crashlands-fish');
  fish.summary = '四把崩溃大陆彩蛋战鱼（神兵鱼、爆鲸鱼、紫剑鱼、摇摆鱼）及神兵鱼鱼饵，均为无限耐久武器；按钓竿档位与水域类型以纯随机预掷存盘机制钓取，并接入寄居蟹隐士 10→15 级支线。';
  fish.keywords = '神兵鱼 爆鲸鱼 紫剑鱼 摇摆鱼 神兵鱼鱼饵 megagong bonkagong jackagong wobblygong 崩溃大陆 彩蛋 战鱼 钓鱼 寄居蟹隐士 揽余归 格挡 流血 眩晕 混乱 季节鱼';
  addSources(fish, 'content/common/crashlands_fish.lua', 'content/scripts/crashlandsfish2hm.lua', 'content/scripts/parryweapon2hm.lua', 'content/scripts/prefabs/crashlands_fish2hm.lua');
  fish.sections = [
    {
      title: '纯随机预掷钓取与防重复规则',
      paragraphs: [
        '使用普通钓竿、海钓竿或「揽余归」钓鱼上钩瞬间，按「钓竿档位（普通 / 揽余归）× 水域类型（池塘 / 绿洲 / 普通海鱼 / 季节海鱼）」独立结算是否将当前渔获替换为战鱼。不设宿命序列或期望门槛，每次垂钓均为纯粹独立随机。',
        '防回档机制对齐沉底宝箱：每条海鱼在生成时、每个池塘/绿洲在生成与每次钓起换杆时，都会在服务端用纯随机提前掷好结果并随世界存盘（不走网络变量，客户端及透视模组均不可见），原地存盘回档重钓不会改变当次结果。寄居蟹隐士 15 级谢礼的额外随机奖励同样在隐士生成时预掷存盘。',
        '每名玩家前 3 次钓到基础战鱼时，按固定顺序不重复依次获得：第 1 把摇摆鱼 → 第 2 把爆鲸鱼 → 第 3 把紫剑鱼；第 4 把起每 3 把为一轮无放回纯随机抽取（每轮第 1 把 1/3、第 2 把 1/2、第 3 把补齐剩余 1 把，轮内绝不重复），并支持地表/洞穴跨分片同步与天体传送门换人保留。绿洲垂钓仅在本次上钩为鱼类时参与判定，绝不顶掉湿皱包裹。',
      ],
    },
    {
      title: '钓取概率一览',
      table: {
        headers: ['水域 / 渔获类型', '普通钓竿 / 海钓竿（基础战鱼）', '揽余归（基础战鱼）', '普通海钓竿 + 神兵鱼鱼饵（神兵鱼）', '揽余归 + 神兵鱼鱼饵（神兵鱼）'],
        rows: [
          ['池塘陆钓', '0.05%', '0.15%', '不支持（需揽余归）', '5%'],
          ['绿洲湖泊（仅出鱼时）', '0.3%', '1.5%', '不支持（需揽余归）', '15%'],
          ['海钓普通鱼', '0.15%', '0.5%', '5%', '10%'],
          ['海钓季节鱼', '0.8%', '3%', '15%', '25%'],
        ],
      },
      paragraphs: [
        '神兵鱼需将「神兵鱼鱼饵」装入海钓竿（仅海钓）或「揽余归」（支持海钓与陆钓）后方可触发判定。断线、拉断、过远或中途打断均会保护鱼饵不消耗，仅在成功钓起神兵鱼时消耗 1 个鱼饵。',
      ],
    },
    {
      title: '寄居蟹隐士支线（10 级 → 15 级）',
      table: {
        headers: ['阶段与好感度', '触发与提交要求', '解锁内容与谢礼'],
        rows: [
          ['钓鱼狂潮（10 → 11 级）', '向寄居蟹隐士交还开裂珍珠解锁；按任意顺序交付 4 条符合重鱼要求（≥70% 重量）的季节鱼：落叶比目鱼、花朵金枪鱼、冰鲷鱼、炽热太阳鱼。', '好感度升至 11 级，隐士摊位解锁「揽余归」兑换，同时开启支线「战鱼」。'],
          ['战鱼（11 → 14 级）', '逐一向寄居蟹隐士提交摇摆鱼、爆鲸鱼、紫剑鱼三把基础战鱼。', '每交付一把好感度 +1（满 14 级）；以「一包谢意」返还 3 把基础战鱼 + 蜂蜜 ×1，解锁支线「鱼之传奇」与摊位「神兵鱼鱼饵」兑换（3 把基础战鱼各 1 + 铥矿 ×5）。'],
          ['鱼之传奇（14 → 15 级）', '向寄居蟹隐士提交神兵鱼。', '好感度达到 15 级上限；以「一包谢意」返还神兵鱼 ×1 + 蜂蜜 ×5，并附带宿命独立概率的坎普斯背包（1%）与随机首领战利品（5%，6 选 1）。'],
        ],
      },
    },
    {
      title: '四把战鱼属性总览',
      table: {
        headers: ['武器', '代码', '基础属性', '特殊效果'],
        rows: [
          ['神兵鱼', 'megagong', '75 普通 + 50 位面伤害，1.8 攻击距离，无限耐久', '复用铥矿棒格挡机制（独立 5 秒冷却，不影响铥矿棒），格挡近战时 66% 概率反伤攻击者 50% 伤害；每次攻击 50% 概率附加流血（每秒 -3 生命，持续 10 秒）。'],
          ['爆鲸鱼', 'bonkagong', '51 伤害，无限耐久', '命中 33% 概率眩晕非巨兽目标 1.5 秒（对巨兽无效），头顶显示眩晕漩涡特效。'],
          ['紫剑鱼', 'jackagong', '59.5 伤害，无限耐久', '命中 50% 概率附加流血（每秒 -2 生命，持续 10 秒）。'],
          ['摇摆鱼', 'wobblygong', '51 伤害，无限耐久', '命中 50% 概率令非巨兽目标 AI 混乱 3 秒，头顶显示混沌特效。'],
        ],
      },
      paragraphs: [
        '2.8.15.1.80 起补全四把战鱼 3/4 视角挥砍与刀光帧，修复格挡武器指示圈切换与充能时间表现。',
      ],
      links: ['lanyugui-rod', 'thulecite-club', 'tempered-prefab-codes'],
    },
  ];

  // 4. Refresh Tempering Shrine
  const shrine = touch('tempering-shrine');
  shrine.summary = '随「淬炼之年」活动登场的专属制作站建筑。全员零科技可制作，外观与交互全面对齐原版神龛，供台实时显示噩梦燃料或纯粹恐惧贡品；供奉纯粹恐惧时开启光照、解锁涅槃龙鳞套装制作，并令世界内低理智玩家不再生成寄生暗影。';
  shrine.keywords = '淬炼神龛 为爽-淬炼神龛 淬炼之年 活动 供奉 噩梦燃料 纯粹恐惧 寄生暗影 制作站 蜂王雕像草图 荆棘鞍 涅槃龙鳞套装 光照';
  addSources(shrine, 'content/common/tempering_shrine.lua', 'content/scripts/temperingshrine2hm.lua', 'content/scripts/prefabs/tempering_shrine2hm.lua', 'content/common/nirvana_set.lua');
  shrine.sections = [
    {
      title: '淬炼之年与制作配方',
      paragraphs: [
        '创建世界启用淬炼之季时，世界规则「活动」中会自动新增「淬炼之年」并默认设为「总是」。',
        '「为爽-淬炼神龛」无需科技即可由任意角色制作，配方为：金块 ×3、木板 ×2、绳子 ×1。2.8.15.1.81 更换游戏内精修细线贴图并将比例放大对齐原版齿轮马神龛，供台可实时展示当前供奉物品。',
      ],
    },
    {
      title: '两种供奉方式',
      table: {
        headers: ['供奉材料', '光照与生效功能'],
        rows: [
          ['噩梦燃料', '无光照；激活基础淬炼神龛制作站（例如提交蜂王雕像草图后解锁制作荆棘鞍）。'],
          ['纯粹恐惧', '开启光照；包含噩梦燃料的全部功能，额外解锁制作「涅槃龙鳞盔」与「涅槃龙鳞甲」，并使当前世界内低理智玩家不再生成寄生暗影。'],
        ],
      },
    },
    {
      title: '神龛交互规则',
      paragraphs: [
        '交互逻辑全面对齐原版活动神龛：空置状态不弹出专属制作栏，激活状态不再对无关物品误弹「给予」提示。',
        '用锤子敲击已供奉的神龛 1 下会弹出真实贡品（噩梦燃料或纯粹恐惧）并重置为空置状态，不会丢失已提交学会的雕像草图；被点燃烧毁时贡品化灰并重置。',
      ],
      links: ['nirvana-set', 'bramble-saddle', 'world-shadow'],
    },
  ];

  // 5. Refresh Omega Set & Frostjaw
  const omega = touch('omega-set');
  omega.summary = '击败大霜鲨一次性掉落整套蓝图解锁的暗影近战防具套装（头盔与盔甲配方均为霜冻核心 ×1 + 冰魄鲨牙 ×1）。头盔 80% 防御 825 耐久、盔甲 85% 防御 1250 耐久（各 5 位面防御、抗大霜鲨额外减伤），成套附带 4 秒前置的 50 血反伤寒霜护盾；放入寒霜核升级钓具容器每秒回 2 点耐久。';
  omega.keywords = '欧米茄头盔 欧米茄盔甲 欧米茄套装 大霜鲨 蓝图 霜冻核心 冰魄鲨牙 暗影装备 寒霜护盾 反伤 抗击退 免疫冻结 钓具容器';
  addSources(omega, 'content/common/omega_set.lua', 'content/epic/sharkboi.lua');
  omega.sections = [
    {
      title: '获取、属性与套装奖励',
      paragraphs: [
        '击败大霜鲨首次进入交易状态时，一次性掉落整套蓝图（欧米茄头盔蓝图 ×1 + 欧米茄盔甲蓝图 ×1），无需多次刷取。学习后配方统一为：欧米茄头盔（霜冻核心 ×1 + 冰魄鲨牙 ×1）80% 防御、825 耐久、5 位面防御、20% 防雨、大霜鲨伤害额外减免 10%；欧米茄盔甲（霜冻核心 ×1 + 冰魄鲨牙 ×1）85% 防御、1250 耐久、5 位面防御、大霜鲨伤害额外减免 10%、抗击退、免疫冻结。两件均视为暗影装备（暗影等级同绝望护甲）。',
        '单件提供自身 1.2 倍易伤、近距（≤2.5 格）攻击自身 1.2 倍增伤 3 秒，五类正向效果（加速、增伤、物品/食物/灵魂治疗）生效 50%；套装改为五类效果生效 75%、大霜鲨伤害额外减免 25%、自身 1.3 倍易伤、近距攻击自身 1.3 倍增伤 + 目标 1.15 倍易伤 4 秒，穿戴 4 秒后生成 50 血寒霜护盾（仅吃欧米茄最高减伤、66% 反伤、期间骑牛免击飞/击退/控制击落，破裂后 40 秒冷却）。放入霜冻核心升级过的钓具容器每秒恢复 2 点耐久（0 耐久消失）。',
      ],
    },
  ];

  const sharkboi = touch('boss-frostjaw-combat');
  addSources(sharkboi, 'content/common/omega_set.lua');

  const dragonfly = touch('boss-dragonfly');
  addSources(dragonfly, 'content/common/nirvana_set.lua');

  // 6. Refresh Multi-Tool & Cartographer's Desk & Turf-Raiser Helm
  const multitool = touch('multitool');
  addSources(multitool, 'content/easy_other/easy_equipments.lua');
  multitool.summary = '兼具斧、镐、铲、锤、锄、剃刀和船桨用途的远古工具。';
  multitool.sections = [
    {
      title: '功能变更（2.8.15.1.80）',
      paragraphs: [
        '移除多用斧镐的池塘钓鱼功能（海陆双钓改由新钓竿「揽余归」承担），并重新恢复剃刀（shaver2hm）功能，可直接用来剃毛。',
      ],
      links: ['lanyugui-rod', 'equipment-repair', 'horn-enchant'],
    },
  ];

  const carto = touch('cartography-desk');
  addSources(carto, 'content/easy_other/easy_structures.lua');
  carto.sections.push({
    title: '稀有蓝图拓印适配',
    paragraphs: [
      '2.8.15.1.80 起，使用成品与莎草纸拓印已学配方时，若该配方属于稀有或失落科技（配方科技等级 ≥ 10，例如「揽余归」、欧米茄套装等），制图桌会自动产出原版稀有蓝图：使用稀有蓝图贴图与命名，且移除可燃属性（防火）。',
    ],
    links: ['lanyugui-rod', 'omega-set'],
  });
  if (notes["Cartographer's Desk Make Blueprint"]?.paragraphs) {
    notes["Cartographer's Desk Make Blueprint"].paragraphs.push(
      '拓印科技等级 ≥ 10 的稀有/失落配方时，自动生成防火的原版稀有蓝图。',
    );
  }

  const antlionHat = touch('turf-raiser-helm');
  addSources(antlionHat, 'content/easy_other/easy_equipments.lua');

  // 7. Refresh WX-78 Speed Circuit Ram Toggle & Ally Protection
  const wx78 = touch('role-wx78');
  addSources(wx78, 'content/scripts/wx78draftmotion2hm.lua', 'content/scripts/wx78draftcircuits2hm.lua', 'content/scripts/wx78draftfusion2hm.lua', 'content/common/common.lua');
  notes['WX-78 Circuit Ram'] = {
    requires: ['enable hard mode', 'role_nerf', 'WX-78 Hard'],
    paragraphs: [
      '默认开启。启用后加速/超级加速电路改为持续奔跑加速并附带冲撞（伤害 76.5 × (1 + 级数/2)），冲撞现已保护队友随从与已绑定/驯服/带鞍皮弗娄牛。',
      '游戏内可随时手持电路提取器右键背包中的加速电路，或在电路面板内右键已安装的加速电路，自由切换「关闭冲撞（原版移速）」与「开启冲撞」；任一已装加速电路关闭冲撞即全身切回原版移速并保留融合移速倍率，融合电路会继承关闭冲撞状态。',
    ],
  };

  // 8. Refresh Shadow World, Lunar Possession, Bearger (Lunar Clone Appearance Overhaul)
  const worldShadow = touch('world-shadow');
  addSources(worldShadow, 'content/scripts/shadowappearance2hm.lua', 'content/shadowworld.lua', 'content/scripts/components/spawnfader2hm.lua', 'content/scripts/components/despawnfader2hm.lua');
  const lunarPos = touch('boss-lunar-possession');
  addSources(lunarPos, 'content/epic/lunarepic.lua', 'content/scripts/shadowappearance2hm.lua');
  const bearger = touch('boss-bearger');
  addSources(bearger, 'content/epic/bearger.lua', 'content/scripts/shadowappearance2hm.lua');

  // 9. Refresh UM Compatibility & Free Gliding Cane Skin & Merm House Fix
  const umCompatEquip = touch('um-compat-equipment');
  addSources(umCompatEquip, 'content/common/frostshrine_skin.lua');

  const umCompat = touch('um-item-compatibility');
  addSources(umCompat, 'content/easy_other/um_patch.lua', 'content/easy_other/um_food_stats.lua', 'content/common/patch.lua');
  const ratSection = umCompat.sections.find((s) => s.title === '鼠潮分宣告');
  const ratParagraphs = [
    '开启鼠潮宣告时，正式版和测试版的鼠潮检测现按「安全／加速／高危（≥70% 上限或不足 1 天）／满值」四档播报，客户端聊天栏自动渲染彩色徽章标签，直观列出本次提前或推迟的秒数与距下次鼠潮时间。',
    '来源明细按分值由高到低逐行展示前 5 处主要加分项（含野外鼠巢数量与加分统计），其余来源合并汇总，避免刷屏。',
  ];
  if (ratSection) {
    ratSection.paragraphs = ratParagraphs;
  } else {
    umCompat.sections.push({ title: '鼠潮分宣告', paragraphs: ratParagraphs });
  }
  umCompat.sections.push({
    title: '鱼人房与供奉锅读档再生修复',
    paragraphs: [
      '修复服务器重开或读档时因供奉锅（offering_pot / offering_pot_upgraded）与鱼人房加载顺序不同导致海带加速事件丢失、或与永不妥协多倍鱼人守卫房倍率叠加引发再生时间异常膨胀的问题；读档后自动重广播供奉锅状态并对鱼人房再生剩余时间执行上限钳制。',
      '同步修复永不妥协食材数值换算（um_food_stats）在模组环境中查询熟食原型时漏写 GLOBAL.Prefabs 的问题。',
    ],
  });

  // 10. Refresh Wigfrid, Zenith World, Prefab Codes, About & Getting Started
  const wigfrid = touch('role-wigfrid');
  addSources(wigfrid, 'content/common/common.lua');

  const zenith = touch('zenith-world');
  addSources(zenith, 'content/scripts/prefabs/zenith_ruins_turret2hm.lua');

  const prefabs = touch('tempered-prefab-codes');
  addSources(
    prefabs,
    'content/scripts/prefabs2hm.lua',
    'content/scripts/prefabs/crashlands_fish2hm.lua',
    'content/scripts/prefabs/nirvana_scale2hm.lua',
    'content/scripts/prefabs/nirvana_hat2hm.lua',
    'content/scripts/prefabs/nirvana_armor2hm.lua',
    'content/scripts/prefabs/tempering_shrine2hm.lua',
    'content/scripts/prefabs/saddle_bramble2hm.lua',
  );

  const about = touch('about');
  addSources(about, 'content/modinfo.lua');
  const gs = touch('getting-started');
  addSources(gs, 'content/modinfo.lua');
  const cfg = touch('configuration');
  addSources(cfg, 'content/modinfo.lua');

  return updated;
}
