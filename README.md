# DYYZDocs · 都匀一中新生指南

面向都匀一中新生的生活与课程指南网站（纯静态、多页面）。

## 站点结构

| 文件 / 目录 | 说明 |
| --- | --- |
| `index.html` | 首页（Hero + 校园俯瞰图 + 板块导航） |
| `preread.html` | 看前须知 |
| `essentials.html` | 新生须知 |
| `courses.html` | 课程建议（科目概览 9 科 · 选科建议 · 赋分制度） |
| `math.html` | 专题页：数学学习思维导图 |
| `english-guide.html` | 专题页：高中英语学习指南 |
| `physics-guide.html` | 专题页：高中物理生存指南 |
| `chemistry-guide.html` | 专题页：认识化学 |
| `biology-guide.html` | 专题页：认识生物 |
| `life.html` | 校园生活（食堂、宿舍、违禁品、走读、作息、运动场地、社团、艺术课抢课、图书馆） |
| `day.html` | 专题页：走读 |
| `activities.html` | 校内活动（文化艺术活动周 · 美食节 · 远足 · 运动会） |
| `faq.html` | 常见问题 |
| `about.html` | 关于我们（QQ 群、编辑人与特别感谢） |
| `assets/` | 压缩整理后的站点图片资源 |
| `style.css` | 全站共享样式 |
| `script.js` | 全站共享脚本（搜索、高亮、折叠持久化、上一页/下一页、返回顶部） |
| `404.html` | GitHub Pages 自定义 404 页 |
| `build.ps1` | 公共导航/页脚同步与全站静态校验脚本 |

所有页面共用左侧目录导航栏（内置站内即时搜索与当前页高亮）。

## 本地预览

```bash
# 方式一：Node.js（推荐）
npx serve .

# 方式二：Python
python -m http.server 8000
```

然后浏览器访问 <http://localhost:3000>（`npx serve`）或 <http://localhost:8000>（`python`）。

## 部署到 GitHub Pages

站点访问地址：<https://dyyzdocs.github.io/DYYZDocs/>

目前 `.github/workflows/deploy-pages.yml.disabled` 处于禁用状态，可按仓库设置选择任一方式部署：

- **分支直推部署**：在 GitHub 仓库 **Settings → Pages → Build and deployment → Source** 选择 **Deploy from a branch**，分支选 `main`，目录选 `/ (root)`。
- **GitHub Actions 部署**：将 `.github/workflows/deploy-pages.yml.disabled` 重命名为 `deploy-pages.yml`，并在 **Settings → Pages → Source** 选择 **GitHub Actions**。

推送到 `main` 分支后等待构建完成即可上线。

## 内容维护

1. 修改页面正文：直接编辑对应的 HTML 文件（`build.ps1` **不会**覆盖 `<main>` 正文）。
2. 同步公共导航/页脚与全站体检：修改侧边栏/页脚或准备提交前运行：
   ```powershell
   powershell -NoProfile -ExecutionPolicy Bypass -File .\build.ps1
   ```
   （若使用 PowerShell 7：`pwsh -NoProfile -File .\build.ps1`）
3. 脚本会自动将统一的导航栏与页脚同步到全部 14 个页面，并检查失效链接/锚点、缺失本地图片、`alt` 属性以及未闭合标签。
