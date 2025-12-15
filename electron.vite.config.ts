import { defineConfig } from 'electron-vite'
import react from '@vitejs/plugin-react'
import { resolve } from 'path'

export default defineConfig({
  // Main process configuration
  main: {
    build: {
      outDir: 'out/main'
    }
  },

  // Preload script configuration
  preload: {
    build: {
      outDir: 'out/preload'
    }
  },

  // Renderer process configuration (React)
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