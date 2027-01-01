// 2.8.15.1.48–2.8.15.1.52: new foods, leafy meat drying, WX-78 backup rework & art/fix updates.
const version = '2.8.15.1.52';

export function refreshRelease152(articles, notes) {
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
    id: 'leafy-meat-dried',
    title: '大叶肉干与小叶肉',
    category: 'food',
    tag: '新增',
    summary: '大叶肉可直接上晾肉架晾干，炼金引擎支持大叶肉与小叶肉互换，小叶肉可烤熟或晾干。',
    keywords: '大叶肉干 小叶肉 熟小叶肉 小叶肉干 晾肉架 叶肉',
    source: ['content/scripts/prefabs/leafymeat2hm.lua', 'content/common/food_util.lua', 'content/easy_other/easy_structures.lua'],
    configKeys: ['Alchemy Engine Redeem Gold Nugget'],
    sections: [
      { title: '获取与晾晒', paragraphs: ['大叶肉可直接挂上晾肉架晾干为大叶肉干。'] },
    ],
  });

  addArticle({
    id: 'honey-jerky',
    title: '蜜渍肉干',
    category: 'food',
    tag: '新增',
    summary: '全角色可做、可调味的好东西类料理，10 秒内恢复 20% 最大饱食度上限惩罚。',
    keywords: '蜜渍肉干 饱食度上限 饱食上限惩罚 大叶肉干 小叶肉干 蜂蜜 料理',
    source: ['content/scripts/foodsdata2hm.lua', 'content/common/food_util.lua'],
    configKeys: [],
    sections: [
      { title: '配方与效果', paragraphs: ['需要大叶肉干或小叶肉干加蜂蜜与肉类填充物。'] },
    ],
  });

  addArticle({
    id: 'dried-veggie-meat-pie',
    title: '梅干菜肉馅饼',
    category: 'food',
    tag: '新增',
    summary: '用任意菜干与肉类在烹饪锅制作的肉类料理，回复 55 饱食、25 生命与 3 理智。',
    keywords: '梅干菜肉馅饼 菜干 肉馅饼 料理',
    source: ['content/scripts/foodsdata2hm.lua', 'content/common/food_util.lua'],
    configKeys: ['meatrack_dry'],
    sections: [
      { title: '配方与属性', paragraphs: ['需要 2 份任意菜干与至少 0.5 肉度。'] },
    ],
  });

  for (const id of [
    'role-wx78', 'frost-shrine', 'vortex-sword', 'dried-vegetables',
    'alchemy-engine', 'creature-beefalo-bonding', 'bearger-plush',
    'freeze-dried-food', 'dried-veggie-porridge', 'winona-electrical-upgrades',
  ]) {
    touch(id);
  }

  return updated;
}
