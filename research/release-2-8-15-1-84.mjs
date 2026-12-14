// 2.8.15.1.84: Battle fish switched from destiny PRNG / effort gate to entity pre-rolled pure RNG
// (fixed #1-#3 order Wobblygong -> Bonkagong -> Jackagong, #4+ no-repeat 3-bag, tuned base chances),
// removed BWB auto-disable/deletion for battle fish, and fixed Frostjaw (sharkboi) breaking-ice deletion,
// fin_idle/dive_dig_pst2hm invisible softlocks, and sharkboi.lua audit bugs.
const version = '2.8.15.1.84';

export function refreshRelease184(articles, notes) {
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
  addSources(bwb, 'content/common/crashlands_fish.lua');

  const sharkboi = touch('boss-frostjaw-combat');
  addSources(sharkboi, 'content/common/patch.lua', 'content/epic/sharkboi.lua');

  const frostjaw = touch('frostjaw');
  addSources(frostjaw, 'content/common/patch.lua', 'content/epic/sharkboi.lua');

  const about = touch('about');
  addSources(about, 'content/modinfo.lua');
  const gs = touch('getting-started');
  addSources(gs, 'content/modinfo.lua');
  const cfg = touch('configuration');
  addSources(cfg, 'content/modinfo.lua');

  return updated;
}
