// 2.8.15.1.85–2.8.15.1.91: Glass Series (Lunar Observatory, Lunar Infuser, Moondust, Glass Repair Fluid,
// Glass Whip, Glass/Rainbow Hammer-Pick, Glass/Rainbow Scythe-Hoe with UM compat, Rainbow Glass Cutter, Rainbow Axe),
// Vortex redraw, Frostazure Set rework (replacing Omega Set), Blessing Feather Pack (renamed Winged Backpack),
// Doom Spear buff/rework, Nirvana Set 90% armor, Wigfrid charged elder spear 76.5 dmg, WX-78 2x circuit hunger,
// Cookpot 30% initial fuel, UM Deerclops 1.5x removal, chess summon cap removal, Hills Protection 0-2 clamp 1.5,
// thermal stone, terrorclaw shadow alignment, antlion wind projectile texture fix, and .85-.90 bugfixes.
const version = '2.8.15.1.91';

const RETIRED_SOURCES = {
  'content/common/omega_set.lua': 'content/common/frostazure_set.lua',
  'content/scripts/omegaset2hm.lua': 'content/scripts/frostazureset2hm.lua',
  'content/scripts/prefabs/omega_hat2hm.lua': 'content/scripts/prefabs/frostazure_hat2hm.lua',
  'content/scripts/prefabs/omega_armor2hm.lua': 'content/scripts/prefabs/frostazure_armor2hm.lua',
};

export function refreshRelease191(articles, notes) {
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

  // Remap retired Omega source paths to Frostazure across all existing articles
  for (const article of articles) {
    if (!article.source?.length) continue;
    article.source = [...new Set(article.source.map((file) => RETIRED_SOURCES[file] ?? file))];
  }

  // Update metadata for renamed sets/items without altering editorial basis ({summary, sections})
  const omega = touch('omega-set');
  omega.title = '冰魄斑蓝套装';
  omega.icon = 'frostazure_hat2hm';
  omega.keywords = `${omega.keywords ?? ''} 冰魄斑蓝套装 冰魄斑蓝头盔 冰魄斑蓝盔甲 苍霜套 冰魄鲨心 frostazure_hat2hm frostazure_armor2hm`.trim();
  addSources(omega, 'content/common/frostazure_set.lua', 'content/scripts/frostazureset2hm.lua', 'content/scripts/prefabs/frostazure_hat2hm.lua', 'content/scripts/prefabs/frostazure_armor2hm.lua');

  const winged = touch('winged-backpack');
  winged.title = '庇佑羽包';
  winged.keywords = `${winged.keywords ?? ''} 庇佑羽包 邪天翁的庇佑 鱼类永鲜 免疫冰面滑倒 winged_backpack2hm`.trim();
  addSources(winged, 'content/common/winged_backpack.lua', 'content/scripts/prefabs/winged_backpack2hm.lua', 'content/scripts/bootlegnonslip2hm.lua');

  // New comprehensive article: Glass Series
  addArticle({
    id: 'glass-series',
    title: '观月仪与玻璃系列',
    category: 'items',
    tag: '新增',
    icon: 'lunar_observatory2hm',
    summary: '以观月仪为专属制作站、注能底座为升级核心的玻璃与虹能系列装备（专属美术 @萌星）。包含月尘、玻璃修复液、玻璃鞭、玻璃／虹能锤镐、玻璃／虹能镰锄、虹能刀与虹能斧；虹能制品落地悬浮并在攻击、振波与跳劈时附带月光玻璃碎裂音效特效。',
    keywords: '观月仪 注能底座 月尘 玻璃修复液 玻璃鞭 玻璃锤镐 虹能锤镐 玻璃镰锄 虹能镰锄 虹能刀 虹能斧 玻璃系列 虹能玻璃 lunar_observatory2hm lunar_infuser2hm lunar_infuser2hm_item moondust2hm glass_repair_fluid2hm glass_whip2hm glass_hammerpick2hm rainbow_hammerpick2hm glass_scythehoe2hm rainbow_scythehoe2hm rainbow_glasscutter2hm rainbow_moonglassaxe2hm',
    source: [
      'content/common/lunar_observatory.lua',
      'content/scripts/lunarobservatory2hm.lua',
      'content/scripts/prefabs/lunar_observatory2hm.lua',
      'content/scripts/prefabs/lunar_infuser2hm.lua',
      'content/scripts/prefabs/moondust2hm.lua',
      'content/scripts/prefabs/glass_repair_fluid2hm.lua',
      'content/scripts/prefabs/glass_whip2hm.lua',
      'content/scripts/prefabs/glass_hammerpick2hm.lua',
      'content/scripts/prefabs/rainbow_hammerpick2hm.lua',
      'content/scripts/prefabs/glass_scythehoe2hm.lua',
      'content/scripts/prefabs/rainbow_scythehoe2hm.lua',
      'content/scripts/prefabs/rainbow_glasscutter2hm.lua',
      'content/scripts/prefabs/rainbow_moonglassaxe2hm.lua',
    ],
    configKeys: [],
    sections: [
      {
        title: '制作站与注能升级',
        paragraphs: [
          '观月仪在天体科技解锁建造，顶部月球会缓慢自转，作为玻璃系列配方与修复液的专属制作站；靠近观月仪即可制作玻璃刀、月光玻璃斧、玻璃鞭、玻璃锤镐、玻璃镰锄、月尘、玻璃修复液与注能底座。',
          '在观月仪周围 3 格（12 距离）内摆放 4 座注能底座后，可将玻璃锤镐、玻璃镰锄、玻璃刀或月光玻璃斧放上去进行 8 秒注能，升级为对应的虹能玻璃制品。',
        ],
        table: {
          headers: ['建筑／材料', '制作站', '配方与产出'],
          rows: [
            ['观月仪', '天体科技', '岩石 ×10、月亮碎片 ×4、月岩 ×6（×1，尺寸接近炼金引擎）'],
            ['注能底座', '观月仪', '月岩 ×2、彩虹宝石 ×1（一次 ×4，不可拆解）'],
            ['月尘', '观月仪', '干月树花 ×1、灰烬 ×1（一次 ×6）'],
            ['玻璃修复液', '观月仪', '空玻璃瓶 ×4、注能月亮碎片 ×1、月尘 ×1（一次 ×4）'],
          ],
        },
      },
      {
        title: '玻璃修复液',
        paragraphs: [
          '玻璃修复液可修复未注能的玻璃刀、月光玻璃斧、玻璃鞭、玻璃锤镐、玻璃镰锄以及全部虹能玻璃制品（不可修复注能玻璃刀），使用后会返还 1 个空玻璃瓶。',
        ],
        table: {
          headers: ['目标类型', '单瓶修复比例', '返还物品'],
          rows: [
            ['普通玻璃制品', '95% 最大耐久', '空玻璃瓶 ×1'],
            ['虹能玻璃制品', '45% 最大耐久', '空玻璃瓶 ×1'],
          ],
        },
      },
      {
        title: '普通玻璃制品',
        table: {
          headers: ['物品', '配方（观月仪）', '耐久／伤害／特性'],
          rows: [
            ['玻璃鞭', '月亮碎片 ×5、绳子 ×1、月岩 ×2', '75 次耐久；攻击距离 1.8；68 伤害（对暗影阵营 +10%）；每次攻击耗 1 耐久'],
            ['玻璃锤镐', '月亮碎片 ×10、树枝 ×8', '150 次耐久；34 伤害（对暗影阵营 +10%）；镐与锤双用，攻击／锤击／凿击每次耗 1 耐久'],
            ['玻璃镰锄', '月亮碎片 ×10、树枝 ×8', '150 次耐久；34 伤害（对暗影阵营 +10%）；右键收割作物／耕地锄地，攻击／收割／锄地每次耗 1 耐久；已补齐原版镰刀接口兼容永不妥协'],
          ],
        },
      },
      {
        title: '虹能玻璃制品（注能底座升级）',
        paragraphs: [
          '所有虹能玻璃制品落地时会悬浮在地面阴影上方，统一拥有 150 次耐久与对暗影阵营 +15% 伤害，每次攻击／工作／跳劈只消耗 1 点耐久，并在攻击、振波或跳劈时附带月光玻璃碎裂音效与特效（收割与锄地不触发）。',
        ],
        table: {
          headers: ['物品', '升级前置', '属性与特殊机制'],
          rows: [
            ['虹能锤镐', '玻璃锤镐', '51 伤害（对暗影 +15%）；采矿／锤击效率额外 +50%，每次工作附带小范围同步振波'],
            ['虹能镰锄', '玻璃镰锄', '51 伤害（对暗影 +15%）；右键收割范围 ×2，耕地时可进行 3×3 挖坑（不额外多扣耐久）；兼容永不妥协右键收割'],
            ['虹能刀', '玻璃刀', '86 伤害（对暗影 +15%）；左键常规攻击，右键最远 3 格地皮可越障、可被打断的 AoE 跳劈（固定伤害不受倍率影响，期间 25% 免伤）'],
            ['虹能斧', '月光玻璃斧', '51 伤害（对暗影 +15%）；砍伐效率额外 +50%，每次砍伐附带小范围同步振波'],
          ],
        },
      },
      {
        title: '虹能刀右键跳劈惩罚',
        paragraphs: [
          '每次跳劈后的 5 秒内再次使用跳劈会叠加惩罚，超过 5 秒重置，最多叠加 4 档：',
        ],
        table: {
          headers: ['档位', '固定 AoE 伤害', '饥饿消耗', '理智消耗'],
          rows: [
            ['第 1 次（重置后）', '250', '3', '1'],
            ['第 2 次（5 秒内）', '180', '6', '2'],
            ['第 3 次（5 秒内）', '110', '9', '3'],
            ['第 4 次及以后（5 秒内）', '40', '12', '4'],
          ],
        },
        links: ['infused-glass-cutter', 'equipment-repair', 'tempered-prefab-codes'],
      },
    ],
  });

  // Touch and attach updated source files for all articles impacted by 2.8.15.1.85–1.91
  addSources(touch('frosttooth'), 'content/common/frostazure_set.lua', 'content/scripts/frostazureset2hm.lua');
  addSources(touch('doom-spear'), 'content/scripts/prefabs/doom_spear2hm.lua', 'content/common/tempering_gear.lua', 'content/scripts/temperinggear2hm.lua');
  addSources(touch('nirvana-set'), 'content/common/nirvana_set.lua', 'content/scripts/nirvanaset2hm.lua', 'content/scripts/prefabs/nirvana_hat2hm.lua', 'content/scripts/prefabs/nirvana_armor2hm.lua');
  addSources(touch('vortex-sword'), 'content/scripts/prefabs/sword_vortex2hm.lua', 'content/anim/sword_vortex_art2hm.zip');
  addSources(touch('role-wigfrid'), 'content/easy_role/wigfrid_easy.lua');
  addSources(touch('role-wx78'), 'content/scripts/wx78draft2hm.lua');
  addSources(touch('role-wilson'), 'content/easy_role/rightaction.lua');
  addSources(touch('role-wormwood'), 'content/easy_role/wormwood_easy.lua');
  addSources(touch('role-wickerbottom'), 'content/common/patch.lua');
  addSources(touch('fuel-cooking'), 'content/food/cooking.lua');
  addSources(touch('boss-shadow-chess'), 'content/common/hardmode.lua');
  addSources(touch('creature-elites'), 'content/common/hardmode.lua');
  addSources(touch('creature-terrorclaw'), 'content/scripts/prefabs/oceanshadowcreature2hm.lua');
  addSources(touch('boss-deerclops'), 'content/common/um_compat_fixes.lua');
  addSources(touch('boss-antlion'), 'content/epic/antlion.lua', 'content/scripts/prefabs/antlion_sandfx2hm.lua');
  addSources(touch('boss-frostjaw-combat'), 'content/common/frostazure_set.lua', 'content/epic/sharkboi.lua');
  addSources(touch('um-performance-compatibility'), 'content/common/um_compat_fixes.lua');
  addSources(touch('tempered-prefab-codes'), 'content/scripts/prefabs2hm.lua');
  addSources(touch('about'), 'content/modinfo.lua');
  addSources(touch('getting-started'), 'content/modinfo.lua');
  addSources(touch('configuration'), 'content/modinfo.lua');

  return updated;
}
