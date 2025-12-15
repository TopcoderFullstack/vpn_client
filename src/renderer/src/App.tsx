export default function App() {
  return (
    <div className="min-h-screen bg-background text-foreground p-8">
      <div className="max-w-4xl mx-auto">
        <h1 className="text-4xl font-bold mb-4">Electron + React + TypeScript + TailwindCSS v4</h1>
        <p className="text-lg mb-8" style={{ color: 'hsl(var(--muted-foreground))' }}>
          A modern Electron application starter template
        </p>

        <div className="grid gap-4">
          <div className="rounded-lg p-6" style={{ border: '1px solid hsl(var(--border))', backgroundColor: 'hsl(var(--card))' }}>
            <h2 className="text-2xl font-semibold mb-2">Technology Stack</h2>
            <ul className="list-disc list-inside space-y-2" style={{ color: 'hsl(var(--muted-foreground))' }}>
              <li>Electron 39</li>
              <li>React 19</li>
              <li>TypeScript</li>
              <li>Vite 7</li>
              <li>TailwindCSS v4</li>
              <li>Zustand (State Management)</li>
            </ul>
          </div>

          <div className="rounded-lg p-6" style={{ border: '1px solid hsl(var(--border))', backgroundColor: 'hsl(var(--card))' }}>
            <h2 className="text-2xl font-semibold mb-2">Features</h2>
            <ul className="list-disc list-inside space-y-2" style={{ color: 'hsl(var(--muted-foreground))' }}>
              <li>ES Modules with proper .mjs handling</li>
              <li>Content Security Policy configured</li>
              <li>Hot Module Replacement</li>
              <li>Path aliases (@/* imports)</li>
            </ul>
          </div>
        </div>
      </div>
    </div>
  )
}
