# 迭代日志（宝宝成长记）

每次自动迭代追加一条记录，格式：
- **时间**：
- **改动**：
- **原因**：
- **验证**：
- **提交**：

---

（尚未开始，首轮迭代将在此追加）

## 2026-12-31 18:00 第 1 轮（自动化）

- **时间**：2026-12-31 18:00 (GMT+8)
- **改动**：
  1. **无障碍补齐**（P0-1，`fa1e7a9`）：index.html 头部新增 `:focus-visible` 可见焦点样式；`#syncBtn`、`#aiConfigBtn`（含 `aria-expanded` 动态同步）、lightbox 的关闭/上一张/下一张、动态删除 🗑、相册删除、疫苗"取消修改日期 ✕ / 选择补录日期 📅"等图标按钮补 `aria-label`；3 处 `<img>` 全部补 `alt`，相册/预览 `<video>` 补 `aria-label`；`#lightbox` 改为 `role="dialog" aria-modal="true" aria-label="照片和视频查看器"`，开关时同步 `aria-hidden`，新增 `closeLightbox()` 统一收口（关闭按钮/点遮罩/删空/键盘共用），打开时聚焦关闭按钮、关闭时焦点回到原元素；新增全局 `keydown`：Esc 关闭、←/→ 切换图片；底部 `.tab-bar` 加 `aria-label="主导航"`，每个 tab 加 `aria-label` 且激活项写 `aria-current="page"`（`switchPage()` 内维护）；`#recordCats / #histRange / #histStatMode / #summaryRange / #albumFilter / #genderSeg` 6 处分段控件补 `role="group" + aria-label`；`#lbInfo` 加 `aria-live="polite"`。
  2. **manifest 健壮性**（P0-2，`e61f047`）：`start_url` 由 `/baby-growth-tracker/index.html` 改为 `./index.html`，新增 `scope: "./"`、`id: "./"`、`lang: "zh-CN"`。
  - sw.js `CACHE_NAME`：`baby-v20` → `baby-v21`（同 `fa1e7a9` 提交）。
- **原因**：缺口最大的 P0 项——全站 0 个 `aria-label`/0 个 `role`，读屏和键盘用户无法识别图标按钮、图片与弹层；manifest 的绝对 `start_url` 导致本地预览或换路径部署时 PWA 无法安装/启动。
- **验证**：
  - `bash scripts/smoke-test.sh` 全绿（8 个关键文件 PASS、manifest 解析 PASS、sw.js 与 2 段内联脚本 `node --check` PASS、CACHE_NAME 输出 `baby-v21`、本地 HTTP 6 个资源 200、标题正确、同步码键与 firebaseConfig 红线检查 PASS）。
  - 定向统计（python）：`aria-label` 0→24、`role=` 0→7、`aria-hidden` 0→12、`aria-current` 0→2、`aria-live` 0→1；`<img>` 3 个全部带 `alt`（3/3）；`getElementById` 引用的 id 无一缺失；遗留的纯图标按钮扫描仅剩 `⚙️`（已补）。无数据键名/云端结构改动。
- **提交**：`fa1e7a9`（a11y，含 sw v21）、`e61f047`（manifest）；文档提交见本次 `docs:` commit。已推送 `origin main`。

## 2027-01-01 10:00 第 2 轮（自动化）

- **时间**：2027-01-01 10:00 (GMT+8)
- **改动**：
  1. **SEO/分享元信息**（P0-3，`c6ea622`）：`index.html` 头部（第 6~20 行）新增 `<meta name="description">`、`apple-mobile-web-app-title`、`og:type/og:title/og:description/og:url/og:image`、`twitter:card`，以及 `<link rel="icon" type="image/png" sizes="192x192" href="icon-192.png">`；复用已有本地图标，未引入任何外链资源。
  2. **sw.js 离线健壮性**（P1-6，`c6ea622`）：`install` 事件由 `cache.addAll(ASSETS)` 改为 `Promise.all(ASSETS.map(a => cache.add(a).catch(...)))` 逐项容错，单个资源失败只告警不阻断 SW 安装；`CACHE_NAME` 由 `baby-v21` → `baby-v22`。
- **原因**：页面此前无 `description`/OG 标签，分享到聊天或搜索引擎收录时没有摘要；首页也无 favicon 显式声明。SW 用 `addAll` 时任一资源 404/超时会整体安装失败，用户拿不到离线能力。
- **验证**：
  - `bash scripts/smoke-test.sh` 全绿：8 个关键文件 PASS、manifest 解析 PASS、sw.js 与 2 段内联脚本 `node --check` PASS、`CACHE_NAME = 'baby-v22'`、本地 HTTP 6 个资源 200、标题正确、同步码键与 firebaseConfig 红线检查 PASS。
  - 定向统计（python，仅 `<head>` 段）：`description`/`apple-mobile-web-app-title`/`og:type`/`og:title`/`og:description`/`og:url`/`og:image`/`twitter:card`/`rel="icon"` 各命中 1 处；`grep` 确认 sw.js 已无 `addAll`，`install` 内为 `cache.add(asset).catch`。
- **提交**：`c6ea622`（前端，含 sw v22）；文档提交见本次 `docs:` commit。已推送 `origin main`。


## 2027-01-01 18:00 第 3 轮（自动化）

- **时间**：2027-01-01 18:00 (GMT+8)
- **改动**：
  1. **修复宝宝资料卡片 HTML 结构错误**（`ee50ab2`）：设置页 `<div class="baby-form"` 缺少闭合 `>`，浏览器会把紧随其后的 `<div class="form-row">` 吞成外层 div 的属性，「记录人昵称」行失去 `.form-row` 包裹，且其 `</div>` 提前关闭 `.baby-form`，导致昵称 / 出生日期 / 性别 / 保存按钮全部脱离 `.baby-form` 容器。补上 `>` 后结构恢复正常。
  2. **输入表单可访问性**（P1-4，`ee50ab2`）：静态控件全部补齐可访问名——16 处 `<label for>` 显式关联（recordDate、skillText、emotionText、exerciseText、aiEndpoint、aiApiKey、aiModel、mediaCaption、reminderMilk/Water/Sleep、settingRecorder、settingName、settingBirth、syncCodeInput），7 个无独立可见 label 的控件补 `aria-label`（histStart/histEnd、histKw、heightInput、weightInput、albumSearch）；动态渲染的记录字段由 `<label>` 改为 `<label for="field_${f.name}">`；疫苗补录日期输入补 `aria-label="选择${v.name}的接种日期"`；三个分组型 label（自定义时间段 / 记录身高体重 / 性别）保留分组语义（控件侧已有 aria-label 或 role="group"）。
  - sw.js `CACHE_NAME`：`baby-v22` → `baby-v23`（同 `ee50ab2` 提交）。
- **原因**：结构错误是通读代码时发现的真实缺陷，会影响「宝宝资料」卡片的排版与后续样式；P1-4 是上一轮无障碍补齐后的延续——上一轮解决按钮/图片，本轮解决读屏用户无法知道输入框用途的问题。
- **验证**：
  - `bash scripts/smoke-test.sh` 全绿：8 个关键文件 PASS、manifest 解析 PASS、sw.js 与 2 段内联脚本 `node --check` PASS、`CACHE_NAME = 'baby-v23'`、本地 HTTP 6 个资源 200、标题正确、同步码键与 firebaseConfig 红线检查 PASS。
  - 定向校验（python 正则）：`<div class="baby-form"\n` 不存在且 `<div class="baby-form">` 存在；静态 label 19 个、其中 16 个带 `for`，`for` 目标 id 全部存在；全部 25 个控件中「既无关联 label 又无 aria-label」的数量为 0（改前为 15+）；模板 `for="field_${f.name}"` 与疫苗日期 `aria-label` 均命中。
- **提交**：`ee50ab2`（前端，含 sw v23）；文档提交见本次 `docs:` commit。已推送 `origin main`。
