import React, { useEffect, useRef, useState } from 'react';
import gsap from 'gsap';
import { ScrollTrigger } from 'gsap/ScrollTrigger';
import {
  Calendar,
  Sliders,
  FileText,
  Music,
  Clock,
  Volume2,
  FolderOpen,
  ClipboardList,
  CloudSun,
  Camera,
  CheckCircle2,
} from 'lucide-react';

gsap.registerPlugin(ScrollTrigger);

interface ModuleData {
  id: string;
  num: string;
  name: string;
  category: string;
  description: string;
  highlights: string[];
  hotkey: string;
  screenshot: string;
  icon: React.ElementType;
}

const MODULES: ModuleData[] = [
  {
    id: 'calendar',
    num: '01 / 10',
    name: 'Multiverse Calendar',
    category: 'SCHEDULE & AGENDA',
    description:
      'Manage your schedule and organize your day. Real-time calendar events, meeting countdowns, and quick conference links floating directly above your active workspace.',
    highlights: [
      'Native Apple Calendar & Google Calendar synchronization',
      'Meeting countdown timer visible in the ambient notch bar',
      'One-click join for Zoom, Google Meet, and Microsoft Teams',
    ],
    hotkey: '⌥ 3',
    screenshot: '/screenshots/calender.png',
    icon: Calendar,
  },
  {
    id: 'controls',
    num: '02 / 10',
    name: 'Web Controls',
    category: 'HARDWARE & SYSTEM MATRIX',
    description:
      'Control your Mac’s essential functions from the notch. Audio master output, sleep modes, microphone mute, display locks, and instant telemetry gauges.',
    highlights: [
      'Live CPU, RAM, and Battery discharge rate telemetry',
      'Hardware microphone & camera mute toggles with status ring',
      'Stereo master volume matrix with instant preset routing',
    ],
    hotkey: '⌥ 9',
    screenshot: '/screenshots/web-controls.png',
    icon: Sliders,
  },
  {
    id: 'notes',
    num: '03 / 10',
    name: 'Venom Notes',
    category: 'QUICK CAPTURE',
    description:
      'Capture quick thoughts, code snippets, and notes without leaving your workflow. Markdown formatting, pinned scratchpads, and persistent local storage.',
    highlights: [
      'Instant hotkey scratchpad accessible over full-screen apps',
      'Markdown syntax highlighting with code block formatting',
      'Zero cloud sync latency — 100% on-device private storage',
    ],
    hotkey: '⌥ 4',
    screenshot: '/screenshots/Notes.png',
    icon: FileText,
  },
  {
    id: 'beats',
    num: '04 / 10',
    name: 'Spider-Beats',
    category: 'AUDIO & MEDIA',
    description:
      'Control music and soundscapes directly from your MacBook notch. Album artwork, scrubber timelines, track navigation, and Apple Music / Spotify sync.',
    highlights: [
      'Bi-directional playback sync with Spotify and Apple Music',
      'Dynamic waveform audio spectrum visualizer in the notch',
      'Hover-to-scrub time indicator without switching windows',
    ],
    hotkey: '⌥ 1',
    screenshot: '/screenshots/Beats.png',
    icon: Music,
  },
  {
    id: 'timer',
    num: '05 / 10',
    name: 'Focus Timer',
    category: 'DEEP WORK & PRODUCTIVITY',
    description:
      'Stay productive using customizable focus sessions and productivity tracking. Interval Pomodoro cycles and ambient progress rings right inside your notch.',
    highlights: [
      'Customizable deep work & short break interval pacing',
      'Discreet perimeter glow indicating remaining focus time',
      'Automatic Do Not Disturb trigger during active sprint sessions',
    ],
    hotkey: '⌥ 2',
    screenshot: '/screenshots/Timer.png',
    icon: Clock,
  },
  {
    id: 'audio',
    num: '06 / 10',
    name: 'Suit Audio',
    category: 'SOUND ENVIRONMENTS',
    description:
      'Create immersive sound environments with ambient sound controls. Layer binaural beats, rain frequencies, white noise, and cyberpunk soundscapes.',
    highlights: [
      'Multi-channel ambient audio mixing with volume attenuation',
      'Binaural alpha/theta brainwave focus frequencies',
      'Zero audio buffer latency powered by Apple CoreAudio',
    ],
    hotkey: '⌥ 0',
    screenshot: '/screenshots/Audio.png',
    icon: Volume2,
  },
  {
    id: 'shelf',
    num: '07 / 10',
    name: 'Web-Shelf',
    category: 'TEMPORARY FILE DROP',
    description:
      'Quickly access and manage files through an interactive drop zone. Drag files, screenshots, and URLs straight into the notch for temporary staging.',
    highlights: [
      'Drag-and-drop shelf accessible from any workspace or desktop',
      'Instant QuickLook preview by pressing spacebar on staged items',
      'Auto-cleanup expiration rules to keep your desktop pristine',
    ],
    hotkey: '⌥ 5',
    screenshot: '/screenshots/Shelf.png',
    icon: FolderOpen,
  },
  {
    id: 'clipboard',
    num: '08 / 10',
    name: 'Clipboard History',
    category: 'BUFFER & MEMORY',
    description:
      'Access and inspect previously copied text, colors, code, and snippets. Searchable chronological clipboard stream with instant paste execution.',
    highlights: [
      'Encrypted on-device clipboard history buffer',
      'Regex and syntax filters for quick code retrieval',
      'Excludes sensitive password fields automatically',
    ],
    hotkey: '⌥ 6',
    screenshot: '/screenshots/Clipboard.png',
    icon: ClipboardList,
  },
  {
    id: 'bugle',
    num: '09 / 10',
    name: 'Daily Bugle',
    category: 'WEATHER & FEEDS',
    description:
      'Keep useful weather information and environmental insights accessible. Real-time barometric trends, air quality, humidity, and quick briefing alerts.',
    highlights: [
      'Hyperlocal weather forecasting updated in background',
      'UV index, humidity, wind velocity, and radar precipitation',
      'Custom RSS and notification dispatch feeds',
    ],
    hotkey: '⌥ 7',
    screenshot: '/screenshots/Daily-buggle.png',
    icon: CloudSun,
  },
  {
    id: 'mask',
    num: '10 / 10',
    name: 'Mask Glance',
    category: 'OPTICAL MIRROR',
    description:
      'Quickly preview your camera and check your appearance before meetings. Instant FaceTime HD preview overlay with zero window footprint.',
    highlights: [
      'Instant 1-second video mirror overlay directly under notch',
      'Mic check VU meter and audio level feedback',
      'Zero camera background lag — turns off sensor upon dismissal',
    ],
    hotkey: '⌥ 8',
    screenshot: '/screenshots/Mask-glance.png',
    icon: Camera,
  },
];

export const HorizontalShowcase: React.FC = () => {
  const containerRef = useRef<HTMLDivElement>(null);
  const trackRef = useRef<HTMLDivElement>(null);
  const [activeTab, setActiveTab] = useState(0);

  useEffect(() => {
    const ctx = gsap.context(() => {
      const track = trackRef.current;
      if (!track) return;

      const totalCards = MODULES.length;
      // Calculate total horizontal scroll distance
      const scrollDistance = track.scrollWidth - window.innerWidth;

      const tl = gsap.timeline({
        scrollTrigger: {
          trigger: containerRef.current,
          start: 'top top',
          end: `+=${scrollDistance + 1200}`,
          pin: true,
          scrub: 1,
          anticipatePin: 1,
          onUpdate: (self) => {
            const index = Math.min(
              totalCards - 1,
              Math.floor(self.progress * totalCards)
            );
            setActiveTab(index);
          },
        },
      });

      tl.to(track, {
        x: -scrollDistance,
        ease: 'none',
      });
    }, containerRef);

    return () => ctx.revert();
  }, []);

  const scrollToModule = (index: number) => {
    const trigger = ScrollTrigger.getById('showcase-trigger');
    if (trigger) {
      const targetScroll =
        trigger.start + (index / (MODULES.length - 1)) * (trigger.end - trigger.start);
      window.scrollTo({ top: targetScroll, behavior: 'smooth' });
    }
  };

  return (
    <section
      id="showcase"
      ref={containerRef}
      className="relative w-full h-screen bg-[#08090B] overflow-hidden flex flex-col justify-between py-6 select-none border-t border-white/[0.04]"
    >
      {/* Editorial Top Bar with Module Navigation Pills */}
      <div className="relative z-30 max-w-7xl mx-auto w-full px-6 flex flex-col gap-3">
        <div className="flex items-center justify-between">
          <div className="flex items-center gap-3">
            <span className="text-[11px] font-mono tracking-widest text-[#E53945] uppercase font-semibold">
              ACT TWO // NATIVE NOTCH MODULES
            </span>
            <span className="text-white/20">/</span>
            <span className="text-xs font-mono text-[#92959B]">
              10 Dedicated Interfaces
            </span>
          </div>

          <div className="hidden sm:flex items-center gap-2 text-xs font-mono text-[#92959B]">
            <span className="px-2 py-0.5 rounded bg-[#111317] border border-white/[0.08] text-white">
              ⌥ + Number
            </span>
            <span>to trigger directly</span>
          </div>
        </div>

        {/* Horizontal Navigation Pills */}
        <div className="flex items-center gap-1.5 overflow-x-auto no-scrollbar py-1">
          {MODULES.map((mod, i) => {
            const Icon = mod.icon;
            const isActive = activeTab === i;
            return (
              <button
                key={mod.id}
                onClick={() => scrollToModule(i)}
                className={`flex items-center gap-2 px-3 py-1.5 rounded-md text-xs font-mono tracking-wide transition-all duration-200 whitespace-nowrap border ${
                  isActive
                    ? 'bg-[#181A20] text-[#F3F1ED] border-[#E53945]/60 shadow-[0_0_12px_rgba(229,57,69,0.15)]'
                    : 'bg-[#101115] text-[#92959B] border-white/[0.05] hover:text-white hover:border-white/10'
                }`}
              >
                <Icon
                  className={`w-3.5 h-3.5 ${
                    isActive ? 'text-[#E53945]' : 'text-[#92959B]'
                  }`}
                />
                <span>{mod.name}</span>
                {isActive && (
                  <span className="w-1.5 h-1.5 rounded-full bg-[#E53945] animate-ping" />
                )}
              </button>
            );
          })}
        </div>
      </div>

      {/* Main Horizontal Track */}
      <div
        ref={trackRef}
        className="relative z-20 flex-1 flex items-center gap-12 sm:gap-16 px-8 sm:px-16 will-change-transform"
      >
        {MODULES.map((mod, i) => {
          const Icon = mod.icon;
          const isActive = activeTab === i;

          return (
            <div
              key={mod.id}
              className={`flex-shrink-0 w-[88vw] sm:w-[80vw] md:w-[72vw] lg:w-[64vw] max-w-[1100px] h-[72vh] max-h-[640px] rounded-2xl bg-[#0F1014] border transition-all duration-300 p-6 sm:p-8 flex flex-col md:flex-row gap-6 sm:gap-8 items-center justify-between shadow-2xl overflow-hidden ${
                isActive
                  ? 'border-white/[0.14] shadow-[0_20px_60px_rgba(0,0,0,0.85)]'
                  : 'border-white/[0.05] opacity-60'
              }`}
            >
              {/* Left Column: Editorial Information */}
              <div className="w-full md:w-5/12 flex flex-col justify-between h-full py-1">
                <div>
                  {/* Category & Number */}
                  <div className="flex items-center gap-2 mb-3">
                    <span className="text-xs font-mono text-[#E53945] font-semibold tracking-wider">
                      {mod.num}
                    </span>
                    <span className="text-white/20">•</span>
                    <span className="text-[10px] font-mono tracking-widest text-[#92959B] uppercase">
                      {mod.category}
                    </span>
                  </div>

                  {/* Module Name */}
                  <h3 className="text-2xl sm:text-3xl font-medium tracking-tight text-[#F3F1ED] mb-3 flex items-center gap-2.5">
                    <Icon className="w-6 h-6 text-[#E53945]" />
                    <span>{mod.name}</span>
                  </h3>

                  {/* Narrative Description */}
                  <p className="text-xs sm:text-sm text-[#92959B] leading-relaxed mb-6 font-normal">
                    {mod.description}
                  </p>

                  {/* Capability Highlights */}
                  <div className="space-y-2.5 mb-6">
                    {mod.highlights.map((highlight, idx) => (
                      <div
                        key={idx}
                        className="flex items-start gap-2.5 text-xs text-[#D1D3D9]"
                      >
                        <CheckCircle2 className="w-4 h-4 text-[#E53945] flex-shrink-0 mt-0.5" />
                        <span className="leading-tight">{highlight}</span>
                      </div>
                    ))}
                  </div>
                </div>

                {/* Footer specs inside card */}
                <div className="pt-4 border-t border-white/[0.06] flex items-center justify-between text-[11px] font-mono text-[#92959B]">
                  <div className="flex items-center gap-2">
                    <span className="w-1.5 h-1.5 rounded-full bg-emerald-400" />
                    <span>SwiftUI 5.9 Native</span>
                  </div>
                  <div className="px-2 py-0.5 rounded bg-[#181A20] border border-white/[0.08] text-[#F3F1ED]">
                    Hotkey: {mod.hotkey}
                  </div>
                </div>
              </div>

              {/* Right Column: Actual Isolated HUD Screenshot */}
              <div className="w-full md:w-7/12 h-full rounded-xl bg-[#090A0E] border border-white/[0.08] p-3 sm:p-5 flex flex-col justify-between overflow-hidden shadow-inner relative group">
                {/* Subtle top indicator simulating notch attachment */}
                <div className="w-20 h-2 bg-black rounded-b-md mx-auto -mt-3 mb-2 border-x border-b border-white/[0.06]" />

                {/* The Clean Screenshot */}
                <div className="relative flex-1 flex items-center justify-center overflow-hidden rounded-lg">
                  <img
                    src={mod.screenshot}
                    alt={mod.name}
                    className="w-full h-auto max-h-[460px] object-contain drop-shadow-[0_15px_30px_rgba(0,0,0,0.9)] filter brightness-[1.02] contrast-[1.04]"
                    loading="lazy"
                  />
                </div>

                {/* Bottom label */}
                <div className="mt-2 text-center text-[10px] font-mono text-white/30 tracking-widest uppercase">
                  Authentic macOS Screenshot // High-Resolution Capture
                </div>
              </div>
            </div>
          );
        })}
      </div>

      {/* Bottom Track Progress Indicator */}
      <div className="relative z-30 max-w-7xl mx-auto w-full px-6 flex items-center justify-between text-xs font-mono text-[#92959B]">
        <div className="flex items-center gap-2">
          <span>Module</span>
          <span className="text-[#F3F1ED] font-semibold">
            {MODULES[activeTab]?.name}
          </span>
        </div>

        {/* Progress Bar */}
        <div className="w-48 h-1 rounded-full bg-white/[0.08] overflow-hidden">
          <div
            className="h-full bg-[#E53945] transition-all duration-300"
            style={{
              width: `${((activeTab + 1) / MODULES.length) * 100}%`,
            }}
          />
        </div>

        <div>
          <span>{activeTab + 1}</span>
          <span className="text-white/30"> / </span>
          <span>{MODULES.length}</span>
        </div>
      </div>
    </section>
  );
};
