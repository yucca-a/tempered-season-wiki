# 淬炼之季 Wiki 协作指南

欢迎一起维护《为爽而虐 / 月影侵蚀 淬炼之季》玩家 Wiki（https://wiki.yucca-a.com/）！

本仓库（https://github.com/yucca-a/tempered-season-wiki）是公开的独立 Wiki 仓库，合并到 `main` 分支后会自动构建并部署到线上站点。词条正文已拆分为纯 Markdown 文件，**不需要懂代码，也不需要在本地装软件**，直接在 GitHub 网页上就能参与修订和补充攻略。

---

## 一、零门槛上手：在 GitHub 网页直接改词条

1. 注册并登录 GitHub 账号。
2. 打开本仓库的 [`editorial/`](https://github.com/yucca-a/tempered-season-wiki/tree/main/editorial) 目录，找到想修改的词条文件（例如 `eyeturret.md`、`omega-set.md`、`world-shadow.md`）。
   - 不知道某个词条的文件名时，打开线上 Wiki 对应页面，看网址最后一段即可（例如 `https://wiki.yucca-a.com/eyeturret.html` 对应 `editorial/eyeturret.md`）。
3. 点文件右上角的 **铅笔图标（Edit this file）** 直接编辑文案。
   - 第一次编辑时，GitHub 会自动提示为你创建 Fork，点确认即可。
4. 改完后点击右上角 **Commit changes...**，写一句简短说明（例如「补充眼球炮塔拆解返还说明」），选择 **Propose changes** → **Create pull request**。
5. 提交 PR 后，仓库的 **Build & Check Wiki** 会自动运行构建和全站校验：
   - 出现 **绿勾（All checks have passed）** 说明格式与链接全部正常，等待维护者审核合并后网站会自动更新。
   - 出现 **红叉** 时点开 `Details` 查看具体哪一行格式或链接报错，改完重新提交即可。

> **小提示**：
> - 协作者只需修改 `editorial/*.md` 等源文件，线上站点会自动重新构建，不需要提交 `dist/`。
> - 如果某个词条在 `editorial/` 里还没有对应的 `.md` 文件，可以在群里或 [Issues](https://github.com/yucca-a/tempered-season-wiki/issues) 告诉维护者帮忙导出初稿，或按下方进阶方式在本地导出。

---

## 二、词条 Markdown 格式规范

`editorial/<词条id>.md` 会由构建脚本自动解析，请遵守以下规则：

```markdown
<!-- basis: 8df971f54950 -->

这里写一段词条简介，会显示在标题下方和搜索结果里（只能写一段，中间不要空行）。

## 小节标题

> 这里可以放本节开头的醒目提示框（可选，必须紧跟在 ## 标题下方）。

正文段落之间用空行分隔。

### 子标题（可选）

- 列表项一
- 列表项二

| 列名一 | 列名二 |
| --- | --- |
| 单元格 A | 单元格 B |

※ 考据备注：补充给进阶玩家看的底层细节，网页上会自动折叠（可选）。

@相关 other-article-id another-id
@站内 [永不妥协测试版词条](um-beta/example.html)
@外链 [外部参考链接](https://example.com)
```

### 常见踩坑速查
1. **第一行 `<!-- basis: xxxxxxxxxxxx -->` 不要删**：它是用来追踪源码有没有更新的指纹，改文字时原样保留即可。
2. **`## 标题` 后面必须空一行**再写正文，否则校验会报错。
3. **开头简介只能有一段**：在第一个 `## 标题` 之前只能放一段简介。
4. **表格每行列数必须和表头一致**，且第二行必须有 `| --- | --- |` 分隔行。
5. **物品名称尽量使用游戏官方简体中文**（例如「眼睛炮塔」「高出平均值的树干」「鸟嘴壶」），构建校验会自动检查常见不规范译名；物品会自动匹配游戏图标，无需手插图片。
6. **`@相关` 后面填词条 ID（不带 `.html`）**，多个 ID 用空格隔开；填错 ID 会被自动校验拦截。

---

## 三、进阶：本地预览与自检（适合固定维护者）

如果你经常大段改写或新增词条，建议安装 **Node.js 22+** 并在仓库根目录运行：

```bash
# 1. 构建静态站点
node build.mjs

# 2. 运行全站校验（断链、锚点、术语、表格、JS 语法等）
node check.mjs

# 3. 启动本地预览服务（浏览器打开 http://127.0.0.1:4178）
node serve.mjs
```

### 常用维护命令（`editorial-cli.mjs`）

```bash
# 查看改写进度，以及哪些词条因模组更新变过期（stale）
node editorial-cli.mjs status

# 为尚未建立 Markdown 的词条导出初稿到 editorial/<id>.md
node editorial-cli.mjs export <词条id>

# 核对完模组新版本改动并更新正文后，刷新该词条的 basis 指纹
node editorial-cli.mjs basis <词条id> --write
```
