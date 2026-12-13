// 2.8.15.1.82: Shadow Wixie boss_health weak-state (claustrophobia) duration scaling in health mode,
// ServerCreationScreen parasite overlay synced with 5.25s nightmare_full sound fade-out,
// and UM Beta v6.1.0+ umripples_replica client blank-scale crash fix.
const version = '2.8.15.1.82';

export function refreshRelease182(articles, notes) {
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

  // 1. Shadow Wixie boss_health compatibility: scale claustrophobia weak duration with boss_health in health mode
  notes['boss_health_wixie'] = {
    requires: ['enable hard mode', 'extra_change', 'boss_health'],
    paragraphs: [
      '只在“BOSS血量”大于 1 倍且启用永不妥协时有意义，决定永不妥协的暗影薇希怎样套用这个倍率。“限伤兼容”（默认）：血量、每轮撤退门槛（原本 500 点）与本体虚弱时长（原本 5 秒）一起乘倍率，打满单轮撤退门槛后仍立即退场。“倍率兼容”：血量、500 点撤退门槛与 5 秒虚弱时长不变，改为把它的攻击伤害乘倍率。两档都会按倍率增加掉落。',
    ],
  };

  const extra = touch('mechanic-extra-stats');
  addSources(extra, 'content/easy_other/um_patch.lua', 'content/modinfo.lua');

  // 2. UM Beta v6.1.0+ umripples_replica blank-scale client crash fix
  const um = touch('um-item-compatibility');
  addSources(um, 'content/common/um_compat_fixes.lua');
  um.sections.push({
    title: '永不妥协测试版积水涟漪防崩修复',
    paragraphs: [
      '客户端同时加载永不妥协测试版（含 v6.1.0 及后续版本）时，对积水涟漪组件（umripples_replica）尚未同步完成的空白缩放值自动在本地补默认值 1，修复实体落入积水时触发 SetScale 崩溃的问题。',
    ],
  });

  // 3. ServerCreationScreen parasite overlay fade-out sync & metadata version bumps
  const shrine = touch('tempering-shrine');
  addSources(shrine, 'content/modservercreationmain.lua');

  const about = touch('about');
  addSources(about, 'content/modinfo.lua');
  const gs = touch('getting-started');
  addSources(gs, 'content/modinfo.lua');
  const cfg = touch('configuration');
  addSources(cfg, 'content/modinfo.lua');

  return updated;
}
