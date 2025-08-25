"use client"

import type React from "react"

import { useState } from "react"
import { Volume2, Music, Gamepad2, MessageSquare, Chrome } from "lucide-react"

interface AudioApp {
  id: string
  name: string
  icon: React.ReactNode
  volume: number
}

const mockAudioApps: AudioApp[] = [
  {
    id: "spotify",
    name: "Spotify",
    icon: <Music className="w-6 h-6" />,
    volume: 75,
  },
  {
    id: "discord",
    name: "Discord",
    icon: <MessageSquare className="w-6 h-6" />,
    volume: 60,
  },
  {
    id: "chrome",
    name: "Chrome",
    icon: <Chrome className="w-6 h-6" />,
    volume: 45,
  },
  {
    id: "game",
    name: "Steam Game",
    icon: <Gamepad2 className="w-6 h-6" />,
    volume: 90,
  },
  {
    id: "system",
    name: "System Sounds",
    icon: <Volume2 className="w-6 h-6" />,
    volume: 50,
  },
]

export function VolumeControlWidget() {
  const [apps, setApps] = useState<AudioApp[]>(mockAudioApps)

  const handleVolumeChange = (appId: string, newVolume: number) => {
    setApps((prev) => prev.map((app) => (app.id === appId ? { ...app, volume: newVolume } : app)))
  }

  return (
    <div className="w-96 bg-background rounded-lg shadow-2xl border border-border overflow-hidden">
      {/* Header */}
      <div className="px-4 py-3 border-b border-border">
        <h2 className="text-lg font-bold text-foreground flex items-center gap-2">
          <Volume2 className="w-5 h-5" />
          Volume Mixer
        </h2>
      </div>

      {/* Audio Apps List */}
      <div className="p-2 space-y-1">
        {apps.map((app) => (
          <VolumeSliderItem key={app.id} app={app} onVolumeChange={(volume) => handleVolumeChange(app.id, volume)} />
        ))}
      </div>
    </div>
  )
}

interface VolumeSliderItemProps {
  app: AudioApp
  onVolumeChange: (volume: number) => void
}

function VolumeSliderItem({ app, onVolumeChange }: VolumeSliderItemProps) {
  const [isDragging, setIsDragging] = useState(false)

  const handleMouseDown = (e: React.MouseEvent<HTMLDivElement>) => {
    setIsDragging(true)
    updateVolume(e)
  }

  const handleMouseMove = (e: React.MouseEvent<HTMLDivElement>) => {
    if (isDragging) {
      updateVolume(e)
    }
  }

  const handleMouseUp = () => {
    setIsDragging(false)
  }

  const updateVolume = (e: React.MouseEvent<HTMLDivElement>) => {
    const rect = e.currentTarget.getBoundingClientRect()
    const x = e.clientX - rect.left
    const percentage = Math.max(0, Math.min(100, (x / rect.width) * 100))
    onVolumeChange(Math.round(percentage))
  }

  return (
    <div
      className="relative h-16 rounded-lg overflow-hidden cursor-pointer group"
      onMouseDown={handleMouseDown}
      onMouseMove={handleMouseMove}
      onMouseUp={handleMouseUp}
      onMouseLeave={handleMouseUp}
    >
      {/* Slider Track Background */}
      <div className="absolute inset-0 bg-secondary">
        {/* Volume Fill */}
        <div
          className="absolute inset-y-0 left-0 bg-primary transition-all duration-150 ease-out"
          style={{ width: `${app.volume}%` }}
        />
        {/* Hover Effect */}
        <div className="absolute inset-0 bg-primary/10 opacity-0 group-hover:opacity-100 transition-opacity duration-200" />
      </div>

      {/* Content Overlay */}
      <div className="relative z-10 h-full flex items-center justify-between px-4 select-none">
        {/* Left Side - Icon and Name */}
        <div className="flex items-center gap-3">
          <div className="text-primary-foreground drop-shadow-sm">{app.icon}</div>
          <span className="text-sm font-medium text-primary-foreground drop-shadow-sm">{app.name}</span>
        </div>

        {/* Right Side - Volume Percentage */}
        <div className="text-sm font-bold text-primary-foreground drop-shadow-sm">{app.volume}%</div>
      </div>
    </div>
  )
}
