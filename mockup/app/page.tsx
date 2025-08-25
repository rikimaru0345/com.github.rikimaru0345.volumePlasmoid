import { VolumeControlWidget } from "@/components/volume-control-widget"

export default function Home() {
  return (
    <main className="min-h-screen bg-muted flex items-center justify-center p-8">
      <div className="space-y-8">
        <div className="text-center space-y-2">
          <h1 className="text-3xl font-bold text-foreground">Desktop Volume Control Widget</h1>
          <p className="text-muted-foreground">
            Mockup of a native desktop volume mixer with slider-as-background design
          </p>
        </div>

        <VolumeControlWidget />

        <div className="text-center text-sm text-muted-foreground max-w-md mx-auto">
          <p>
            This is a web-based mockup. The actual implementation would require native desktop development to access
            system audio APIs and enumerate running applications with audio streams.
          </p>
        </div>
      </div>
    </main>
  )
}
