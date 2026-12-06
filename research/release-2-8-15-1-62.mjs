// 2.8.15.1.61–2.8.15.1.62: Zenith World .61 optimizations + nightvision character toggle, Frostfang, Omega Helmet & Armor set, Wigfrid honey-jerky inspiration, minotaurhorn cane auto-walk fix, shadow chess summon rollback fix & fuel cookpot light-off fix.
const version = '2.8.15.1.62';

export function refreshRelease162(articles, notes) {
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

  addArticle({
    id: 'frosttooth',
    title: '冰魄鲨牙',
    category: 'items',
    tag: '新增',
    icon: 'frosttooth2hm',
    summary: '击败大霜鲨掉落 1～3 个的被动增益道具。无耐久、不可拆解、可打包、不可燃且最多堆叠 20 个；携带时给予自身 1.2 倍易伤与 1.1 倍增伤，效果唯一不叠加。',
    keywords: '冰魄鲨牙 大霜鲨 易伤 增伤 被动 堆叠',
    source: ['content/common/omega_set.lua', 'content/scripts/omegaset2hm.lua', 'content/scripts/prefabs/frosttooth2hm.lua'],
    configKeys: [],
    sections: [
      { title: '获取与特性', paragraphs: ['击败大霜鲨使其首次进入交易状态时掉落 1～3 个冰魄鲨牙；携带即生效，多颗堆叠不叠加。'] },
    ],
  });

  addArticle({
    id: 'omega-set',
    title: '欧米茄套装',
    category: 'items',
    tag: '新增',
    icon: 'omega_hat2hm',
    summary: '击败大霜鲨掉落蓝图解锁的防具套装，包含欧米茄头盔与欧米茄盔甲。提供 85% 防御、1500 耐久、5 点位面防御与近距目标易伤，代价是自身易伤与五类正向增益大幅衰减；可放入经霜冻核心升级的钓具容器自动修复。',
    keywords: '欧米茄套装 欧米茄头盔 欧米茄盔甲 大霜鲨 蓝图 绝望石头盔 绝望石盔甲 霜冻核心 易伤 衰减 钓具容器',
    source: ['content/common/omega_set.lua', 'content/scripts/omegaset2hm.lua', 'content/scripts/prefabs/omega_hat2hm.lua', 'content/scripts/prefabs/omega_armor2hm.lua'],
    configKeys: [],
    sections: [
      { title: '获取与属性', paragraphs: ['击败大霜鲨随机掉落欧米茄头盔蓝图或欧米茄盔甲蓝图，由绝望石装备与霜冻核心制作。'] },
    ],
  });

  notes.zenith_nightvision_characters = {
    requires: ['zenith_world'],
    paragraphs: [
      '天顶世界专用，影响韦伯、沃特、芜猴、WX-78 与沃托姆。默认「取消夜视」移除这些角色自带的夜视及 WX-78 夜视电路效果（装备与食物提供的夜视照常）；「数值惩罚」保留原有夜视规则，但每分钟额外流失 6.6 理智、普通受击伤害增加 33%、饥饿消耗加快 50%。',
    ],
  };

  const zenith = touch('zenith-world');
  if (!zenith.configKeys.includes('zenith_nightvision_characters')) {
    zenith.configKeys.push('zenith_nightvision_characters');
  }
  const nv = touch('night-vision');
  if (!nv.configKeys.includes('zenith_nightvision_characters')) {
    nv.configKeys.push('zenith_nightvision_characters');
  }

  const frostCore = touch('frost-core');
  const otherUses = frostCore.sections.find((s) => s.title === '其他用途');
  if (otherUses?.list) {
    otherUses.list.push(
      '制作欧米茄头盔：绝望石头盔 ×1、霜冻核心 ×1（需先学习击败大霜鲨掉落的对应蓝图）。',
      '制作欧米茄盔甲：绝望石盔甲 ×1、霜冻核心 ×1（需先学习击败大霜鲨掉落的对应蓝图）。',
      '修复欧米茄套装：经霜冻核心升级过的钓具容器可为放入其中的欧米茄头盔与欧米茄盔甲每秒恢复 1 点耐久。',
    );
  }
  const fcLast = frostCore.sections.at(-1);
  fcLast.links = [...new Set([...(fcLast.links ?? []), 'omega-set', 'frosttooth'])];

  const tackle = touch('tackle-station');
  const tackleExtra = tackle.sections.find((s) => s.title === '附带改动');
  if (tackleExtra?.paragraphs) {
    tackleExtra.paragraphs.push(
      '储物模式下的钓具容器也允许放入欧米茄头盔与欧米茄盔甲；使用霜冻核心升级后，放入其中的欧米茄头盔与欧米茄盔甲会每秒恢复 1 点耐久（随身钓具箱与未升级容器不提供此修复）。',
    );
  }
  const tackleUpgrade = tackle.sections.find((s) => s.title === '容器升级');
  if (tackleUpgrade) {
    tackleUpgrade.links = [...new Set([...(tackleUpgrade.links ?? []), 'omega-set'])];
  }

  for (const id of [
    'boss-frostjaw-combat', 'honey-jerky', 'role-wigfrid',
    'horn-enchant', 'boss-shadow-chess', 'fuel-cooking',
  ]) {
    touch(id);
  }

  return updated;
}
