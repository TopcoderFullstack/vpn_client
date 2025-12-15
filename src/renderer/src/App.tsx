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