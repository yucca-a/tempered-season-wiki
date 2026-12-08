// 2.8.15.1.63–2.8.15.1.66: Wigfrid beefalo aura, shadow magic remaining-time inspect, alchemy engine guano exchange,
// Turf-Raiser Helm targeted watering, UM hermit salt / sludge fuel fixes, bearger plush durability, UM Beta zh localization,
// rat raid announcement, Zenith surface sanity drain / cave vanilla temperature / Zenith Archaic Boat, Nightmare Werepig
// enhancement, Ancient Headdress, Doom, Sweet Dream, Omega Set rebalance with Frostjaw's Blessing and fruit fly range tending.
const version = '2.8.15.1.66';

export function refreshRelease166(articles, notes) {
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
  const addKeys = (article, ...keys) => {
    article.configKeys = [...new Set([...(article.configKeys ?? []), ...keys])];
  };
  const addSources = (article, ...files) => {
    article.source = [...new Set([...(article.source ?? []), ...files])];
  };

  const gear = ['content/common/tempering_gear.lua', 'content/scripts/temperinggear2hm.lua'];

  addArticle({
    id: 'ancient-headdress',
    title: '远古头饰',
    category: 'items',
    tag: '新增',
    icon: 'ancient_headdress2hm',
    summary: '在远古伪科学站制作的头盔。0% 防御、1625 耐久，移速 +10%，代价是受到的伤害变为 1.2 倍；佩戴时受击不会被打出硬直，每次被攻击按原始伤害消耗耐久。',
    keywords: '远古头饰 头盔 远古伪科学站 铥矿 红宝石 移速 易伤 硬直 霸体',
    source: [...gear, 'content/scripts/prefabs/ancient_headdress2hm.lua'],
    configKeys: [],
    sections: [
      { title: '制作与属性', paragraphs: ['远古伪科学站制作（不可学习配方）：铥矿 ×4、噩梦燃料 ×4、红宝石 ×1。0% 防御、1625 耐久、移速 +10%、受到的伤害 ×1.2，受击无硬直。'] },
    ],
  });

  addArticle({
    id: 'doom-spear',
    title: '厄运',
    category: 'items',
    tag: '新增',
    icon: 'doom_spear2hm',
    summary: '击败梦魇疯猪必掉蓝图解锁的武器。基础伤害 68、250 次耐久，移速 -5%、理智 -16/分钟；会把身上其他易伤中超出 1 倍部分的 25% 转为基础伤害，右键可消耗 5% 耐久冲刺斩击。',
    keywords: '厄运 武器 梦魇疯猪 蓝图 绝望石 告密的心 长矛 易伤 冲刺 斩击',
    source: [...gear, 'content/scripts/prefabs/doom_spear2hm.lua', 'content/easy_other/easy_structures.lua'],
    configKeys: [],
    sections: [
      { title: '获取与属性', paragraphs: ['击败梦魇疯猪必掉 1 张蓝图（每只仅一次，分身不掉）。配方：绝望石 ×4、告密的心 ×1、长矛 ×1。基础伤害 68，250 次耐久。'] },
    ],
  });

  addArticle({
    id: 'sweet-dream',
    title: '甜蜜的梦',
    category: 'food',
    tag: '新增',
    icon: 'sweetdream2hm',
    summary: '烹饪锅固定配方料理，一锅 4 个、不会腐烂。每天前 3 个在 5 秒内回复 22 理智，之后减速 5% 持续 5 秒；第 4 个起改为 5 秒内扣 55 理智，随后晕倒 5 秒。',
    keywords: '甜蜜的梦 料理 蜂巢 蜂蜜 噩梦燃料 果度 理智 晕倒 不腐烂',
    source: ['content/scripts/foodsdata2hm.lua', ...gear, 'content/common/food_util.lua'],
    configKeys: [],
    sections: [
      { title: '配方与效果', paragraphs: ['蜂巢 ×1、蜂蜜 ×1、噩梦燃料 ×1，再加至少 1 果度。生命／饥饿／理智各 +4，每天前 3 个回理智，之后吃会扣理智并晕倒。'] },
    ],
  });

  addArticle({
    id: 'zenith-ancient-boat',
    title: '天顶古董船',
    category: 'items',
    tag: '新增',
    icon: 'boat_ancient_item',
    summary: '天顶世界专属的大型船只。在航海科技站制作套件，船体半径是原版古董船的两倍，中央有 16 格船舱，船体生命 1600；船舱里放着建造护符和船补丁时会自动补洞。',
    keywords: '天顶古董船 古董船 套件 航海 船舱 补洞 建造护符 船补丁 海泥补丁 天顶世界',
    source: ['content/common/zenith_world.lua', 'content/scripts/prefabs/zenith_ancient_boat2hm.lua', 'content/scripts/zenith_surface/ocean_wave_rules.lua', 'content/scripts/prefabs/zenith_ocean_current_wave.lua', 'content/modmain.lua'],
    configKeys: ['zenith_world'],
    sections: [
      { title: '制作与船体', paragraphs: ['航海科技站原型制作套件：浮木 ×10、龙鳞 ×1、建造护符 ×1、懒人护符 ×1。半径为原版古董船两倍，16 格船舱，船体生命 1600。'] },
    ],
  });

  notes.nightmare_werepig = {
    requires: [],
    paragraphs: [
      '默认关闭，独立加载，不依赖困难模式或“猪人加强”。梦魇疯猪锤地时沿攻击方向每隔 3.5 距离砸出一个坑，共 7～8 个（遇到不能走的地面就停），每个坑上方落下一块洞穴落石，3 秒后消失且没有掉落；生命低于 90% 时，飞扑结束后会闪移到当前目标玩家附近再扑一次。',
    ],
  };

  notes.um_beta_zh = {
    requires: [],
    conditions: '需要同时启用永不妥协测试版，且游戏语言为中文。',
    paragraphs: [
      '默认开启。内置永不妥协测试版的全量中文汉化（图鉴、技能树、角色检查语与台词），优先级最高；同时启用了工坊汉化 3597225156 时会自动屏蔽后者，避免旧文件覆盖导致崩档。关闭本项即可改用外部汉化。',
    ],
  };

  const fruitflyNote = notes.fruitfly;
  if (fruitflyNote?.paragraphs) {
    fruitflyNote.paragraphs = fruitflyNote.paragraphs.map((p) => p.replace('8 范围群体照料由额外改动加载。', '友好果蝇照料作物时顺带照料周围 8 范围内的其他作物，同样由这一项加载。'));
  }

  const bees = touch('creature-bees');
  const beeSection = bees.sections.find((s) => s.title === '友好果蝇');
  if (beeSection?.paragraphs) {
    beeSection.paragraphs = [
      '“果蝇加强”将友好果蝇的攻击目标判定限制为玩家，普通生物不能按通常方式选中它攻击；这不是直接设置生命无敌。',
      '同一项还会让友好果蝇成功照料一株作物时，同时照料这株作物周围 8 范围内的其他作物，不再需要“额外改动”。',
    ];
  }

  const pigman = touch('creature-pigman');
  addKeys(pigman, 'nightmare_werepig');
  addSources(pigman, 'content/epic/nightmare_werepig.lua', 'content/common/tempering_gear.lua');

  const um = touch('um-item-compatibility');
  addKeys(um, 'um_beta_zh');
  addSources(um, 'content/common/um_beta_zh.lua', 'content/common/um_compat_fixes.lua');
  um.sections.push(
    { title: '测试版汉化', paragraphs: ['“永不妥协测试版汉化”默认开启，在中文环境下为永不妥协测试版补全图鉴、技能树、角色检查语与台词，并顺带修复测试版部分料理效果缺失、角色简介重复显示的问题。同时启用工坊汉化 3597225156 时会自动屏蔽它；想继续用外部汉化，关闭本项即可。'] },
    { title: '鼠潮分宣告', paragraphs: ['开启鼠潮宣告时，正式版和测试版的宣告统一为紧凑的汇总样式：总鼠巢分、状态（安全／加速中／已达上限）、鼠巢数量、预计天数，以及按玩家、容器、地面分组的加分来源。修复测试版近期更新后宣告不显示加分来源食物的问题。'] },
    { title: '无需开启补丁的修复', paragraphs: ['只要加载永不妥协（正式版或测试版）就会生效：原版寄居蟹的防滑粉和防滑粉区域恢复防滑效果，不会再被永不妥协的打滑累积绕过；燃料烹饪锅（含便携烹饪锅）空锅时可以直接用海泥、海泥提取物添加燃料，不会被误当成放入物品。'] },
  );

  const zenith = touch('zenith-world');
  addSources(zenith, 'content/scripts/prefabs/zenith_ancient_boat2hm.lua', 'content/weather/temperature.lua');
  const zLast = zenith.sections.at(-1);
  zLast.links = [...new Set([...(zLast.links ?? []), 'zenith-ancient-boat'])];

  const omega = touch('omega-set');
  addSources(omega, 'content/scripts/bootlegnonslip2hm.lua');
  touch('frosttooth');

  for (const id of [
    'role-wigfrid', 'creature-beefalo-bonding', 'shadow-manipulator', 'alchemy-engine',
    'turf-raiser-helm', 'fuel-cooking', 'bearger-plush',
  ]) {
    touch(id);
  }
  addSources(articles.find((a) => a.id === 'role-wigfrid'), 'content/common/wigfrid_beefalo_aura.lua');
  addSources(articles.find((a) => a.id === 'creature-beefalo-bonding'), 'content/common/wigfrid_beefalo_aura.lua');
  addSources(articles.find((a) => a.id === 'shadow-manipulator'), 'content/easy_other/easy_structures.lua', 'content/scripts/shadowmagic2hm.lua');
  addSources(articles.find((a) => a.id === 'turf-raiser-helm'), 'content/easy_other/easy_equipments.lua');
  addSources(articles.find((a) => a.id === 'fuel-cooking'), 'content/common/um_compat_fixes.lua');
  addSources(articles.find((a) => a.id === 'bearger-plush'), 'content/scripts/prefabs/bearger_plush2hm.lua');

  return updated;
}
