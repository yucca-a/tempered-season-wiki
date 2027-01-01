// 2.8.15.1.68–2.8.15.1.75: Tempering Shrine & Year of Tempering event, Bramble Saddle, Crashlands Fish easter-egg weapons,
// Doom Spear & Omega Set reworks, Nightmare Werepig Wild Bite rework (0.5s delay + knockback immunity),
// independent Riding Terrain switch, WX-78 Speed Circuit ramming revert to default-on, default difficulty adjustments
// (combat/epic_armor_5/epic_ruin/wall_destroy/norunattack default off, random seeds weed chance 50%),
// Frost Shrine audio rework, Zenith World Minotaur loot scope fix, UM Beta pyrite ceiling crash fix,
// and Walter/childishness slingshot range fix.
const version = '2.8.15.1.76';

export function refreshRelease175(articles, notes) {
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

  // 1. New articles: Tempering Shrine, Bramble Saddle, Crashlands Fish
  addArticle({
    id: 'tempering-shrine',
    title: '淬炼神龛',
    category: 'buildings',
    tag: '新增',
    icon: 'tempering_shrine2hm',
    summary: '随「淬炼之年」活动登场的专属制作站建筑。全员零科技可制作，支持供奉噩梦燃料与纯粹恐惧；供奉纯粹恐惧时，世界内低理智玩家不再生成寄生暗影。',
    keywords: '淬炼神龛 为爽-淬炼神龛 淬炼之年 活动 供奉 噩梦燃料 纯粹恐惧 寄生暗影 制作站 蜂王雕像草图 荆棘鞍',
    source: [
      'content/common/tempering_shrine.lua',
      'content/scripts/temperingshrine2hm.lua',
      'content/scripts/prefabs/tempering_shrine2hm.lua',
      'content/monster/shadowleech.lua',
      'content/modworldgenmain.lua',
    ],
    configKeys: [],
    sections: [
      {
        title: '淬炼之年与制作配方',
        paragraphs: [
          '创建世界启用淬炼之季时，世界规则「活动」中会自动新增「淬炼之年」并默认设为「总是」。',
          '「为爽-淬炼神龛」无需科技即可由任意角色制作，配方为：金块 ×3、木板 ×2、绳子 ×1。',
        ],
      },
      {
        title: '两种供奉方式',
        table: {
          headers: ['供奉材料', '生效功能'],
          rows: [
            ['噩梦燃料', '激活神龛，解锁基础淬炼神龛专属制作站功能（例如提交蜂王雕像草图后制作荆棘鞍）。'],
            ['纯粹恐惧', '包含噩梦燃料的全部功能，并额外使当前世界内低理智玩家不再生成寄生暗影。'],
          ],
        },
        links: ['bramble-saddle', 'world-shadow'],
      },
    ],
  });

  addArticle({
    id: 'bramble-saddle',
    title: '荆棘鞍',
    category: 'items',
    tag: '新增',
    icon: 'saddle_bramble2hm',
    summary: '在已供奉的淬炼神龛处提交蜂王雕像草图后解锁制作的战鞍。提供 +40% 移速与 +8 伤害，受伤触发 22.5 点范围反伤（1 秒冷却），支持战斗中直接骑乘并视同穿戴荆棘外壳。',
    keywords: '荆棘鞍 鞍具 骑牛 皮弗娄牛 淬炼神龛 蜂王雕像草图 反伤 荆棘外壳 蜂刺 活木 战争鞍具 格罗姆翅膀',
    source: [
      'content/common/saddle_bramble.lua',
      'content/scripts/saddlebramble2hm.lua',
      'content/scripts/prefabs/saddle_bramble2hm.lua',
    ],
    configKeys: [],
    sections: [
      {
        title: '解锁与配方',
        paragraphs: [
          '向已供奉的淬炼神龛提交「蜂王雕像草图」后，靠近淬炼神龛即可解锁制作。',
          '配方：蜂刺 ×4、活木 ×2、战争鞍具 ×1、格罗姆翅膀 ×1。',
        ],
      },
      {
        title: '骑乘属性与效果',
        table: {
          headers: ['项目', '效果'],
          rows: [
            ['移速加成', '+40% 移速'],
            ['伤害加成', '+8 骑乘攻击伤害'],
            ['荆棘反伤', '骑乘受击时触发 22.5 点范围反伤（冷却 1 秒）'],
            ['战斗上鞍', '处于战斗状态中可直接骑乘'],
            ['荆棘防护', '骑乘期间视同穿戴荆棘外壳，采集仙人掌与尖刺灌木不受伤'],
          ],
        },
        links: ['tempering-shrine', 'creature-beefalo-bonding', 'riding-danger'],
      },
    ],
  });

  addArticle({
    id: 'crashlands-fish',
    title: '崩溃大陆战鱼',
    category: 'items',
    tag: '新增',
    icon: 'megagong',
    summary: '以彩蛋形式接入的四把崩溃大陆战鱼武器（神兵鱼、爆鲸鱼、紫剑鱼、摇摆鱼）及神兵鱼鱼饵，均为无限耐久武器，目前暂未开放常规获取途径。',
    keywords: '神兵鱼 爆鲸鱼 紫剑鱼 摇摆鱼 神兵鱼鱼饵 megagong bonkagong jackagong wobblygong 崩溃大陆 彩蛋 战鱼 格挡 流血 眩晕 混乱',
    source: [
      'content/common/crashlands_fish.lua',
      'content/scripts/crashlandsfish2hm.lua',
      'content/scripts/parryweapon2hm.lua',
      'content/scripts/prefabs/crashlands_fish2hm.lua',
    ],
    configKeys: [],
    sections: [
      {
        title: '接入说明',
        paragraphs: [
          '四把战鱼与神兵鱼鱼饵（megagong_lure）目前以彩蛋武器形式先行接入资源、音效、特效与全角色检视台词，尚未开放常规游戏内获取途径。',
        ],
      },
      {
        title: '四把战鱼属性总览',
        table: {
          headers: ['武器', '代码', '基础属性', '特殊效果'],
          rows: [
            ['神兵鱼', 'megagong', '75 普通 + 50 位面伤害，1.8 攻击距离，无限耐久', '复用铥矿棒格挡机制（独立 5 秒冷却，不影响铥矿棒），格挡近战时 66% 概率反伤攻击者 50% 伤害；每次攻击 50% 概率附加流血（每秒 -3 生命，持续 10 秒）。'],
            ['爆鲸鱼', 'bonkagong', '51 伤害，无限耐久', '命中 33% 概率眩晕目标 1.5 秒（对巨兽 13% 概率眩晕 0.5 秒），头顶显示眩晕漩涡特效。'],
            ['紫剑鱼', 'jackagong', '59.5 伤害，无限耐久', '命中 50% 概率附加流血（每秒 -2 生命，持续 10 秒）。'],
            ['摇摆鱼', 'wobblygong', '51 伤害，无限耐久', '命中 50% 概率令非巨兽目标 AI 混乱 3 秒，头顶显示混沌特效。'],
          ],
        },
        links: ['thulecite-club', 'tempered-prefab-codes'],
      },
    ],
  });

  // 2. New config note: riding_terrain
  notes.riding_terrain = {
    requires: ['enable hard mode', 'role_nerf'],
    paragraphs: [
      '控制骑乘时是否会在冰面滑倒、是否会受到蚁狮或地震陷坑减速（原分别绑定在大霜鲨加强与蚁狮加强中）。默认开启全部两项，可单独切换为「仅冰面滑倒」「仅地陷减速」或「禁用」。',
    ],
  };

  // 3. Updated Nightmare Werepig note
  notes.nightmare_werepig = {
    requires: [],
    paragraphs: [
      '默认开启，独立加载。锤地砸出与熊獾伤害相同的坑列，每坑落下 6～7 块巨石（每块 50 点空袭伤害）；飞扑预判 0.2 秒、最多偏转 60 度；低于 90% 血飞扑后闪移至 12 距离再扑；交战每 20 秒从 20 距离出现飞扑影子（2 倍速、3 倍时长），低于 50% 血常规飞扑影子扑完接锤地。',
      '每次进入虚弱释放持续 5 秒、半径约 4 格的减速黑雾；低于 75% 血虚弱 2 秒后放出追踪自爆融合暗影，在 40 距离生成 5 秒黑烟并每 0.5 秒放出小猪影子飞扑（低于 25% 血在相对两侧生成两片黑烟）。小影子为半体型、5 倍速、6 倍时长、每 10 帧追转 3 度，命中造成 100 伤害并击飞。',
      '被本体或猪影子命中 0.5 秒后获得 10 秒「野性噬咬」：受伤 +25%、伤害 +25% 并免疫击飞；同时穿戴绝望石头盔与绝望石盔甲时野性噬咬持续生效（1.25 倍伤害）。',
    ],
  };

  // 4. Doom Spear rework
  const doom = touch('doom-spear');
  doom.summary = '击败梦魇疯猪必掉蓝图解锁的暗影武器（暗影等级同绝望护甲）。基础伤害 68、250 次耐久，手持 +10% 移速、理智 -9.9/分钟，免疫除梦魇尖喙外的缴械；右键消耗 1% 耐久冲刺 1.5 格地皮（3 秒冷却，1.5 倍基础伤害且可吃倍率）。';
  doom.keywords = '厄运 武器 梦魇疯猪 蓝图 绝望石 告密的心 长矛 加速 防缴械 冲刺 暗影武器 修复';
  addSources(doom, 'content/monster/common.lua');
  doom.sections = [
    {
      title: '获取与属性',
      paragraphs: [
        '击败梦魇疯猪必掉 1 张蓝图（每只仅一次，分身不掉）。配方：绝望石 ×2、告密的心 ×1、长矛 ×1；可拆解（不返还告密的心）、可打包、不可燃。',
        '视为暗影武器（暗影等级同绝望护甲）；基础伤害 68、250 次耐久、手持 +10% 移速、理智光环 -9.9/分钟，免疫除梦魇尖喙外的缴械。噩梦燃料回复 18 点耐久，绝望石回复 52 点耐久。右键消耗 1% 耐久冲刺 1.5 格地皮（3 秒冷却，造成基础伤害 ×1.5 并受其他倍率影响，可穿过实体，无无敌霸体可被打断）。',
      ],
    },
  ];

  // 5. Omega Set & Frosttooth rework
  const omega = touch('omega-set');
  omega.summary = '击败大霜鲨掉落蓝图解锁的暗影近战防具套装。头盔 80% 防御 825 耐久、盔甲 85% 防御 1250 耐久（各 5 位面防御、抗大霜鲨额外减伤），单件正向效果仅生效 50%，套装提至 75% 并附带 4 秒前置的 50 血反伤寒霜护盾；放入寒霜核升级钓具容器每秒回 2 点耐久。';
  omega.keywords = '欧米茄头盔 欧米茄盔甲 欧米茄套装 大霜鲨 蓝图 绝望石头盔 绝望石盔甲 霜冻核心 暗影装备 寒霜护盾 反伤 抗击退 免疫冻结 钓具容器';
  omega.sections = [
    {
      title: '获取、属性与套装奖励',
      paragraphs: [
        '击败大霜鲨掉落蓝图解锁原型：欧米茄头盔（绝望石头盔 ×1 + 霜冻核心 ×1）80% 防御、825 耐久、5 位面防御、20% 防雨、大霜鲨伤害额外减免 10%；欧米茄盔甲（绝望石盔甲 ×1 + 霜冻核心 ×1）85% 防御、1250 耐久、5 位面防御、大霜鲨伤害额外减免 10%、抗击退、免疫冻结。两件均视为暗影装备（暗影等级同绝望护甲），已移除与冰魄鲨牙的联动。',
        '单件提供自身 1.2 倍易伤、近距（≤2.5 格）攻击自身 1.2 倍增伤 3 秒，五类正向效果（加速、增伤、物品/食物/灵魂治疗）生效 50%；套装改为五类效果生效 75%、大霜鲨伤害额外减免 25%、自身 1.3 倍易伤、近距攻击自身 1.3 倍增伤 + 目标 1.15 倍易伤 4 秒，穿戴 4 秒后生成 50 血寒霜护盾（仅吃欧米茄最高减伤、66% 反伤、期间骑牛免击飞/击退/控制击落，破裂后 40 秒冷却）。放入霜冻核心升级过的钓具容器每秒恢复 2 点耐久（0 耐久消失）。',
      ],
    },
  ];

  const frosttooth = touch('frosttooth');
  frosttooth.summary = '击败大霜鲨掉落 1～3 个的被动增益道具。无耐久、不可拆解、可打包、不可燃，随身携带即获得自身 1.2 倍易伤与 1.1 倍增伤（效果唯一不叠加）。';

  // 6. Riding terrain & Bosses
  const riding = touch('riding-danger');
  addKeys(riding, 'riding_terrain');
  addSources(riding, 'content/role/riding_terrain.lua');
  riding.summary = '包含骑乘挨打扣饥饿、骑牛连续冲刺疲劳，以及独立开关「骑乘地形」（冰面打滑与地陷减速）。';
  riding.sections.push({
    title: '骑乘地形（独立开关）',
    paragraphs: [
      '「骑乘地形」位于困难模式 → 角色改动下，默认开启「冰面滑倒+地陷减速」，可单独选择「仅冰面滑倒」「仅地陷减速」或「禁用」，不再绑定于大霜鲨加强或蚁狮加强。',
    ],
  });

  const sharkboi = touch('boss-frostjaw-combat');
  addKeys(sharkboi, 'riding_terrain');
  addSources(sharkboi, 'content/role/riding_terrain.lua');

  const antlion = touch('boss-antlion');
  addKeys(antlion, 'riding_terrain');
  addSources(antlion, 'content/role/riding_terrain.lua');

  // 7. Pigman / Nightmare Werepig
  const pigman = touch('creature-pigman');
  addSources(
    pigman,
    'content/epic/nightmare_werepig.lua',
    'content/scripts/prefabs/nightmare_werepig_pounce_shadow2hm.lua',
    'content/scripts/prefabs/wild_bite_buff2hm.lua',
  );

  // 8. WX-78 Speed Circuit ram revert
  const wx78 = touch('role-wx78');
  addSources(wx78, 'content/scripts/wx78draftmotion2hm.lua', 'content/scripts/wx78draftcircuits2hm.lua', 'content/scripts/wx78draftfusion2hm.lua');

  // 9. Default difficulty config adjustments
  for (const id of [
    'configuration',
    'combat',
    'armor',
    'mechanic-epic-ruin',
    'creature-walls',
    'creature-combat-calm',
    'attack-interval',
    'random-seeds',
  ]) {
    touch(id);
  }

  // 10. Fixes: Zenith World Minotaur loot scope, Frost Shrine audio, UM Beta pyrite ceiling, Walter/childishness slingshot
  const zenith = touch('zenith-world');
  addSources(zenith, 'content/common/zenith_world.lua');

  const frostShrine = touch('frost-shrine');
  addSources(frostShrine, 'content/scripts/prefabs/frostshrine2hm.lua');

  const um = touch('um-item-compatibility');
  addSources(um, 'content/common/um_compat_fixes.lua');
  um.sections.push({
    title: '永不妥协测试版黄铁矿落石修复',
    paragraphs: [
      '同时加载永不妥协测试版时，对洞穴黄铁矿顶板（um_pyrite_ceiling）的落石回调补充实体有效性检查，避免落石命中瞬间失效目标触发崩溃。',
    ],
  });

  const walter = touch('role-walter');
  addSources(walter, 'content/role/walter.lua');

  return updated;
}
