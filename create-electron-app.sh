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
mkdir -p src/renderer/src/hooks        # 自定义 Hooks 目录
mkdir -p src/renderer/src/stores       # 状态管理目录
mkdir -p src/renderer/src/types        # 类型定义目录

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
    "class-variance-authority": "latest",
    "clsx": "latest",
    "electron": "latest",
    "electron-vite": "latest",
    "lucide-react": "latest",
    "react": "latest",
    "react-dom": "latest",
    "tailwind-merge": "latest",
    "tw-animate-css": "latest",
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
        '@/lib': resolve('src/renderer/src/lib'),
        '@/hooks': resolve('src/renderer/src/hooks'),
        '@/stores': resolve('src/renderer/src/stores'),
        '@/types': resolve('src/renderer/src/types')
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
import { Button } from '@/components/ui/button'
import {
  Card,
  CardContent,
  CardDescription,
  CardFooter,
  CardHeader,
  CardTitle
} from '@/components/ui/card'
import { Badge } from '@/components/ui/badge'
import { Separator } from '@/components/ui/separator'

export default function App() {
  return (
    <div className="min-h-screen bg-background text-foreground p-8">
      <div className="max-w-4xl mx-auto">
        {/* Header Section */}
        <div className="mb-8">
          <h1 className="text-4xl font-bold tracking-tight mb-2">
            Electron + React + TypeScript
          </h1>
          <p className="text-lg text-muted-foreground">
            A modern desktop application with shadcn/ui
          </p>
        </div>

        {/* Technology Stack Card */}
        <Card className="mb-6">
          <CardHeader>
            <CardTitle>Technology Stack</CardTitle>
            <CardDescription>
              Built with cutting-edge web technologies
            </CardDescription>
          </CardHeader>
          <CardContent>
            <div className="flex flex-wrap gap-2">
              <Badge variant="default">Electron 39</Badge>
              <Badge variant="secondary">React 19</Badge>
              <Badge variant="secondary">TypeScript</Badge>
              <Badge variant="secondary">Vite 7</Badge>
              <Badge variant="secondary">TailwindCSS v4</Badge>
              <Badge variant="secondary">shadcn/ui</Badge>
              <Badge variant="outline">Zustand</Badge>
            </div>
          </CardContent>
        </Card>

        {/* Features Card */}
        <Card className="mb-6">
          <CardHeader>
            <CardTitle>Key Features</CardTitle>
            <CardDescription>
              Everything you need to build a modern desktop app
            </CardDescription>
          </CardHeader>
          <CardContent className="space-y-4">
            <div className="flex items-start gap-3">
              <div className="flex h-8 w-8 shrink-0 items-center justify-center rounded-md bg-primary text-primary-foreground font-semibold">
                1
              </div>
              <div className="flex-1">
                <h4 className="font-medium mb-1">ES Modules Support</h4>
                <p className="text-sm text-muted-foreground">
                  Properly configured with .mjs handling for modern JavaScript
                </p>
              </div>
            </div>

            <Separator />

            <div className="flex items-start gap-3">
              <div className="flex h-8 w-8 shrink-0 items-center justify-center rounded-md bg-primary text-primary-foreground font-semibold">
                2
              </div>
              <div className="flex-1">
                <h4 className="font-medium mb-1">Security First</h4>
                <p className="text-sm text-muted-foreground">
                  Content Security Policy configured to prevent XSS attacks
                </p>
              </div>
            </div>

            <Separator />

            <div className="flex items-start gap-3">
              <div className="flex h-8 w-8 shrink-0 items-center justify-center rounded-md bg-primary text-primary-foreground font-semibold">
                3
              </div>
              <div className="flex-1">
                <h4 className="font-medium mb-1">Hot Module Replacement</h4>
                <p className="text-sm text-muted-foreground">
                  Fast refresh during development with Vite's HMR
                </p>
              </div>
            </div>

            <Separator />

            <div className="flex items-start gap-3">
              <div className="flex h-8 w-8 shrink-0 items-center justify-center rounded-md bg-primary text-primary-foreground font-semibold">
                4
              </div>
              <div className="flex-1">
                <h4 className="font-medium mb-1">Beautiful UI Components</h4>
                <p className="text-sm text-muted-foreground">
                  Complete shadcn/ui component library ready to use
                </p>
              </div>
            </div>
          </CardContent>
          <CardFooter className="flex justify-between">
            <Button variant="outline">Learn More</Button>
            <Button>Get Started</Button>
          </CardFooter>
        </Card>

        {/* Quick Actions */}
        <Card>
          <CardHeader>
            <CardTitle>Quick Actions</CardTitle>
          </CardHeader>
          <CardContent>
            <div className="flex flex-wrap gap-2">
              <Button variant="default">Open File</Button>
              <Button variant="secondary">Settings</Button>
              <Button variant="outline">About</Button>
              <Button variant="ghost">Help</Button>
            </div>
          </CardContent>
        </Card>
      </div>
    </div>
  )
}
EOF

# Create Tailwind CSS (v4 + shadcn/ui syntax)
print_info "创建 Tailwind CSS 配置..."
cat > src/renderer/src/index.css << 'EOF'
@import "tailwindcss";
@import "tw-animate-css";

@custom-variant dark (&:is(.dark *));

:root {
  --background: oklch(1 0 0);
  --foreground: oklch(0.145 0 0);
  --card: oklch(1 0 0);
  --card-foreground: oklch(0.145 0 0);
  --popover: oklch(1 0 0);
  --popover-foreground: oklch(0.145 0 0);
  --primary: oklch(0.205 0 0);
  --primary-foreground: oklch(0.985 0 0);
  --secondary: oklch(0.97 0 0);
  --secondary-foreground: oklch(0.205 0 0);
  --muted: oklch(0.97 0 0);
  --muted-foreground: oklch(0.556 0 0);
  --accent: oklch(0.97 0 0);
  --accent-foreground: oklch(0.205 0 0);
  --destructive: oklch(0.577 0.245 27.325);
  --destructive-foreground: oklch(0.577 0.245 27.325);
  --border: oklch(0.922 0 0);
  --input: oklch(0.922 0 0);
  --ring: oklch(0.708 0 0);
  --chart-1: oklch(0.646 0.222 41.116);
  --chart-2: oklch(0.6 0.118 184.704);
  --chart-3: oklch(0.398 0.07 227.392);
  --chart-4: oklch(0.828 0.189 84.429);
  --chart-5: oklch(0.769 0.188 70.08);
  --radius: 0.625rem;
  --sidebar: oklch(0.985 0 0);
  --sidebar-foreground: oklch(0.145 0 0);
  --sidebar-primary: oklch(0.205 0 0);
  --sidebar-primary-foreground: oklch(0.985 0 0);
  --sidebar-accent: oklch(0.97 0 0);
  --sidebar-accent-foreground: oklch(0.205 0 0);
  --sidebar-border: oklch(0.922 0 0);
  --sidebar-ring: oklch(0.708 0 0);
}

.dark {
  --background: oklch(0.145 0 0);
  --foreground: oklch(0.985 0 0);
  --card: oklch(0.145 0 0);
  --card-foreground: oklch(0.985 0 0);
  --popover: oklch(0.145 0 0);
  --popover-foreground: oklch(0.985 0 0);
  --primary: oklch(0.985 0 0);
  --primary-foreground: oklch(0.205 0 0);
  --secondary: oklch(0.269 0 0);
  --secondary-foreground: oklch(0.985 0 0);
  --muted: oklch(0.269 0 0);
  --muted-foreground: oklch(0.708 0 0);
  --accent: oklch(0.269 0 0);
  --accent-foreground: oklch(0.985 0 0);
  --destructive: oklch(0.396 0.141 25.723);
  --destructive-foreground: oklch(0.637 0.237 25.331);
  --border: oklch(0.269 0 0);
  --input: oklch(0.269 0 0);
  --ring: oklch(0.439 0 0);
  --chart-1: oklch(0.488 0.243 264.376);
  --chart-2: oklch(0.696 0.17 162.48);
  --chart-3: oklch(0.769 0.188 70.08);
  --chart-4: oklch(0.627 0.265 303.9);
  --chart-5: oklch(0.645 0.246 16.439);
  --sidebar: oklch(0.205 0 0);
  --sidebar-foreground: oklch(0.985 0 0);
  --sidebar-primary: oklch(0.488 0.243 264.376);
  --sidebar-primary-foreground: oklch(0.985 0 0);
  --sidebar-accent: oklch(0.269 0 0);
  --sidebar-accent-foreground: oklch(0.985 0 0);
  --sidebar-border: oklch(0.269 0 0);
  --sidebar-ring: oklch(0.439 0 0);
}

@theme inline {
  --color-background: var(--background);
  --color-foreground: var(--foreground);
  --color-card: var(--card);
  --color-card-foreground: var(--card-foreground);
  --color-popover: var(--popover);
  --color-popover-foreground: var(--popover-foreground);
  --color-primary: var(--primary);
  --color-primary-foreground: var(--primary-foreground);
  --color-secondary: var(--secondary);
  --color-secondary-foreground: var(--secondary-foreground);
  --color-muted: var(--muted);
  --color-muted-foreground: var(--muted-foreground);
  --color-accent: var(--accent);
  --color-accent-foreground: var(--accent-foreground);
  --color-destructive: var(--destructive);
  --color-destructive-foreground: var(--destructive-foreground);
  --color-border: var(--border);
  --color-input: var(--input);
  --color-ring: var(--ring);
  --color-chart-1: var(--chart-1);
  --color-chart-2: var(--chart-2);
  --color-chart-3: var(--chart-3);
  --color-chart-4: var(--chart-4);
  --color-chart-5: var(--chart-5);
  --radius-sm: calc(var(--radius) - 4px);
  --radius-md: calc(var(--radius) - 2px);
  --radius-lg: var(--radius);
  --radius-xl: calc(var(--radius) + 4px);
  --color-sidebar: var(--sidebar);
  --color-sidebar-foreground: var(--sidebar-foreground);
  --color-sidebar-primary: var(--sidebar-primary);
  --color-sidebar-primary-foreground: var(--sidebar-primary-foreground);
  --color-sidebar-accent: var(--sidebar-accent);
  --color-sidebar-accent-foreground: var(--sidebar-accent-foreground);
  --color-sidebar-border: var(--sidebar-border);
  --color-sidebar-ring: var(--sidebar-ring);
}

@layer base {
  * {
    @apply border-border outline-ring/50;
  }
  body {
    @apply bg-background text-foreground;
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

# ============================================================================
# 配置 shadcn/ui
# 创建 components.json 配置文件,让 shadcn CLI 能正确识别项目结构
# ============================================================================
print_info "配置 shadcn/ui..."
cat > components.json << 'EOF'
{
  "$schema": "https://ui.shadcn.com/schema.json",
  "style": "new-york",
  "rsc": false,
  "tsx": true,
  "tailwind": {
    "config": "",
    "css": "src/renderer/src/index.css",
    "baseColor": "neutral",
    "cssVariables": true,
    "prefix": ""
  },
  "aliases": {
    "components": "@/components",
    "utils": "@/lib/utils",
    "ui": "@/components/ui",
    "lib": "@/lib",
    "hooks": "@/hooks"
  },
  "iconLibrary": "lucide"
}
EOF

# ============================================================================
# 安装 shadcn/ui 组件
# 使用 shadcn CLI 安装所有可用的 UI 组件
# ============================================================================
print_info "安装 shadcn/ui 组件 (这可能需要几分钟)..."
bunx --bun shadcn@latest add --all --yes

# 移动组件到正确的位置
# shadcn 默认安装到项目根目录,需要移动到 src/renderer/src/
print_info "移动组件到正确位置..."

# 处理 @ 目录 (shadcn 可能创建的别名目录)
if [ -d "@" ]; then
  print_info "发现 @ 目录,正在移动..."
  if [ -d "@/components" ]; then
    cp -r "@/components/"* src/renderer/src/components/ 2>/dev/null || true
  fi
  if [ -d "@/hooks" ]; then
    cp -r "@/hooks/"* src/renderer/src/hooks/ 2>/dev/null || true
  fi
  if [ -d "@/lib" ]; then
    cp -r "@/lib/"* src/renderer/src/lib/ 2>/dev/null || true
  fi
  rm -rf "@"
fi

# 处理根目录的 components
if [ -d "components" ]; then
  cp -r components/* src/renderer/src/components/ 2>/dev/null || true
  rm -rf components
fi

# 处理根目录的 lib (删除,因为我们已经创建了 utils.ts)
if [ -d "lib" ] && [ -f "lib/utils.ts" ]; then
  rm -rf lib
fi

# 处理根目录的 hooks
if [ -d "hooks" ]; then
  cp -r hooks/* src/renderer/src/hooks/ 2>/dev/null || true
  rm -rf hooks
fi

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
