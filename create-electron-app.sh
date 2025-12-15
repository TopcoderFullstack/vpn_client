#!/bin/bash

# ============================================================================
# Electron + React + TypeScript + TailwindCSS + shadcn/ui 项目创建脚本
#
# 功能说明:
# - 自动创建完整的 Electron 桌面应用项目结构
# - 配置所有必要的 TypeScript、Vite、TailwindCSS 配置文件
# - 安装最新版本的所有依赖包
# - 避免常见的配置错误(如 .mjs 路径、PostCSS、CSP 等)
#
# 使用方法: ./create-electron-app.sh <项目名称>
# ============================================================================

set -e  # 遇到错误立即退出

# ============================================================================
# 终端输出颜色配置
# ============================================================================
RED='\033[0;31m'      # 红色 - 用于错误信息
GREEN='\033[0;32m'    # 绿色 - 用于成功信息
YELLOW='\033[1;33m'   # 黄色 - 用于警告信息
NC='\033[0m'          # 无颜色 - 重置颜色

# ============================================================================
# 辅助函数: 打印彩色输出
# ============================================================================
print_info() {
    echo -e "${GREEN}[INFO]${NC} $1"
}

print_error() {
    echo -e "${RED}[ERROR]${NC} $1"
}

print_warning() {
    echo -e "${YELLOW}[WARNING]${NC} $1"
}

# ============================================================================
# 检查命令行参数
# ============================================================================
if [ -z "$1" ]; then
    print_error "Please provide project name"
    echo "Usage: ./create-electron-app.sh <project-name>"
    exit 1
fi

PROJECT_NAME=$1

# ============================================================================
# 检查必要的依赖工具
# ============================================================================
print_info "Checking dependencies..."

if ! command -v bun &> /dev/null; then
    print_error "bun is not installed. Please install it first: https://bun.sh"
    exit 1
fi

if ! command -v git &> /dev/null; then
    print_warning "git is not installed. Will skip git initialization."
    GIT_AVAILABLE=false
else
    GIT_AVAILABLE=true
fi

# ============================================================================
# 创建项目目录结构
# ============================================================================
print_info "Creating project directory: $PROJECT_NAME"
mkdir -p "$PROJECT_NAME"
cd "$PROJECT_NAME"

print_info "Creating directory structure..."
mkdir -p src/main                      # 主进程目录
mkdir -p src/preload                   # 预加载脚本目录
mkdir -p src/renderer/src/components/ui  # UI 组件目录
mkdir -p src/renderer/src/lib          # 工具函数目录

# ============================================================================
# 创建 package.json
# 关键点:
# - "type": "module" 会导致编译输出为 .mjs 文件
# - 所有依赖使用 "latest" 以获取最新版本
# - 包含 @tailwindcss/postcss (Tailwind v4 必需)
# ============================================================================
print_info "Creating package.json..."
cat > package.json << 'EOF'
{
  "name": "electron-app",
  "version": "1.0.0",
  "main": "./out/main/index.js",
  "type": "module",
  "private": true,
  "scripts": {
    "dev": "electron-vite dev",
    "build": "electron-vite build",
    "preview": "electron-vite preview"
  },
  "devDependencies": {
    "@electron-toolkit/tsconfig": "latest",
    "@tailwindcss/postcss": "latest",
    "@types/bun": "latest",
    "@types/node": "latest",
    "@types/react": "latest",
    "@types/react-dom": "latest",
    "@vitejs/plugin-react": "latest",
    "autoprefixer": "latest",
    "postcss": "latest",
    "tailwindcss": "latest"
  },
  "peerDependencies": {
    "typescript": "latest"
  },
  "dependencies": {
    "@electron-toolkit/preload": "latest",
    "@electron-toolkit/utils": "latest",
    "clsx": "latest",
    "electron": "latest",
    "electron-vite": "latest",
    "react": "latest",
    "react-dom": "latest",
    "tailwind-merge": "latest",
    "vite": "latest",
    "zustand": "latest"
  }
}
EOF

# 将 package.json 中的默认名称替换为用户指定的项目名称
sed -i '' "s/\"electron-app\"/\"$PROJECT_NAME\"/" package.json

# ============================================================================
# 安装依赖包
# 这一步会下载并安装所有在 package.json 中声明的依赖
# ============================================================================
print_info "Installing dependencies (this may take a few minutes)..."
bun install

# ============================================================================
# 创建 TypeScript 配置文件
# 需要三个配置文件:
# - tsconfig.json: 主配置,用于所有 TypeScript 文件
# - tsconfig.node.json: 用于 Node.js 环境(主进程、Vite配置)
# - tsconfig.web.json: 用于浏览器环境(渲染进程、预加载脚本)
# ============================================================================
print_info "Creating TypeScript configurations..."

# tsconfig.json - 主 TypeScript 配置
cat > tsconfig.json << 'EOF'
{
  "extends": "@electron-toolkit/tsconfig/tsconfig.json",
  "compilerOptions": {
    "jsx": "react-jsx"
  },
  "include": ["src/**/*"],
  "references": [
    {
      "path": "./tsconfig.node.json"
    }
  ]
}
EOF

# tsconfig.node.json - Node.js 环境配置(主进程和构建脚本)
cat > tsconfig.node.json << 'EOF'
{
  "extends": "@electron-toolkit/tsconfig/tsconfig.node.json",
  "compilerOptions": {
    "composite": true,
    "types": ["node"]
  },
  "include": ["electron.vite.config.ts"]
}
EOF

# tsconfig.web.json - 浏览器环境配置(渲染进程)
# 包含路径别名,方便在代码中使用 @ 简化导入路径
cat > tsconfig.web.json << 'EOF'
{
  "extends": "@electron-toolkit/tsconfig/tsconfig.web.json",
  "compilerOptions": {
    "composite": true,
    "baseUrl": ".",
    "paths": {
      "@/*": ["./src/renderer/src/*"],
      "@/components/*": ["./src/renderer/src/components/*"],
      "@/lib/*": ["./src/renderer/src/lib/*"]
    }
  },
  "include": ["src/renderer/src/**/*", "src/preload/**/*"]
}
EOF

# ============================================================================
# 创建 Vite 配置文件
# electron-vite 为 Electron 的三个进程提供独立的构建配置
# ============================================================================
print_info "Creating Vite config..."
cat > electron.vite.config.ts << 'EOF'
import { defineConfig } from 'electron-vite'
import react from '@vitejs/plugin-react'
import { resolve } from 'path'

export default defineConfig({
  main: {
    build: {
      outDir: 'out/main'
    }
  },
  preload: {
    build: {
      outDir: 'out/preload'
    }
  },
  renderer: {
    resolve: {
      alias: {
        '@': resolve('src/renderer/src'),
        '@/components': resolve('src/renderer/src/components'),
        '@/lib': resolve('src/renderer/src/lib')
      }
    },
    plugins: [react()],
    build: {
      outDir: 'out/renderer'
    }
  }
})
EOF

# ============================================================================
# 创建 PostCSS 配置文件 (关键配置!)
# Tailwind CSS v4 必须使用 @tailwindcss/postcss 插件才能正常工作
# 如果缺少这个文件,Tailwind 样式将无法被编译
# ============================================================================
print_info "Creating PostCSS config (CRITICAL for Tailwind v4)..."
cat > postcss.config.js << 'EOF'
export default {
  plugins: {
    '@tailwindcss/postcss': {}
  }
}
EOF

# ============================================================================
# 创建 Electron 主进程文件
# 关键修复: preload 路径使用 '../preload/index.mjs' 而非 '.js'
# 原因: package.json 中 "type": "module" 导致编译输出为 .mjs 文件
# ============================================================================
print_info "Creating main process file..."
cat > src/main/index.ts << 'EOF'
import { app, BrowserWindow } from 'electron'
import { join } from 'path'
import { electronApp, optimizer, is } from '@electron-toolkit/utils'

function createWindow(): void {
  const mainWindow = new BrowserWindow({
    width: 900,
    height: 670,
    show: false,
    autoHideMenuBar: true,
    webPreferences: {
      preload: join(__dirname, '../preload/index.mjs'),
      sandbox: false
    }
  })

  mainWindow.on('ready-to-show', () => {
    mainWindow.show()
  })

  if (is.dev && process.env['ELECTRON_RENDERER_URL']) {
    mainWindow.loadURL(process.env['ELECTRON_RENDERER_URL'])
  } else {
    mainWindow.loadFile(join(__dirname, '../renderer/index.html'))
  }
}

app.whenReady().then(() => {
  electronApp.setAppUserModelId('com.electron.app')

  app.on('browser-window-created', (_, window) => {
    optimizer.watchWindowShortcuts(window)
  })

  createWindow()

  app.on('activate', function () {
    if (BrowserWindow.getAllWindows().length === 0) createWindow()
  })
})

app.on('window-all-closed', () => {
  if (process.platform !== 'darwin') {
    app.quit()
  }
})
EOF

# ============================================================================
# 创建预加载脚本
# 预加载脚本在渲染进程启动前执行,用于安全地暴露 Node.js API 给渲染进程
# 使用 contextBridge 确保安全隔离
# ============================================================================
print_info "Creating preload script..."
cat > src/preload/index.ts << 'EOF'
import { contextBridge } from 'electron'
import { electronAPI } from '@electron-toolkit/preload'

if (process.contextIsolated) {
  try {
    contextBridge.exposeInMainWorld('electron', electronAPI)
  } catch (error) {
    console.error(error)
  }
} else {
  window.electron = electronAPI
}
EOF

# 创建预加载脚本的 TypeScript 类型定义
# 让 TypeScript 知道 window.electron 的类型
cat > src/preload/index.d.ts << 'EOF'
import { ElectronAPI } from '@electron-toolkit/preload'

declare global {
  interface Window {
    electron: ElectronAPI
  }
}
EOF

# ============================================================================
# 创建渲染进程 HTML 文件
# 关键修复: 包含 Content-Security-Policy meta 标签
# CSP 防止 XSS 攻击,同时允许开发服务器连接(WebSocket/HTTP)
# ============================================================================
print_info "Creating renderer HTML (with CSP)..."
cat > src/renderer/index.html << 'EOF'
<!DOCTYPE html>
<html lang="en">
  <head>
    <meta charset="UTF-8" />
    <meta name="viewport" content="width=device-width, initial-scale=1.0" />
    <meta
      http-equiv="Content-Security-Policy"
      content="default-src 'self'; script-src 'self'; style-src 'self' 'unsafe-inline'; img-src 'self' data:; font-src 'self' data:; connect-src 'self' ws://localhost:* http://localhost:*"
    />
    <title>Electron App</title>
  </head>
  <body>
    <div id="root"></div>
    <script type="module" src="/src/main.tsx"></script>
  </body>
</html>
EOF

# Create renderer main.tsx
print_info "创建渲染进程入口文件..."
cat > src/renderer/src/main.tsx << 'EOF'
import React from 'react'
import ReactDOM from 'react-dom/client'
import App from './App'
import './index.css'

ReactDOM.createRoot(document.getElementById('root')!).render(
  <React.StrictMode>
    <App />
  </React.StrictMode>
)
EOF

# Create App component
print_info "创建 App 组件..."
cat > src/renderer/src/App.tsx << 'EOF'
export default function App() {
  return (
    <div className="container mx-auto p-6">
      <h1 className="text-2xl font-bold">Electron App</h1>
      <p className="mt-4 text-muted-foreground">
        Application is running successfully!
      </p>
      <div className="mt-6 p-4 border rounded-lg">
        <p className="text-sm">
          ✅ Electron + React + TypeScript + TailwindCSS
        </p>
      </div>
    </div>
  )
}
EOF

# Create Tailwind CSS (v4 syntax)
print_info "创建 Tailwind CSS 配置..."
cat > src/renderer/src/index.css << 'EOF'
@import "tailwindcss";

@layer base {
  :root {
    --background: 0 0% 100%;
    --foreground: 222.2 84% 4.9%;
    --card: 0 0% 100%;
    --card-foreground: 222.2 84% 4.9%;
    --popover: 0 0% 100%;
    --popover-foreground: 222.2 84% 4.9%;
    --primary: 222.2 47.4% 11.2%;
    --primary-foreground: 210 40% 98%;
    --secondary: 210 40% 96.1%;
    --secondary-foreground: 222.2 47.4% 11.2%;
    --muted: 210 40% 96.1%;
    --muted-foreground: 215.4 16.3% 46.9%;
    --accent: 210 40% 96.1%;
    --accent-foreground: 222.2 47.4% 11.2%;
    --destructive: 0 84.2% 60.2%;
    --destructive-foreground: 210 40% 98%;
    --border: 214.3 31.8% 91.4%;
    --input: 214.3 31.8% 91.4%;
    --ring: 222.2 84% 4.9%;
    --radius: 0.5rem;
  }

  .dark {
    --background: 222.2 84% 4.9%;
    --foreground: 210 40% 98%;
    --card: 222.2 84% 4.9%;
    --card-foreground: 210 40% 98%;
    --popover: 222.2 84% 4.9%;
    --popover-foreground: 210 40% 98%;
    --primary: 210 40% 98%;
    --primary-foreground: 222.2 47.4% 11.2%;
    --secondary: 217.2 32.6% 17.5%;
    --secondary-foreground: 210 40% 98%;
    --muted: 217.2 32.6% 17.5%;
    --muted-foreground: 215 20.2% 65.1%;
    --accent: 217.2 32.6% 17.5%;
    --accent-foreground: 210 40% 98%;
    --destructive: 0 62.8% 30.6%;
    --destructive-foreground: 210 40% 98%;
    --border: 217.2 32.6% 17.5%;
    --input: 217.2 32.6% 17.5%;
    --ring: 212.7 26.8% 83.9%;
  }
}

@layer base {
  * {
    border-color: hsl(var(--border));
  }
  body {
    background-color: hsl(var(--background));
    color: hsl(var(--foreground));
  }
}
EOF

# Create shadcn/ui utility
print_info "创建 shadcn/ui 工具函数..."
cat > src/renderer/src/lib/utils.ts << 'EOF'
import { type ClassValue, clsx } from "clsx"
import { twMerge } from "tailwind-merge"

export function cn(...inputs: ClassValue[]) {
  return twMerge(clsx(inputs))
}
EOF

# Create .gitignore
print_info "创建 .gitignore..."
cat > .gitignore << 'EOF'
# Dependencies
node_modules/
bun.lockb

# Build output
out/
dist/
*.js.map

# Environment
.env
.env.local

# OS
.DS_Store
Thumbs.db

# IDE
.vscode/
.idea/
*.swp
*.swo
*~

# Logs
logs/
*.log
npm-debug.log*
yarn-debug.log*
yarn-error.log*

# TypeScript
*.tsbuildinfo
EOF

# Initialize git repository
if [ "$GIT_AVAILABLE" = true ]; then
    print_info "初始化 Git 仓库..."
    git init
    git add .
    git commit -m "Initial commit: Electron + React + TypeScript + TailwindCSS"
fi

# Create README
print_info "创建 README.md..."
cat > README.md << EOF
# $PROJECT_NAME

Electron application built with React, TypeScript, and TailwindCSS.

## 技术栈

- **Electron**: 桌面应用框架
- **React**: UI 框架
- **TypeScript**: 类型安全
- **TailwindCSS v4**: 样式框架
- **Vite**: 构建工具
- **shadcn/ui**: UI 组件系统
- **Zustand**: 状态管理

## 开发

\`\`\`bash
# 安装依赖
bun install

# 启动开发服务器
bun run dev

# 构建应用
bun run build

# 预览构建
bun run preview
\`\`\`

## 项目结构

\`\`\`
├── src/
│   ├── main/           # 主进程
│   ├── preload/        # 预加载脚本
│   └── renderer/       # 渲染进程 (React)
│       └── src/
│           ├── components/  # React 组件
│           ├── lib/         # 工具函数
│           ├── App.tsx      # 主组件
│           ├── main.tsx     # 入口文件
│           └── index.css    # 样式
├── electron.vite.config.ts  # Vite 配置
├── tsconfig.json            # TypeScript 配置
└── package.json
\`\`\`

## 关键配置说明

### 1. ES Modules (.mjs)
- package.json 中 \`"type": "module"\` 导致编译输出为 .mjs
- src/main/index.ts 中预加载脚本路径使用 \`index.mjs\` 而非 \`index.js\`

### 2. Tailwind CSS v4
- 使用新的 \`@import "tailwindcss"\` 语法
- 需要 \`@tailwindcss/postcss\` 插件
- 配置在 postcss.config.js 中

### 3. Content Security Policy
- 在 index.html 中配置 CSP meta 标签
- 允许本地资源和开发服务器连接
- 防止 XSS 攻击

### 4. 路径别名
- \`@/*\`: src/renderer/src/*
- \`@/components/*\`: src/renderer/src/components/*
- \`@/lib/*\`: src/renderer/src/lib/*
EOF

print_info "✅ 项目创建完成!"
echo ""
print_info "接下来的步骤:"
echo "  1. cd $PROJECT_NAME"
echo "  2. bun run dev"
echo ""
print_info "享受开发吧! 🚀"
