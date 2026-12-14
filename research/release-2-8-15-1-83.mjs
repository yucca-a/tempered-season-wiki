// 2.8.15.1.83: Hermit Crab Lv11-15 greeting/GIVE/house-tier crash & softlock fixes,
// Bonkagong epic stun immunity, base battle fish probability rebalance & 0.6 effort destiny gate,
// Beneath the World Below auto-disable/cleanup for battle fish questline,
// UM Gliding Cane free skin (charles_shadowfang2hm) outward orientation fix,
// infused glasscutter/nightsword sporecloud TryPerish nil fix, playerprox2hm strict-global fix,
// UM Beta v6.1.0 Wortox double-heart reviver fingerprints, riding_terrain wrapped-onenter patch & asset hygiene.
const version = '2.8.15.1.83';

export function refreshRelease183(articles, notes) {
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

  const fish = touch('crashlands-fish');
  addSources(fish, 'content/common/crashlands_fish.lua', 'content/scripts/crashlandsfish2hm.lua');

  const rod = touch('lanyugui-rod');
  addSources(rod, 'content/common/crashlands_fish.lua', 'content/scripts/crashlandsfish2hm.lua');

  const bwb = touch('deeply-buried-compatibility');
  addSources(bwb, 'content/common/crashlands_fish.lua', 'content/scripts/crashlandsfish2hm.lua');

  const umEquip = touch('um-compat-equipment');
  addSources(umEquip, 'content/common/frostshrine_skin.lua');

  const umCompat = touch('um-item-compatibility');
  addSources(umCompat, 'content/scripts/umcompatprofiles2hm.lua', 'content/scripts/umwortox2hm.lua', 'content/scripts/components/playerprox2hm.lua');

  const glass = touch('infused-glass-cutter');
  addSources(glass, 'content/easy_other/lunar_shadow_items.lua', 'content/easy_other/easy_equipments.lua');

  const about = touch('about');
  addSources(about, 'content/modinfo.lua');
  const gs = touch('getting-started');
  addSources(gs, 'content/modinfo.lua');
  const cfg = touch('configuration');
  addSources(cfg, 'content/modinfo.lua');

  return updated;
}
