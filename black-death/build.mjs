import fs from 'node:fs/promises';
import path from 'node:path';
import { createUI } from '../ui.mjs';
import { canonicalText } from '../terminology.mjs';
import { bdMeta, bdCategories, bdConfigs, bdRecipes, bdArticles } from './data.mjs';

const artwork = JSON.parse(await fs.readFile(new URL('./artwork.json', import.meta.url), 'utf8'));
const esc = (v) => String(v ?? '').replace(/[&<>"']/g, (c) => ({ '&': '&amp;', '<': '&lt;', '>': '&gt;', '"': '&quot;', "'": '&#39;' }[c]));
const text = (v) => esc(canonicalText(String(v ?? '')));
const code = (s) => `<code>${esc(s)}</code>`;
const link = (href, title) => `<a href="${esc(href)}">${esc(title)}</a>`;
const artFor = (key) => (key && artwork[key]) || null;
const artImg = (key, size, cls = '') => {
  const art = artFor(key);
  return art ? `<img class="${cls}" src="../${esc(art.path)}" alt="" width="${size}" height="${size}" loading="lazy">` : '';
};

const configByKey = new Map(bdConfigs.map((c) => [c.key, c]));
const configId = (key) => 'config-' + key;
const configGroups = [...Map.groupBy(bdConfigs, (c) => c.group)].map(([name, configs], i) => ({
  id: 'group-' + (i + 1),
  name,
  mode: name,
  configs,
}));
const recipeGroups = [...Map.groupBy(bdRecipes, (r) => r.group)].map(([name, rows], i) => ({
  id: 'recipes-' + (i + 1),
  type: 'type-' + (i + 1),
  name,
  rows,
}));

const entryArticles = bdArticles.map((a) => ({
  ...a,
  tag: '续更版',
  configKeys: a.configs,
}));
const articleHref = (a) => a.id + '.html';
const sectionId = (a, i) => a.id + '-s' + (i + 1);
const table = (headers, rows, label) =>
  `<div class="table-wrap" tabindex="0" role="region" aria-label="${esc(label)}"><table><thead><tr>${headers.map((h) => `<th scope="col">${esc(h)}</th>`).join('')}</tr></thead><tbody>${rows.join('')}</tbody></table></div>`;

function sectionHTML(s, i, a, continuous) {
  const id = sectionId(a, i);
  const h = continuous ? 3 : 2;
  return `<section class="article-section" id="${id}"><h${h}><a href="#${id}">${text(s.title)}<span class="anchor-hash">#</span></a></h${h}><p>${text(s.text)}</p></section>`;
}

function configStrip(a) {
  const rows = (a.configs ?? []).map((k) => configByKey.get(k)).filter(Boolean);
  const relatedRecipes = bdRecipes.filter((r) => r.article === a.id);
  const cfgHtml = rows.length
    ? `<details class="article-config"><summary>相关配置 <span>${rows.length}</span></summary>${table(
        ['配置', '默认值'],
        rows.map((c) => {
          const def = c.options.find((o) => o.value === c.default);
          return `<tr><td>${link('configs.html#' + configId(c.key), c.title)}</td><td>${esc(def?.label ?? String(c.default))} · ${code(JSON.stringify(c.default))}</td></tr>`;
        }),
        '相关配置'
      )}</details>`
    : '';
  const recHtml = relatedRecipes.length
    ? `<div class="beta-related-art"><strong>相关配方</strong><div>${relatedRecipes
        .map((r) => `<a href="recipes.html#recipe-${esc(r.id)}">${artImg(r.icon, 28)}<span>${esc(r.name)}</span></a>`)
        .join('')}</div></div>`
    : '';
  return cfgHtml + recHtml;
}

const site = {
  id: 'black-death',
  name: '黑死病',
  subtitle: 'The Black Death',
  home: 'index.html',
  settings: 'configs.html',
  sources: 'sources.html',
  hub: '../index.html',
  assets: '../',
  mark: artwork['cover-icon'].path,
  extraStyles: '../um-beta/beta.css',
  featured: ['plague-mechanics', 'wade', 'blight-catcher', 'scratch-and-squawk', 'bloodletting-and-cures', 'mod-fixes'],
  configFilterLabel: '筛选配置分组',
  configAllLabel: '全部分组',
  recipeNav: recipeGroups.map((g) => ({ ...g, count: g.rows.length })),
};

export async function buildBlackDeath(out, icon) {
  const dir = path.join(out, 'black-death');
  await fs.mkdir(dir, { recursive: true });
  for (const file of await fs.readdir(dir, { withFileTypes: true })) {
    if (file.isFile() && file.name.endsWith('.html')) await fs.unlink(path.join(dir, file.name));
  }

  const counts = {
    articles: entryArticles.length,
    configs: bdConfigs.length,
    choices: bdConfigs.reduce((n, c) => n + c.options.length, 0),
  };

  const ui = createUI({
    articles: entryArticles,
    configs: bdConfigs.map((c) => ({ ...c, mode: c.group })),
    groups: configGroups,
    categories: bdCategories,
    meta: { version: bdMeta.version, workshop: bdMeta.workshop },
    esc,
    icon,
    sectionHTML,
    configStrip,
    counts,
    site,
    articleIcon: (a) => {
      const art = artFor(a.icon);
      return art ? '../' + art.path : null;
    },
  });

  const render = (file, current, title, desc, body, toc = '', leftNav = '') =>
    fs.writeFile(path.join(dir, file), ui.shell(current, title, desc, body, toc, leftNav));
  const titleBlock = (eyebrow, title, text) =>
    `<div class="wiki-heading"><div><span class="eyebrow">${eyebrow}</span><h1>${esc(title)}</h1><p>${text}</p></div></div>`;

  // Home
  const topicCards = bdCategories
    .map((cat) => {
      const art = artFor(cat.icon);
      const cnt = entryArticles.filter((a) => a.category === cat.id).length;
      return `<a class="home-topic-card" href="index.html?category=${cat.id}#encyclopedia">${
        art ? `<img src="../${esc(art.path)}" alt="" width="36" height="36" loading="lazy">` : `<span class="home-topic-icon">${icon('book', 20)}</span>`
      }<span><strong>${esc(cat.name)} <small>${cnt}</small></strong><small>${esc(cat.description)}</small></span>${icon('arrow', 14)}</a>`;
    })
    .join('');

  const welcome = `<section class="wiki-welcome beta-welcome" id="welcome" data-default-category="featured" aria-labelledby="welcome-title">
    <div class="welcome-topline"><span>THE BLACK DEATH</span><a href="sources.html">v${esc(bdMeta.version)} ${icon('arrow', 12)}</a></div>
    <div class="beta-welcome-copy">
      <div>
        <p class="eyebrow">中文源码百科</p>
        <h1 id="welcome-title">黑死病</h1>
        <p class="welcome-copy">收录 ${counts.articles} 篇源码核对词条、全部 ${counts.configs} 项房间配置与 ${bdRecipes.length} 条专属配方，涵盖瘟疫传播、放血解药、清洁工韦德、利爪与尖啸以及社区修复记录。</p>
        <div class="tempered-cta-row beta-cta-row">
          <a class="tempered-enter" href="#encyclopedia">浏览词条 ${icon('arrow', 15)}</a>
          <a class="tempered-secondary-cta" href="configs.html">配置大全 <span>${counts.configs}</span></a>
          <a class="tempered-secondary-cta" href="recipes.html">制作配方 <span>${bdRecipes.length}</span></a>
          <a class="tempered-secondary-cta" href="directory.html">分类索引 <span>${counts.articles}</span></a>
        </div>
      </div>
      <img class="beta-cover" src="../${esc(artwork.cover.path)}" width="${artwork.cover.width}" height="${artwork.cover.height}" alt="黑死病封面" fetchpriority="high">
    </div>
    <div class="home-topic-grid beta-topic-grid">${topicCards}</div>
    <nav class="tempered-quick-links beta-quick-links" aria-label="热门直达">
      <span class="quick-links-label">热门直达</span>
      <a href="plague-mechanics.html">瘟疫与免疫力</a>
      <a href="bloodletting-and-cures.html">放血与解药</a>
      <a href="wade.html">清洁工韦德</a>
      <a href="blight-catcher.html">疫气净化器</a>
      <a href="scratch-and-squawk.html">利爪与尖啸</a>
      <a href="mod-fixes.html">续更版修复说明</a>
    </nav>
  </section>`;

  const renderedCards = ui.ordered.map((a) => ui.articleHTML(a, true)).join('');
  await render(
    'index.html',
    'index',
    '百科全览',
    '黑死病：续更版的中文源码词条、配置与配方索引。',
    welcome + ui.categoryNav('<div class="empty-state" id="entry-empty" hidden>没有匹配的词条，请调整搜索或切换分类。</div>' + renderedCards)
  );

  // Directory
  const directoryJump = `<nav class="directory-jump" aria-label="快速跳转分类">${bdCategories
    .map((cat) => `<a href="#dir-${cat.id}">${esc(cat.name)} <small>${entryArticles.filter((a) => a.category === cat.id).length}</small></a>`)
    .join('')}</nav>`;
  const directory =
    `<div class="wiki-heading"><div><span class="eyebrow">ALL ENTRIES</span><h1>分类索引</h1><p>按模组板块一次浏览全部 ${counts.articles} 篇词条。</p></div>${directoryJump}</div>` +
    bdCategories
      .map(
        (cat) =>
          `<section class="directory-group" id="dir-${cat.id}"><h2>${esc(cat.name)}<small>${entryArticles.filter((a) => a.category === cat.id).length} 篇</small></h2><div class="directory-grid">${entryArticles
            .filter((a) => a.category === cat.id)
            .map((a) => {
              const art = artFor(a.icon);
              return `<a href="${articleHref(a)}">${
                art ? `<span class="dir-icon-wrap"><img src="../${esc(art.path)}" width="36" height="36" alt="" loading="lazy"></span>` : `<span class="directory-symbol">${icon('book', 18)}</span>`
              }<span><strong>${esc(a.title)}</strong><small>${esc(a.summary)}</small></span></a>`;
            })
            .join('')}</div></section>`
      )
      .join('');
  await render('directory.html', 'directory', '分类索引', '按分类查阅黑死病：续更版全部词条。', directory);

  // Individual article pages
  for (const a of entryArticles) {
    const category = bdCategories.find((c) => c.id === a.category);
    const peers = ui.ordered.filter((p) => p.category === a.category);
    const idx = peers.indexOf(a);
    const adjacent = `<nav class="adjacent-entries" aria-label="继续阅读">${[peers[idx - 1], peers[idx + 1]]
      .map((p, i) => (p ? `<a href="${articleHref(p)}"><small>${i ? '下一篇' : '上一篇'}</small><strong>${esc(p.title)}</strong></a>` : '<span></span>'))
      .join('')}</nav>`;
    const crumbs = `<nav class="breadcrumbs" aria-label="当前位置">${link('index.html', '黑死病百科')}<span>/</span>${link('index.html?category=' + category.id + '#encyclopedia', category.name)}<span>/</span><span>${esc(a.title)}</span></nav>`;
    const toc = `<aside class="toc" aria-label="本页目录"><div class="toc-inner"><h2>本页目录</h2><nav>${a.sections.map((s, i) => link('#' + sectionId(a, i), s.title)).join('')}</nav></div></aside>`;
    const bottom = `<div class="article-bottom"><span>按 v${esc(bdMeta.version)} 核对</span>${link('index.html#entry-' + a.id, '返回词条索引 →')}</div>`;
    await render(articleHref(a), a.id, a.title, a.summary, crumbs + ui.articleHTML(a) + adjacent + bottom, toc);
  }

  // Configs
  const configSections = configGroups
    .map(
      (g) =>
        `<section class="config-group" id="${g.id}"><h2>${esc(g.name)}<small>${g.configs.length} 项</small></h2>${g.configs
          .map((c) => {
            const def = c.options.find((o) => o.value === c.default);
            const opts = table(
              ['选项', '配置值'],
              c.options.map((o) => `<tr${o.value === c.default ? ' class="default-row"' : ''}><td>${esc(o.label)}${o.value === c.default ? ' <span class="default-badge">默认</span>' : ''}</td><td>${code(JSON.stringify(o.value))}</td></tr>`),
              '可选档位'
            );
            return `<details class="config-card" id="${configId(c.key)}" open><summary><span class="config-summary-copy"><span class="config-title">${esc(c.title)}</span><span class="config-summary-note">${esc(c.enTitle)} · ${code(c.key)}</span></span><span class="config-default" data-default-state="${c.default === false ? 'off' : 'on'}"><span>默认</span><strong>${esc(def?.label ?? String(c.default))}</strong></span></summary><div class="config-content"><p>${esc(c.desc)}</p>${opts}</div></details>`;
          })
          .join('')}</section>`
    )
    .join('');
  await render(
    'configs.html',
    'settings',
    '配置大全',
    '黑死病：续更版的全部房间配置与默认档位。',
    titleBlock('BLACK DEATH CONFIGURATION', '配置大全', `核对 v${esc(bdMeta.version)} 的全部 ${counts.configs} 项房间配置，沿用原版 9.61 默认值。`) + configSections,
    '',
    ui.groupSidebar(configGroups, { title: '配置分组' })
  );

  // Recipes
  const recipeSections = recipeGroups
    .map(
      (g) =>
        `<section class="config-group" id="${g.id}"><h2>${esc(g.name)}<small>${g.rows.length} 条</small></h2>${g.rows
          .map((r) => {
            const mats = table(
              ['材料', '数量'],
              r.ingredients.map(([name, amt]) => `<tr><td>${text(name)}</td><td>${esc(amt)}</td></tr>`),
              '制作材料'
            );
            return `<details class="config-card recipe-card" id="recipe-${esc(r.id)}" open><summary><span class="beta-recipe-product">${artImg(r.icon, 34, 'recipe-product-icon')}<span class="config-summary-copy"><span class="config-title">${text(r.name)}</span><span class="config-summary-note">${esc(r.id)}</span></span></span><span class="config-default"><span>科技</span><strong>${text(r.tech)}</strong></span></summary><div class="config-content"><p>${text(r.note)}</p>${mats}<p>${link(r.article + '.html', '查看相关词条 →')}</p></div></details>`;
          })
          .join('')}</section>`
    )
    .join('');
  await render(
    'recipes.html',
    'recipes',
    '制作配方',
    '黑死病：续更版的全部 16 条疫病学与韦德专属配方。',
    titleBlock('BLACK DEATH CRAFTING', '制作配方', `核对 v${esc(bdMeta.version)} 的 ${bdRecipes.length} 条制作配方，分为疫病学通用与韦德专属两类。`) + recipeSections,
    '',
    ui.groupSidebar(recipeGroups, { title: '配方分类' })
  );

  // Field guide (entity index)
  const guideRows = [
    ['韦德', 'tiddlewade', 'tiddlewade', 'wade.html', '专属角色 · 清洁工'],
    ['利爪', 'tiddle_scratch', 'chesspiece_tiddler', 'scratch-and-squawk.html', '首领 · 3250 生命'],
    ['尖啸', 'tiddle_squawk', 'chesspiece_tiddler', 'scratch-and-squawk.html', '首领 · 3250 生命'],
    ['僵尸猪人', 'tiddle_pigzombie', 'tiddle_zombiebrain', 'pig-zombies.html', '生物 · 200 生命'],
    ['僵尸疯猪', 'tiddle_werepigzombie', 'tiddle_zombiebrain', 'pig-zombies.html', '生物 · 300 生命'],
    ['带疫僵尸猪', 'tiddle_fatpigzombie', 'tiddle_zombiebrain', 'pig-zombies.html', '生物 · 400 生命'],
    ['疫鼠', 'tiddle_plaguerat', 'tiddle_plaguerat', 'plague-critters.html', '生物 · 可复活'],
    ['好医生', 'tiddledoctor', 'tiddlepighouse', 'good-doctor.html', 'NPC · 交易药剂'],
    ['完全健康的树', 'tiddletree', 'tiddletree', 'blighted-bogs.html', '伪装树 · 靠近降理智'],
    ['疫气净化器', 'tiddleward', 'tiddleward', 'blight-catcher.html', '建筑 · 净化营地疫气'],
    ['瘟疫探测器', 'tiddle_detector', 'tiddle_detector', 'blight-catcher.html', '工具 · 探测疫气浓度'],
    ['防疫鸟嘴面具', 'hat_tiddlevirus', 'hat_tiddlevirus', 'protective-gear.html', '装备 · 防空气疫气'],
    ['防污围裙', 'armor_tiddlesapron', 'armor_tiddlesapron', 'protective-gear.html', '护甲 · 60% 减伤'],
    ['熏香棒', 'tiddlestick', 'tiddlestick', 'protective-gear.html', '工具 · 抵御轻度疫气'],
    ['小动物发射器', 'tiddlecannon', 'tiddlecannon', 'critter-cannon.html', '武器 · 发射小动物'],
    ['吊绳肥皂', 'tiddlesoap', 'tiddlesoap', 'wade-tools.html', '韦德专属 · 擦洗污物'],
    ['简易扫帚', 'tiddle_broom', 'tiddle_broom', 'wade-tools.html', '韦德专属 · 清扫与眩晕'],
    ['泡沫清洁棒', 'tiddle_sponge', 'tiddle_sponge', 'wade-tools.html', '韦德专属 · 清理海面'],
    ['加压喷雾枪', 'tiddleperfumer', 'tiddleperfumer', 'wade-tools.html', '韦德专属 · 喷洒溶液'],
    ['病弱菌盖', 'tiddlebungus_cap', 'tiddlebungus_cap', 'plague-materials.html', '素材 · 合成腐根'],
    ['腐根', 'tiddlelog', 'tiddlelog', 'plague-materials.html', '素材 · 建造净化器与发射器'],
    ['解药', 'tiddle_realcure', 'tiddle_realcure', 'bloodletting-and-cures.html', '消耗品 · 治愈瘟疫'],
    ['“解药”', 'tiddle_fakecure', 'tiddle_fakecure', 'bloodletting-and-cures.html', '假解药 · 发射器材料'],
    ['瘟疫提取物', 'tiddlecure', 'tiddlecure', 'plague-materials.html', '样本 · 放血或清理团块获得'],
    ['污浊脑浆', 'tiddle_zombiebrain', 'tiddle_zombiebrain', 'pig-zombies.html', '样本 · 僵尸猪人掉落'],
    ['药剂', 'tiddle_medicine', 'tiddle_medicine', 'bloodletting-and-cures.html', '消耗品 · 好医生交易获得'],
    ['疫染墓碑', 'tiddle_grave', 'tiddletree', 'blighted-bogs.html', '地形 · 挖掘掉落资源或惊动僵尸猪'],
    ['不祥的洞穴', 'tiddle_kingprison', 'tiddletree', 'blighted-bogs.html', '地标 · 疫染沼泽遗迹'],
  ];
  await render(
    'field-guide.html',
    'field-guide',
    '实体图鉴',
    '黑死病：续更版核心生物、物品与建筑游戏代码速查。',
    titleBlock('BLACK DEATH FIELD GUIDE', '实体图鉴', '汇总黑死病：续更版主要角色、首领、生物、建筑与物品的中英文名称及游戏代码。') +
      table(
        ['名称', '游戏代码', '说明'],
        guideRows.map(([name, id, ico, href, note]) => `<tr><th scope="row">${artImg(ico, 28)}${text(name)}</th><td>${code(id)}</td><td>${text(note)} · ${link(href, '查看词条 →')}</td></tr>`),
        '实体图鉴'
      )
  );

  // Sources
  await render(
    'sources.html',
    'sources',
    '版本与来源',
    '黑死病：续更版的版本、原作署名与非官方维护说明。',
    titleBlock('SOURCE NOTES', '版本与来源', `源码核对版本 v${esc(bdMeta.version)}`) +
      `<section class="wiki-entry"><h2>资料与工坊链接</h2><ul><li>${link(bdMeta.workshop, 'Steam 工坊 · 黑死病：续更版（3842536399）')}</li><li>${link(bdMeta.originalWorkshop, 'Steam 工坊 · 原作 The Black Death（1982562290）')} · 原作者：Nik Mik、Miss Misery、cephalopod、drybone$、Adri、Hornet</li></ul><h2>免责与版权说明</h2><p>看到原作《黑死病》崩档问题较多且原开发组已沉寂许久，本续更版在未取得授权的情况下私自基于原作尝试复活并修复维护。如涉及侵权可随时联系下架，所有修复内容均欢迎合并回原作。</p></section>`
  );

  await fs.copyFile(new URL('../um-beta/filter.js', import.meta.url), path.join(dir, 'filter.js'));

  // Search indexes
  const localIndex = [
    ...entryArticles.map((a) => {
      const art = artFor(a.icon);
      return {
        id: a.id,
        kind: 'article',
        href: articleHref(a),
        title: a.title,
        summary: a.summary,
        category: bdCategories.find((c) => c.id === a.category).name,
        topic: a.category,
        aliases: a.aliases,
        text: a.sections.map((s) => s.title + ' ' + s.text).join(' '),
        image: art ? '../' + art.path : undefined,
        featured: true,
      };
    }),
    ...bdConfigs.map((c) => ({
      id: configId(c.key),
      kind: 'config',
      href: 'configs.html#' + configId(c.key),
      title: c.title,
      category: c.group,
      summary: c.enTitle + ' · ' + c.desc,
      keywords: c.key,
      text: c.options.map((o) => o.label).join(' '),
    })),
    ...bdRecipes.map((r) => ({
      id: 'recipe-' + r.id,
      kind: 'recipe',
      href: 'recipes.html#recipe-' + r.id,
      title: r.name,
      category: r.group,
      summary: r.ingredients.map(([n, a]) => `${n} × ${a}`).join('、'),
      keywords: r.id,
      text: r.note + ' ' + r.tech,
      image: artFor(r.icon) ? '../' + artFor(r.icon).path : undefined,
    })),
  ];

  await fs.writeFile(path.join(dir, 'search-index.js'), `window.WIKI_INDEX=${JSON.stringify(localIndex).replaceAll('<', '\\u003c')};\n`);
  await fs.writeFile(
    path.join(dir, 'navigation-index.js'),
    `window.WIKI_INDEX=${JSON.stringify(localIndex.filter((e) => e.kind === 'article').map(({ id, title, summary, href, category, aliases, kind, image }) => ({ id, title, summary, href, category, aliases, kind, image }))).replaceAll('<', '\\u003c')};\n`
  );

  return {
    portalCard: {
      id: 'black-death',
      name: '黑死病',
      href: 'black-death/index.html',
      cover: artwork.cover.path,
      version: 'v' + bdMeta.version,
      summary: '瘟疫与免疫力、清洁工韦德、利爪与尖啸及社区修复。',
      source: 'black-death/sources.html',
      links: [
        ['black-death/directory.html', '分类索引'],
        ['black-death/configs.html', '配置大全'],
        ['black-death/recipes.html', '制作配方'],
      ],
    },
    globalIndex: localIndex.map((a) => ({
      ...a,
      wiki: 'black-death',
      href: 'black-death/' + a.href,
      image: a.image?.slice(3),
    })),
  };
}
