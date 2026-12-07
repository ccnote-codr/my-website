# 个人主页（静态站）

四川传媒学院 计算机科学与技术专业 2026 级 向彦玲 的个人主页。

纯静态站点，用 HTML + CSS 手写，不依赖任何框架、CDN 或构建工具；部署在 Linux 服务器上，由 Nginx 提供静态文件服务。

## 技术栈

| 层次 | 选型 | 说明 |
| --- | --- | --- |
| 页面 | HTML5 | 语义化标签，10 个独立页面 |
| 样式 | CSS3 | Flexbox、Grid、媒体查询，无预处理器 |
| 字体 | 系统字体栈 | 不加载外部字体，零第三方请求 |
| Web 服务器 | Nginx | 监听 80 端口，静态文件直出 |
| 服务器 | 腾讯云轻量应用服务器 | Ubuntu 22.04 LTS，2 核 2G |
| 版本管理 | Git | 本地仓库，推送到 GitHub 公开仓库 |

## 目录结构

```text
.
├── index.html                  # 首屏
├── about.html                  # 关于我
├── projects.html               # 项目
├── skills.html                 # 我在学什么
├── courses.html                # 这学期在上的课
├── timeline.html               # 学习轨迹
├── reading.html                # 书与资源
├── certificates.html           # 证书与成就
├── site.html                   # 关于本站
├── contact.html                # 联系
├── style.css                   # 样式：配色、布局、响应式
├── images/                     # 证书图片
├── deploy/
│   ├── nginx-mysite.conf       # 服务器上的 Nginx 站点配置
│   └── post-receive            # git 自动部署钩子（可选）
├── docs/
│   └── 部署手册.md              # 从买服务器到上线的完整步骤
├── README.md
├── .gitignore
└── .gitattributes
```

## 本地预览

直接双击 `index.html` 用浏览器打开即可，不需要安装任何环境。

## 部署说明

```bash
# 1. 上传页面文件
scp -r *.html style.css images ubuntu@服务器公网IP:/var/www/mysite/

# 2. 首次部署：上传并启用 Nginx 站点配置
scp deploy/nginx-mysite.conf ubuntu@服务器公网IP:/tmp/
ssh ubuntu@服务器公网IP
sudo mv /tmp/nginx-mysite.conf /etc/nginx/sites-available/mysite
sudo ln -sf /etc/nginx/sites-available/mysite /etc/nginx/sites-enabled/mysite
sudo rm -f /etc/nginx/sites-enabled/default
sudo nginx -t && sudo systemctl reload nginx

# 3. 浏览器访问 http://服务器公网IP
```

完整步骤、排错方法见 [docs/部署手册.md](docs/部署手册.md)。

## 修改内容

个人信息分散在 10 个页面里，用编辑器的「在文件中查找」全局搜索即可修改：

- `向彦玲`：姓名（导航、首屏、页脚、页面标题）
- `四川传媒学院`：学校
- `成都市`：城市
- `2467115816@qq.com`：邮箱

配色和字号在 `style.css` 顶部的 `:root` 变量里改。
