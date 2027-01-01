// 2.8.15.1.67: Bearger rework documentation (12000 HP, hunger drain, 6 rotating dishes, predictive quake pits),
// Doom rebalance (5% DR, 3% dash cost, 3s CD, shadow magic level/Wanda bonus, client repair fix),
// Omega Set alignment & refreshed art, Winged Backpack insulation tooltip, Winona full electrical overcharge,
// Wickerbottom bookcase daily-book drag & sort, HUD-mod UI drag compat, UM character RMB vs hand-tool priority,
// mannequin follower compat fixes, and friendly/NPC Abigail shadow clone compatibility.
const version = '2.8.15.1.67';

export function refreshRelease167(articles, notes) {
  const updated = [];
  const touch = (id) => {
    const a = articles.find((item) => item.id === id);
    if (!a) throw Error('Missing article ' + id);
    a.auditedVersion = version;
    updated.push(id);
    return a;
  };
  const addSources = (article, ...files) => {
    article.source = [...new Set([...(article.source ?? []), ...files])];
  };

  // 1. Bearger rework (detailed documentation)
  const bearger = touch('boss-bearger');
  bearger.summary = '普通熊獾生命提至 12000，带命中与范围饱食吸取，每 30 秒轮流进食 6 种料理获取火/冰/月/回血/影/电强化，拍地预判连震 5 个地震坑；装甲熊獾新增远程爪击、催眠云、孢子云与奔跑坐地。';
  addSources(
    bearger,
    'content/epic/bearger_foods2hm.lua',
    'content/scripts/prefabs/bearger_quake2hm.lua',
    'content/scripts/prefabs/beargerrangeattackfx2hm.lua',
  );
  notes.bearger = {
    requires: ['enable hard mode', 'monster_change'],
    paragraphs: [
      '普通熊獾生命值提升至 12000，命中玩家按实际生命伤害等量扣饱食度；周围 18 距离内每秒吸取玩家饱食度（8 距离内每秒 1 点，超出后每远 1 距离递减 0.1 点，18 距离归零）。',
      '普通熊獾本体每 30 秒轮流进食 6 种料理（辣龙椒沙拉、芦笋冷汤、月冻、彩虹糖豆、恐怖国王饼、伏特羊肉冻），每次持续 30 秒，依次获得点燃/寒冷/装甲位面击飞/减伤回血/暗影护盾与大触手/带电增伤强化；拍地时结合目标移速预判 0.5 秒后位置，沿该方向连续震出 5 个地震坑。',
      '普通熊獾与装甲熊獾连续攻击时可挥出远程爪击；装甲熊獾额外获得催眠云、孢子云与奔跑转身坐地，同开永不妥协正式版时还会投掷 5 块巨石与砸出 6 连陷坑。',
    ],
  };

  // 2. Doom Spear rebalance + repair + shadow magic
  const doom = touch('doom-spear');
  doom.summary = '击败梦魇疯猪必掉蓝图解锁的暗影魔法武器。基础伤害 68、250 次耐久，移速 -5%、理智 -16/分钟，手持时常驻 5% 免伤；右键消耗 3% 耐久冲刺斩击（3 秒冷却），计入麦斯威尔魔法等级并享受旺达老年暗影加成。';
  doom.keywords = '厄运 命途 武器 梦魇疯猪 蓝图 绝望石 告密的心 长矛 免伤 冲刺 斩击 暗影魔法 麦斯威尔 旺达 修复';
  doom.sections = [
    {
      title: '获取与属性',
      paragraphs: [
        '击败梦魇疯猪必掉 1 张蓝图（每只仅一次，分身不掉）。配方：绝望石 ×4、告密的心 ×1、长矛 ×1。基础伤害 68，250 次耐久，移速 -5%，理智 -16/分钟，手持时常驻 5% 免伤；可用噩梦燃料（+8 耐久）与绝望石（+52 耐久）修复。',
        '属于暗影魔法武器（与暗夜剑同类），计入麦斯威尔魔法等级，也享受旺达老年暗影增伤与暗影理智抗性。右键消耗 3% 耐久（7.5 次）冲刺 1.5 格地皮，冷却 3 秒，沿途造成基础伤害 ×1.75 的固定伤害。',
      ],
    },
  ];

  // 3. Winona full electrical overcharge compatibility (no editorial override, update sections directly)
  const winonaElec = touch('winona-electrical-upgrades');
  winonaElec.summary = '用套件改造照明装备，并兼容薇诺娜传送伞、遥控器、搬运机器人、模组电器及永不妥协电能转换后的全部电器；由薇诺娜穿戴触摸发电机即可为每件电器解锁最高 200% 过充。';
  winonaElec.keywords = '薇诺娜 女工 电能转换套件 电提灯 电矿工帽 电鼹鼠帽 传送伞 遥控器 搬运机器人 晨星锤 电蚊拍 奔雷矛 过充 发电机 永不妥协';
  const elecCompatIdx = winonaElec.sections.findIndex((s) => s.title === '改造后的变化');
  if (elecCompatIdx >= 0) {
    winonaElec.sections[elecCompatIdx] = {
      title: '改造后的变化与全电器兼容',
      paragraphs: [
        '套件改造后的照明装备改用电池燃料，容量基准沿用原装备，消耗速度为原来的 0.75 倍。晨星锤、电蚊拍和两种奔雷矛也纳入电气装备增强：燃料或计次消耗降为 0.75 倍。过充不会另行加倍消耗。',
        '2.8.15.1.67 起，过充范围扩展至全部电池驱动电器：包括薇诺娜的传送伞、遥控器、搬运机器人、WX-78 无人机遥控器、各类第三方模组电器，以及经永不妥协（正式版或测试版）电能转换套件转化后的全部电器（如电鼹鼠帽等），均可由薇诺娜解锁 200% 上限并参与发电机手充与地面自动充电。',
      ],
    };
  }

  // 4. UM item compatibility: add RMB priority section
  const um = touch('um-item-compatibility');
  addSources(um, 'content/common/um_compat_fixes.lua');
  um.sections.push({
    title: '角色右键技能与手部工具优先级',
    paragraphs: [
      '同时加载永不妥协（正式版或测试版）时，沃尔特的「命令！」、沃尔夫冈跳跃/挥击、沃托姆吠叫、温奇挖洞、维希嘲讽、滑翔翼等角色通用右键技能会降低优先级：手持带右键技能的工具或武器（如滑行手杖、唤星/唤月法杖、克苏鲁之盾、蚁狮法杖以及右键蓄力/范围施法武器）时，优先触发手部工具技能。',
      '沃尔特的「命令！」不再抢占火炉、炼金引擎、箱子等常规建筑的右键交互，也不会在蓄力瞄准期间截断右键操作。',
    ],
  });

  // 5. Touch remaining 2.8.15.1.67 editorial pages & sync sources
  for (const id of [
    'ancient-headdress',
    'frosttooth',
    'omega-set',
    'sweet-dream',
    'winged-backpack',
    'role-wickerbottom',
    'containers',
    'mod-interface',
    'right-click-actions',
    'mannequin-followers',
    'world-shadow-companions',
    'world-shadow-target',
  ]) {
    touch(id);
  }

  addSources(articles.find((a) => a.id === 'winged-backpack'), 'content/init/hover.lua');
  addSources(articles.find((a) => a.id === 'containers'), 'content/easy_role/wickerbottom_easy.lua');
  addSources(articles.find((a) => a.id === 'right-click-actions'), 'content/common/um_compat_fixes.lua');
  addSources(articles.find((a) => a.id === 'mannequin-followers'), 'content/scripts/mannequinfollowercompat2hm.lua');
  addSources(articles.find((a) => a.id === 'world-shadow-companions'), 'content/role/wendy.lua');

  return updated;
}
