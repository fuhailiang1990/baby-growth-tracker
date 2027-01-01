# 优化迭代计划与日志（宝宝成长记）

本文件由每日自动迭代任务维护：每次运行先挑一个待办项（或补充新发现），完成实现 + 冒烟测试 + 提交推送后，把该项移到「已完成」并在 `docs/iteration-log.md` 追加一条记录。

## 约束（红线）
- 不改动 Firebase 配置、`babyTrackerSyncCode` 等本地存储键名、云端数据结构（`users/{syncCodeHash}/data`），避免用户已有数据失效。
- 不删除既有功能；改动保持向后兼容（旧本地数据能正常渲染）。
- 每次改前端必须同步把 `sw.js` 的 `CACHE_NAME` 递增（当前 `baby-v23`，下次 v24…），否则手机端 PWA 不会更新。
- 测试方式：`bash scripts/smoke-test.sh`（静态检查 + JS 语法 + 本地 HTTP 冒烟）。沙箱内 Chromium 会崩溃，不要用 Playwright/截图验证；UI 验证用结构/选择器一致性检查。
- 失败即回滚：测试不过时 `git checkout -- .` 回滚本次改动，不要推送坏代码。
- 严禁提交 `.git/baby-credentials` 或任何令牌。
- 每次只做 1~2 个聚焦改动，小步提交。

## 待办清单

### P0（优先）

（暂无，下轮可从 P1 中挑选，或自行通读代码补充新项）

### P1
5. [ ] **触控目标尺寸**：排查小图标按钮（< 40px）增大点击热区，适配手机单手操作。
7. [ ] **动效/交互细节**：页面切换、弹窗、保存 toast 的过渡与反馈一致性检查。
8. [ ] **长时间使用性能**：记录条目多时（数百条）的渲染耗时排查，避免全量重绘。

### P2
9. [ ] **README 与页面功能同步**：README 是否覆盖历史页、相册、疫苗、AI 综述等新功能。
10. [ ] **数据导出完整性**：确认相册媒体、生长数据、疫苗记录都包含在导出 JSON 中，并在 README 说明。
11. [ ] **暗色/大字号适配**：系统字体放大时的布局检查（可能溢出）。

## 已完成

- [x] **宝宝资料卡片 HTML 结构修复 + 表单标签可访问性** — `ee50ab2`（2027-01-01）：修复设置页 `<div class="baby-form"` 缺少 `>` 导致「记录人昵称」行被吞进外层 div 属性、后续字段脱离 `.baby-form` 容器的结构错误；全部静态表单控件补齐可访问名——16 个 `<label for>` 关联（记录日期 / 技能 / 情绪 / 运动 / AI 接口·Key·模型 / 文案 / 提醒三项 / 记录人 / 昵称 / 出生日期 / 同步码）与 7 个控件的 `aria-label`（历史起止日期、历史关键词、身高、体重、相册搜索）；动态渲染的记录字段 `label for="field_${f.name}"`、疫苗日期输入 `aria-label`；sw `baby-v22` → `baby-v23`。
- [x] **无障碍补齐（核心项）** — `fa1e7a9`（2026-12-31）：图标按钮补 `aria-label`（同步/关闭/上一张/下一张/删除动态/删除媒体/取消接种日期/补录日期/AI 配置），图片全部补 `alt`、相册视频补可访问名，lightbox 改为 `role="dialog" aria-modal="true"` + `aria-hidden` 随开关同步 + Esc 关闭 / ←→ 翻页 + 关闭后焦点回归，底部导航补 `aria-label`/`aria-current`，5 处分段控件补 `role="group"`+`aria-label`，AI 配置按钮补 `aria-expanded`，并新增 `:focus-visible` 焦点样式；sw `baby-v20` → `baby-v21`。
- [x] **SEO/分享元信息** — `c6ea622`（2027-01-01）：index.html 头部新增 `<meta name="description">`、`apple-mobile-web-app-title`、`og:type/og:title/og:description/og:url/og:image`、`twitter:card` 与 `<link rel="icon">`（复用本地 icon-192.png，无新增资源）。
- [x] **sw.js 离线健壮性** — `c6ea622`（2027-01-01）：安装阶段由 `cache.addAll(ASSETS)` 改为逐个 `cache.add(asset).catch()` 容错，单个资源弱网失败不再导致整个 SW 安装失败；导航离线兜底（networkFirst/cacheFirst 回退 `./index.html`）经代码复核可用；sw `baby-v21` → `baby-v22`。
- [x] **manifest 健壮性** — `e61f047`（2026-12-31）：`start_url` 由绝对路径改为 `./index.html`，新增 `scope: "./"`、`id: "./"`、`lang: "zh-CN"`，本地预览与任意子路径部署均可正常安装。
