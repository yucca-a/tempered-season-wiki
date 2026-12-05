// 2.8.15.1.54–2.8.15.1.60: winged backpack, fried yogurt & fruit bowl, eyeturret/night-vision/WX-78/knobbly-tree/plush/horn/willow updates & Zenith World configs.
const version = '2.8.15.1.60';

export function refreshRelease160(articles, notes) {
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
    id: 'zenith-world',
    title: '天顶世界',
    category: 'world',
    tag: '新增',
    summary: '独立难度模式，默认关闭。新建带洞穴的世界时重构洞穴路线，选角后从洞穴出生区的绚丽之门旁开局，并支持地表洋流海浪。',
    keywords: '天顶世界 洞穴开局 绚丽之门 洋流海浪 独立难度',
    source: ['content/modinfo.lua', 'content/common/zenith_world.lua', 'content/common/zenith_ocean_waves.lua', 'content/scripts/zenith_worldgen.lua'],
    configKeys: ['zenith_world', 'zenith_ocean_waves'],
    sections: [
      { title: '模式与配置', paragraphs: ['开启天顶世界总开关后，新建带洞穴的世界会生成专属洞穴路线并从洞穴出生区开局。'] },
    ],
  });

  addArticle({
    id: 'winged-backpack',
    title: '飞翼背包',
    category: 'items',
    tag: '新增',
    icon: 'winged_backpack2hm',
    summary: '击败邪天翁必掉蓝图制作的 12 格全能背包，提供 80% 防水、防电、100 保暖与 100 隔热，不可燃、不可拆解且落水不沉。',
    keywords: '飞翼背包 邪天翁 蓝图 背包 防水 防电 保暖 隔热 坎普斯背包',
    source: ['content/common/winged_backpack.lua', 'content/scripts/prefabs/winged_backpack2hm.lua'],
    configKeys: [],
    sections: [
      { title: '获取与属性', paragraphs: ['击败邪天翁必定掉落飞翼背包蓝图，拥有 12 格空间、80% 防水、防电以及 100 保暖与 100 隔热。'] },
    ],
  });

  addArticle({
    id: 'fried-yogurt',
    title: '炒酸奶',
    category: 'food',
    tag: '新增',
    icon: 'friedyogurt2hm',
    summary: '全角色可做、可调味的好东西类料理，需要乳制品、蜂蜜、冰块与干月树花瓣，回复 80 理智、12.5 饱食与 8 生命。',
    keywords: '炒酸奶 好东西 料理 乳制品 月树花干 蜂蜜 冰 理智',
    source: ['content/scripts/foodsdata2hm.lua'],
    configKeys: [],
    sections: [
      { title: '配方与属性', paragraphs: ['乳制品 ×1 + 蜂蜜 ×1 + 冰 ×1 + 干月树花瓣 ×1，保质期 5 天，烹饪耗时 25 秒。'] },
    ],
  });

  addArticle({
    id: 'fruit-bowl',
    title: '水果捞',
    category: 'food',
    tag: '新增',
    icon: 'fruitbowl2hm',
    summary: '全角色可做、可调味的好东西类料理，需要乳制品、蜂蜜、冰块与冻干，回复 35 生命、30 饱食与 20 理智。',
    keywords: '水果捞 好东西 料理 乳制品 冻干 蜂蜜 冰 生命',
    source: ['content/scripts/foodsdata2hm.lua'],
    configKeys: [],
    sections: [
      { title: '配方与属性', paragraphs: ['乳制品 ×1 + 蜂蜜 ×1 + 冰 ×1 + 冻干 ×1，保质期 4 天，烹饪耗时 25 秒。'] },
    ],
  });

  notes.eyeturret = {
    requires: ['enable easy mode'],
    paragraphs: [
      '友方眼球炮塔配方增加 2 个电羊角，生命 2000、每秒恢复 50、双护盾持续 10 秒。基础攻击为 150 电击伤害，额外连锁最多 4 个目标（每跳递减 20%），帝王蟹蟹钳吃 0.33 倍炮塔限伤。',
      '受到巨兽攻击时立即闭眼休眠 8 分钟，休眠期间免疫一切伤害并跨存档保留倒计时；1 个龙鳞皮升级隔离火焰，1 个蘑菇皮免疫孢子云；生命耗尽后休养 5 天满血恢复，解构法杖返还升级材料。',
    ],
  };
  notes['Monster Night Vision'] = {
    requires: [],
    paragraphs: [
      '更名为「非人角色夜视（独立开关）」。默认「启用」为韦伯、沃特、芜猴、沃托姆及其他带怪物标签的角色提供全屏春季夜视（排除沃拓克斯）；选择「全部开启」后，沃拓克斯也会获得全屏春季夜视。',
    ],
  };
  notes.zenith_world = {
    requires: [],
    paragraphs: [
      '独立难度「天顶世界」总开关，默认关闭。新建带洞穴的世界时重构洞穴路线并从洞穴出生区的绚丽之门旁开局，与其他设置冲突时优先采用天顶世界。',
    ],
  };
  notes.zenith_ocean_waves = {
    requires: ['zenith_world'],
    paragraphs: [
      '控制天顶世界地表是否生成洋流海浪，默认开启。',
    ],
  };

  for (const id of [
    'eyeturret', 'night-vision', 'role-wx78', 'bearger-plush',
    'horn-enchant', 'knobbly-tree', 'containers', 'dried-vegetables', 'role-willow',
  ]) {
    touch(id);
  }

  return updated;
}
