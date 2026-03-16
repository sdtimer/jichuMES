# Cursor 使用手册 - 海外挤出MES系统项目

## 目录

1. [Cursor 简介](#cursor-简介)
2. [创建项目](#创建项目)
3. [编写开发文档](#编写开发文档)
4. [预览和编辑 Markdown 文档](#预览和编辑-markdown-文档)
5. [AI 辅助开发](#ai-辅助开发)
6. [项目管理技巧](#项目管理技巧)
7. [常见问题](#常见问题)

---

## Cursor 简介

**Cursor** 是一款基于 VS Code 的智能 AI 代码编辑器，集成了强大的 AI 能力，能够帮助开发者更高效地编写代码和文档。

### 主要特性

- ✨ **AI 代码补全**：智能代码建议和自动补全
- 🤖 **AI 对话助手**：通过自然语言与 AI 交流，快速解决问题
- 📝 **智能文档编写**：AI 辅助编写和优化技术文档
- 🔍 **代码理解**：AI 帮助理解代码逻辑和项目结构
- 🛠️ **重构建议**：智能代码优化和重构建议

### 下载与安装

1. 访问官网：[https://cursor.sh/](https://cursor.sh/)
2. 下载适合你操作系统的版本（Windows/macOS/Linux）
3. 安装并启动 Cursor
4. 登录或注册账号以使用 AI 功能

---

## 创建项目

### 方式一：在 Cursor 中创建新项目

#### 1. 打开 Cursor

启动 Cursor 应用程序。

#### 2. 创建新项目文件夹

**方法 A：通过菜单**
```
File → Open Folder... → 选择或创建项目文件夹
```

**方法 B：通过快捷键**
- macOS: `Cmd + O`
- Windows/Linux: `Ctrl + O`

#### 3. 初始化项目结构

在 Cursor 中打开终端（快捷键：`` Ctrl + ` ``），执行以下命令：

```bash
# 创建项目目录结构
mkdir -p docs/{基础版,高级版}
mkdir -p reseach
mkdir -p src/{backend,frontend}

# 创建 README 文件
touch README.md
```

### 方式二：打开现有项目

#### 1. 打开项目文件夹

```
File → Open Folder... → 选择"挤出MES系统"文件夹
```

#### 2. 项目文件结构

打开后，你会看到以下项目结构：

```
挤出MES系统/
├── docs/                          # 文档目录
│   ├── 00-文档总览.md             # 文档导航
│   ├── 01-海外挤出MES概要设计.md
│   ├── 02-数据库设计.md
│   ├── 03-核心业务场景逻辑.md
│   ├── 04-API与状态机设计.md
│   ├── 05-系统测试文档.md
│   ├── Cursor使用手册.md          # 本文档
│   ├── 基础版/
│   └── 高级版/
├── reseach/                       # 研究资料
├── src/                           # 源代码（待创建）
│   ├── backend/                   # 后端代码
│   └── frontend/                  # 前端代码
└── README.md                      # 项目说明
```

### 方式三：使用 Git 克隆项目

如果项目托管在 Git 仓库，可以通过以下方式克隆：

#### 1. 在 Cursor 中打开终端

快捷键：`` Ctrl + ` ``

#### 2. 克隆项目

```bash
# 克隆项目（替换为实际的仓库地址）
git clone https://github.com/your-org/extrusion-mes.git

# 进入项目目录
cd extrusion-mes
```

#### 3. 在 Cursor 中打开

```
File → Open Folder... → 选择克隆的项目文件夹
```

---

## 编写开发文档

### 1. 创建新文档

#### 方法 A：通过侧边栏

1. 在左侧文件浏览器中，右键点击 `docs` 文件夹
2. 选择 `New File`
3. 输入文件名，例如：`06-部署运维手册.md`
4. 按 `Enter` 确认

#### 方法 B：通过快捷键

1. `Cmd + N` (macOS) 或 `Ctrl + N` (Windows/Linux) 创建新文件
2. `Cmd + S` (macOS) 或 `Ctrl + S` (Windows/Linux) 保存
3. 输入文件路径：`docs/06-部署运维手册.md`

#### 方法 C：通过终端

```bash
# 创建新文档
touch docs/06-部署运维手册.md

# 创建并用 Cursor 打开
code docs/06-部署运维手册.md
```

### 2. Markdown 文档编写规范

#### 基本结构

```markdown
# 文档标题

## 目录

- [章节1](#章节1)
- [章节2](#章节2)

## 章节1

### 1.1 子章节

内容...

## 章节2

### 2.1 子章节

内容...
```

#### 常用 Markdown 语法

**1. 标题**

```markdown
# 一级标题
## 二级标题
### 三级标题
#### 四级标题
```

**2. 文本样式**

```markdown
**粗体文本**
*斜体文本*
~~删除线~~
`行内代码`
```

**3. 列表**

```markdown
# 无序列表
- 项目1
- 项目2
  - 子项目2.1
  - 子项目2.2

# 有序列表
1. 第一项
2. 第二项
3. 第三项
```

**4. 链接和图片**

```markdown
[链接文本](https://example.com)
![图片描述](./images/diagram.png)
```

**5. 表格**

```markdown
| 列1 | 列2 | 列3 |
|-----|-----|-----|
| 数据1 | 数据2 | 数据3 |
| 数据4 | 数据5 | 数据6 |
```

**6. 代码块**

````markdown
```javascript
function hello() {
  console.log("Hello, World!");
}
```

```sql
SELECT * FROM users WHERE status = 'active';
```
````

**7. 引用**

```markdown
> 这是一段引用文本
> 可以多行显示
```

**8. 分隔线**

```markdown
---
```

### 3. 使用 AI 辅助编写文档

#### 方法 A：使用 Cursor Chat

1. 打开 Chat 面板：`Cmd + L` (macOS) 或 `Ctrl + L` (Windows/Linux)
2. 输入提示词，例如：

```
请帮我编写一份系统部署运维手册，包括：
1. 环境准备
2. 系统安装
3. 配置说明
4. 启动和停止
5. 日常维护
6. 故障排查
```

3. AI 会生成文档内容，你可以复制到文档中
4. 进一步优化：选中内容，按 `Cmd + K`，输入修改要求

#### 方法 B：使用 Inline Edit（快捷键 `Cmd + K`）

1. 在文档中输入简要内容或注释
2. 选中该内容
3. 按 `Cmd + K` (macOS) 或 `Ctrl + K` (Windows/Linux)
4. 输入指令，例如：
   ```
   扩展成详细的部署步骤说明
   ```
5. AI 会在原位置生成详细内容

#### 方法 C：使用 Cursor Composer（多文件编辑）

1. 打开 Composer：`Cmd + Shift + I` (macOS) 或 `Ctrl + Shift + I` (Windows/Linux)
2. 输入任务，例如：
   ```
   创建系统测试文档，包括功能测试、性能测试和安全测试章节
   ```
3. AI 会创建或编辑多个相关文件

### 4. 文档模板示例

#### 技术设计文档模板

```markdown
# [文档标题]

## 1. 概述

### 1.1 背景
### 1.2 目标
### 1.3 范围

## 2. 系统架构

### 2.1 总体架构
### 2.2 技术栈
### 2.3 模块划分

## 3. 详细设计

### 3.1 [模块1]
#### 3.1.1 功能描述
#### 3.1.2 接口设计
#### 3.1.3 数据结构

### 3.2 [模块2]
#### 3.2.1 功能描述
#### 3.2.2 接口设计
#### 3.2.3 数据结构

## 4. 数据库设计

### 4.1 ER图
### 4.2 表结构

## 5. 接口设计

### 5.1 API列表
### 5.2 接口详情

## 6. 部署方案

### 6.1 部署架构
### 6.2 环境要求
### 6.3 部署步骤

## 7. 附录

### 7.1 术语表
### 7.2 参考资料
```

---

## 预览和编辑 Markdown 文档

### 1. 预览 Markdown

#### 方法 A：侧边预览（推荐）

1. 打开 Markdown 文件
2. 按快捷键：`Cmd + Shift + V` (macOS) 或 `Ctrl + Shift + V` (Windows/Linux)
3. 或右键点击编辑器，选择 `Open Preview to the Side`
4. 此时会在右侧打开预览窗口，左侧编辑，右侧实时预览

#### 方法 B：全屏预览

1. 打开 Markdown 文件
2. 按快捷键：`Cmd + K V` (macOS) 或 `Ctrl + K V` (Windows/Linux)
3. 预览会在新标签页中打开

#### 方法 C：通过命令面板

1. 按 `Cmd + Shift + P` (macOS) 或 `Ctrl + Shift + P` (Windows/Linux)
2. 输入 `Markdown: Open Preview`
3. 选择预览方式（侧边或全屏）

### 2. Markdown 编辑技巧

#### 自动格式化

1. 安装 Markdown 扩展（推荐）：
   - `Markdown All in One`
   - `Markdown Preview Enhanced`

2. 格式化快捷键：
   - macOS: `Shift + Option + F`
   - Windows/Linux: `Shift + Alt + F`

#### 快捷输入

**1. 表格快速创建**

输入 `|` 后，Cursor 会自动提示表格模板：

```markdown
| 列1 | 列2 |
|-----|-----|
|     |     |
```

**2. 代码块快速创建**

输入 ``` 后自动补全：

````markdown
```语言
代码内容
```
````

**3. 链接快速创建**

选中文本，按 `Cmd + K`，输入 URL 即可转换为链接。

### 3. 导出 Markdown 文档

#### 导出为 PDF

1. 安装 `Markdown PDF` 扩展
2. 打开 Markdown 文件
3. 按 `Cmd + Shift + P`，输入 `Markdown PDF: Export (pdf)`
4. 选择保存位置

#### 导出为 HTML

1. 安装 `Markdown Preview Enhanced` 扩展
2. 右键预览窗口
3. 选择 `HTML` → `HTML (offline)`
4. 保存 HTML 文件

### 4. Markdown 预览增强

#### 安装 Markdown Preview Enhanced

1. 打开扩展面板：`Cmd + Shift + X`
2. 搜索 `Markdown Preview Enhanced`
3. 点击 `Install`

#### 功能特性

- ✅ 支持流程图（Mermaid）
- ✅ 支持数学公式（LaTeX）
- ✅ 支持 TOC（目录）自动生成
- ✅ 支持导出多种格式
- ✅ 自定义 CSS 样式

#### 流程图示例（Mermaid）

````markdown
```mermaid
graph TD
    A[开始] --> B{判断}
    B -->|是| C[执行A]
    B -->|否| D[执行B]
    C --> E[结束]
    D --> E
```
````

#### 数学公式示例

```markdown
行内公式：$E = mc^2$

块级公式：
$$
\sum_{i=1}^{n} x_i = x_1 + x_2 + \cdots + x_n
$$
```

### 5. 文档链接跳转

#### 内部链接

```markdown
# 章节1

[跳转到章节2](#章节2)

# 章节2

内容...
```

在预览模式下，点击链接即可跳转。

#### 文件间链接

```markdown
查看 [数据库设计文档](./02-数据库设计.md)
```

在 Cursor 中，按住 `Cmd` (macOS) 或 `Ctrl` (Windows) 点击链接，即可打开文件。

---

## AI 辅助开发

### 1. Cursor Chat（对话模式）

#### 打开 Chat

快捷键：`Cmd + L` (macOS) 或 `Ctrl + L` (Windows/Linux)

#### 使用场景

**1. 代码生成**

```
请用 Spring Boot 创建一个 RESTful API，包含用户的增删改查功能
```

**2. 代码解释**

选中代码，打开 Chat，输入：
```
解释这段代码的功能
```

**3. 代码优化**

```
优化这个函数的性能
```

**4. Bug 修复**

```
这段代码有什么问题？如何修复？
```

**5. 文档生成**

```
为这个类生成 JavaDoc 文档
```

#### @ 符号引用功能

在 Chat 中使用 `@` 可以引用：

- `@Workspace`：引用整个工作区
- `@Docs`：引用文档
- `@Web`：搜索网络资料
- `@文件名`：引用特定文件
- `@代码`：引用选中的代码

示例：

```
@02-数据库设计.md 根据这个数据库设计，生成 MyBatis 的 Mapper XML 文件
```

### 2. Inline Edit（快速编辑）

#### 使用方法

1. 选中代码或文本
2. 按 `Cmd + K` (macOS) 或 `Ctrl + K` (Windows/Linux)
3. 输入修改指令
4. AI 会直接在原位置生成或修改代码

#### 常用指令

```
添加注释
添加错误处理
优化性能
重构成更简洁的代码
转换成 TypeScript
添加单元测试
```

### 3. Cursor Composer（多文件编辑）

#### 打开 Composer

快捷键：`Cmd + Shift + I` (macOS) 或 `Ctrl + Shift + I` (Windows/Linux)

#### 使用场景

**1. 创建完整功能模块**

```
创建一个用户管理模块，包括：
1. User 实体类
2. UserMapper 接口
3. UserService 服务类
4. UserController 控制器
5. 单元测试
```

**2. 跨文件重构**

```
将所有硬编码的配置项提取到配置文件中
```

**3. 批量文档生成**

```
为 src/backend 目录下的所有 Java 类生成 API 文档
```

### 4. 代码补全

#### Tab 自动补全

- 输入代码时，Cursor 会智能提示
- 按 `Tab` 接受建议
- 按 `Esc` 忽略建议

#### 多行代码生成

1. 编写注释描述功能
2. 按 `Enter`
3. Cursor 会自动生成代码

示例：

```java
// 创建一个方法，根据订单ID查询订单详情，包括订单项和客户信息
// [按 Enter，AI 自动生成完整方法]
```

---

## 项目管理技巧

### 1. 多文件管理

#### 快速切换文件

- `Cmd + P` (macOS) 或 `Ctrl + P` (Windows/Linux)：快速打开文件
- 输入文件名，按 `Enter` 打开

#### 分屏编辑

- 拖拽文件标签到编辑器边缘，可以分屏
- 或右键文件标签，选择 `Split Right` 或 `Split Down`

#### 文件夹折叠

- 在左侧文件浏览器中，点击文件夹前的箭头可以折叠/展开
- 保持界面整洁

### 2. 搜索功能

#### 全局搜索

- `Cmd + Shift + F` (macOS) 或 `Ctrl + Shift + F` (Windows/Linux)
- 可搜索整个项目中的文本

#### 文件内搜索

- `Cmd + F` (macOS) 或 `Ctrl + F` (Windows/Linux)
- 当前文件内搜索

#### 搜索并替换

- `Cmd + H` (macOS) 或 `Ctrl + H` (Windows/Linux)
- 支持正则表达式

### 3. Git 集成

#### 初始化 Git

在终端中执行：

```bash
git init
git add .
git commit -m "Initial commit"
```

#### 查看更改

- 点击左侧的 Source Control 图标（或 `Ctrl + Shift + G`）
- 查看文件更改、暂存和提交

#### 提交更改

1. 在 Source Control 面板中，暂存更改
2. 输入提交信息
3. 点击 `Commit` 或按 `Cmd + Enter`

#### 推送到远程仓库

```bash
git remote add origin https://github.com/your-org/extrusion-mes.git
git push -u origin main
```

### 4. 工作区管理

#### 保存工作区

```
File → Save Workspace As... → 保存为 .code-workspace 文件
```

#### 打开工作区

```
File → Open Workspace from File... → 选择 .code-workspace 文件
```

### 5. 快捷键速查

| 功能 | macOS | Windows/Linux |
|------|-------|---------------|
| 打开命令面板 | `Cmd + Shift + P` | `Ctrl + Shift + P` |
| 快速打开文件 | `Cmd + P` | `Ctrl + P` |
| 保存文件 | `Cmd + S` | `Ctrl + S` |
| 关闭文件 | `Cmd + W` | `Ctrl + W` |
| 打开终端 | `Ctrl + `` ` | `Ctrl + `` ` |
| Chat | `Cmd + L` | `Ctrl + L` |
| Inline Edit | `Cmd + K` | `Ctrl + K` |
| Composer | `Cmd + Shift + I` | `Ctrl + Shift + I` |
| Markdown 预览 | `Cmd + Shift + V` | `Ctrl + Shift + V` |
| 全局搜索 | `Cmd + Shift + F` | `Ctrl + Shift + F` |
| 格式化代码 | `Shift + Option + F` | `Shift + Alt + F` |

---

## 常见问题

### 1. Cursor 和 VS Code 有什么区别？

**Cursor** 是基于 VS Code 开发的，保留了 VS Code 的所有功能，并增强了 AI 能力：

- ✅ 所有 VS Code 扩展都可以在 Cursor 中使用
- ✅ 快捷键和界面布局完全相同
- ✅ 额外提供强大的 AI 代码生成和对话功能

### 2. 如何切换 AI 模型？

1. 点击右下角的模型选择器
2. 可选择：
   - GPT-4（更智能，适合复杂任务）
   - GPT-3.5-Turbo（更快速，适合简单任务）
   - Claude（Anthropic 的模型，代码能力强）

### 3. Markdown 预览乱码怎么办？

1. 确认文件编码为 UTF-8：
   - 点击右下角的编码显示
   - 选择 `Save with Encoding`
   - 选择 `UTF-8`

2. 安装 `Markdown All in One` 扩展

### 4. 如何提高 AI 生成质量？

**提示词技巧**：

- ✅ 清晰描述需求
- ✅ 提供上下文（使用 @ 引用文件）
- ✅ 分步骤描述
- ✅ 提供示例

示例：

```
基于 @02-数据库设计.md 中的 mes_workshop 表，
生成完整的 Spring Boot CRUD 代码，包括：
1. 实体类（使用 Lombok）
2. Mapper 接口（使用 MyBatis-Plus）
3. Service 接口和实现类
4. Controller（RESTful 风格）
5. 包含参数校验和异常处理
```

### 5. 如何导入 VS Code 的配置？

Cursor 会自动尝试导入 VS Code 的配置，也可以手动导入：

1. `Cmd + Shift + P` 打开命令面板
2. 输入 `Settings: Open Settings (JSON)`
3. 复制 VS Code 的 settings.json 内容到 Cursor

### 6. Markdown 图片无法显示？

**相对路径问题**：

```markdown
# 错误（绝对路径）
![图片](/Users/timer/Documents/image.png)

# 正确（相对路径）
![图片](../images/image.png)
```

**解决方案**：

1. 在项目中创建 `images` 文件夹
2. 将图片放入该文件夹
3. 使用相对路径引用

### 7. 如何自定义 Markdown 样式？

1. 安装 `Markdown Preview Enhanced` 扩展
2. 打开设置：`Cmd + ,`
3. 搜索 `Markdown Preview Enhanced`
4. 自定义 CSS 样式

---

## 实战案例：创建技术文档

### 场景：为 MES 系统创建"系统操作手册"

#### 步骤 1：创建文档

```bash
touch docs/07-系统操作手册.md
```

#### 步骤 2：使用 AI 生成大纲

1. 打开 Chat：`Cmd + L`
2. 输入提示：

```
@00-文档总览.md @01-海外挤出MES概要设计.md 
基于这两个文档，创建一份"系统操作手册"大纲，面向终端用户，
包括登录、订单管理、工单管理、报工操作等章节。
```

3. AI 生成大纲后，复制到文档中

#### 步骤 3：逐章节完善内容

选中每个章节标题，按 `Cmd + K`，输入：

```
扩展成详细的操作步骤，包括截图占位符和注意事项
```

#### 步骤 4：预览和调整

1. 按 `Cmd + Shift + V` 打开预览
2. 检查格式和内容
3. 使用 `Cmd + K` 进行局部调整

#### 步骤 5：添加图片

1. 截取系统界面
2. 保存到 `docs/images/` 目录
3. 在文档中引用：

```markdown
![登录界面](./images/login-screen.png)
```

#### 步骤 6：导出 PDF

1. `Cmd + Shift + P`
2. 输入 `Markdown PDF: Export (pdf)`
3. 保存 PDF 文件

---

## 附录

### A. 推荐扩展

#### Markdown 相关

- **Markdown All in One**：完整的 Markdown 支持
- **Markdown Preview Enhanced**：增强的预览功能
- **Markdown PDF**：导出 PDF
- **markdownlint**：Markdown 格式检查

#### 开发相关

- **Chinese (Simplified) Language Pack**：中文语言包
- **GitLens**：增强的 Git 功能
- **Todo Tree**：TODO 注释高亮
- **Better Comments**：彩色注释
- **Prettier**：代码格式化

#### 主题和图标

- **One Dark Pro**：流行的深色主题
- **Material Icon Theme**：Material 风格图标

### B. 配置文件示例

#### settings.json（Cursor 配置）

```json
{
  "editor.fontSize": 14,
  "editor.lineHeight": 24,
  "editor.tabSize": 2,
  "editor.formatOnSave": true,
  "files.autoSave": "afterDelay",
  "files.autoSaveDelay": 1000,
  "markdown.preview.fontSize": 14,
  "markdown.preview.lineHeight": 1.6,
  "[markdown]": {
    "editor.wordWrap": "on",
    "editor.quickSuggestions": {
      "comments": "off",
      "strings": "off",
      "other": "off"
    }
  }
}
```

### C. 参考资源

- **Cursor 官网**：https://cursor.sh/
- **Cursor 文档**：https://cursor.sh/docs
- **Markdown 教程**：https://www.markdownguide.org/
- **Mermaid 流程图**：https://mermaid.js.org/
- **VS Code 文档**：https://code.visualstudio.com/docs

---

## 结语

通过本手册，你应该已经掌握了使用 Cursor 创建项目、编写和预览 Markdown 文档的基本技能。

**核心要点**：

1. ✅ 使用 `Cmd + L` 进行 AI 对话
2. ✅ 使用 `Cmd + K` 快速编辑
3. ✅ 使用 `Cmd + Shift + V` 预览 Markdown
4. ✅ 使用 `@` 符号引用文件和文档
5. ✅ 善用 AI 提高文档编写效率

**下一步**：

- 📖 阅读其他技术文档，深入了解系统设计
- 💻 开始编写代码，使用 AI 辅助开发
- 🚀 持续优化文档，保持项目文档完整性

如有问题，欢迎在团队中交流讨论！

---

**编制人**：MES 开发团队  
**最后更新**：2026年2月10日  
**版本**：V1.0
