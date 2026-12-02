// 2.8.15.1.27–2.8.15.1.45: new articles, configuration notes and bindings read from local source.
const version = '2.8.15.1.45';

export function refreshRelease145(articles, notes) {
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
    id: 'bearger-plush',
    title: '熊獾玩偶与伯尼皮肤',
    category: 'items',
    tag: '新增',
    summary: '熊獾必掉蓝图的毛绒玩偶，随身携带减缓疯狂光环并加速睡眠恢复，同时附带免费熊獾伯尼皮肤。',
    keywords: '熊獾玩偶 熊皮伯尼 玩偶 毛绒玩具 睡眠 疯狂光环',
    source: ['content/common/plush_toys.lua', 'content/scripts/prefabs/bearger_plush2hm.lua'],
    configKeys: [],
    sections: [
      { title: '获取与制作', paragraphs: ['击败熊獾必掉熊獾玩偶蓝图。'] },
    ],
  });

  addArticle({
    id: 'freeze-dried-food',
    title: '冻干',
    category: 'food',
    tag: '新增',
    summary: '在寒霜之祠 5 格冻干容器中用蓝宝石额度制作，永不腐败且可恢复 3% 生命上限惩罚。',
    keywords: '冻干 寒霜之祠 蓝宝石 血量上限 永不腐败',
    source: ['content/scripts/prefabs/freezedried2hm.lua', 'content/scripts/frostshrine_freezedry2hm.lua', 'content/common/frostshrine_freezedry.lua'],
    configKeys: ['meatrack_dry'],
    sections: [
      { title: '制作方式', paragraphs: ['右键打开寒霜之祠的 5 格容器制作冻干。'] },
    ],
  });

  addArticle({
    id: 'dried-veggie-porridge',
    title: '菜干杂烩粥',
    category: 'food',
    tag: '新增',
    summary: '用三份蔬菜干或冻干在烹饪锅熬制，食用后 10 秒内恢复 10% 生命上限惩罚。',
    keywords: '菜干杂烩粥 菜干 冻干 料理 生命上限',
    source: ['content/scripts/foodsdata2hm.lua'],
    configKeys: ['meatrack_dry'],
    sections: [
      { title: '配方与效果', paragraphs: ['需要 3 份菜干或冻干加 1 份常规填充物。'] },
    ],
  });

  notes['Valkyrie thunder sprints without shaking'] = {
    requires: ['enable easy mode', 'role_easy', 'wigfrid_easy'],
    paragraphs: ['提供关闭、去前摇、去后摇、去前后摇等档位，按房间配置减少奔雷矛冲刺的动作硬直。'],
  };
  touch('role-wigfrid');

  notes['Walter Use Wixie Slingshot'] = {
    requires: [],
    paragraphs: ['默认关闭，启用能力勋章时自动开启。开启后沃尔特与薇希可按所持弹弓互通路线，改装弹弓仍仅限沃尔特使用。'],
  };
  touch('role-walter');
  touch('role-wixie');

  notes['Enlightened Crown Benefit From Spore'] = {
    requires: ['enable easy mode'],
    paragraphs: ['启迪之冠放入红/绿/蓝孢子与天体宝珠提供保暖、隔热、防水、绝缘与温控；填满全部格子（默认 5 颗天体宝珠）获得 95% 无限耐久护甲与 8 格光照。持有时检查启迪之冠可手动开关大视野。'],
  };
  touch('enlightened-crown');

  for (const id of [
    'dried-vegetables', 'frost-shrine', 'role-wormwood', 'role-wickerbottom',
    'knobbly-tree', 'turf-raiser-helm', 'eyebrella', 'boss-celestial-champion',
    'world-seasons', 'creature-beefalo-bonding', 'deeply-buried-compatibility',
    'mod-interface', 'role-willow', 'fuel-cooking',
  ]) {
    touch(id);
  }

  return updated;
}
