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

