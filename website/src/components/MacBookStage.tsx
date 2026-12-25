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
  ArrowDown,
} from 'lucide-react';

gsap.registerPlugin(ScrollTrigger);

interface ModuleItem {
  id: string;
  tabLabel: string;
  num: string;
  name: string;
  category: string;
  description: string;
  highlights: string[];
  hotkey: string;
  screenshot: string;
  icon: React.ElementType;
}

const MODULES: ModuleItem[] = [
  {
    id: 'calendar',
    tabLabel: 'Multiverse-Calendar',
    num: '01 / 10',
    name: 'Multiverse Calendar',
    category: 'SCHEDULE & AGENDA',
    description:
      'Manage your schedule and organize your day. View upcoming meetings, flight briefings, and video conference links directly above your work with zero window clutter.',
    highlights: [
      'Native Apple Calendar & Google Calendar synchronization',
      'Meeting countdown timer integrated in the ambient status bar',
      'One-click join for Zoom, Google Meet, and Microsoft Teams',
    ],
    hotkey: '⌥ 3',
    screenshot: '/screenshots/calender.png',
    icon: Calendar,
  },
  {
    id: 'controls',
    tabLabel: 'Web-Controls',
    num: '02 / 10',
    name: 'Web Controls',
    category: 'HARDWARE & TELEMETRY',
    description:
      'Control your Mac’s essential functions from the notch. Audio output routing, sleep triggers, microphone mute, lock screen, and real-time CPU/RAM telemetry.',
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
    tabLabel: 'Venom-Notes',
    num: '03 / 10',
    name: 'Venom Notes',
    category: 'QUICK CAPTURE',
    description:
      'Capture quick thoughts, code snippets, and meeting memos without leaving your active IDE or browser. Markdown formatting with instant local caching.',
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
    tabLabel: 'Spider-Beats',
    num: '04 / 10',
    name: 'Spider-Beats',
    category: 'AUDIO & MEDIA',
    description:
      'Control music and soundscapes directly from your MacBook notch. Album artwork, interactive audio waveforms, and bi-directional Spotify / Apple Music sync.',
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
    tabLabel: 'Focus-Timer',
    num: '05 / 10',
    name: 'Focus Timer',
    category: 'DEEP WORK & SPRINTS',
    description:
      'Stay in flow using customizable focus sessions and productivity intervals. Ambient progress rings pulse around the notch perimeter during deep work.',
    highlights: [
      'Customizable deep work & short break interval pacing',
      'Discreet perimeter glow indicating remaining sprint time',
      'Automatic Do Not Disturb trigger during active sessions',
    ],
    hotkey: '⌥ 2',
    screenshot: '/screenshots/Timer.png',
    icon: Clock,
  },
  {
    id: 'audio',
    tabLabel: 'Suit-Audio',
    num: '06 / 10',
    name: 'Suit Audio',
    category: 'SOUND ENVIRONMENTS',
    description:
      'Create immersive sound environments with ambient sound synthesizers. Layer binaural beats, rain frequencies, white noise, and cyberpunk soundscapes.',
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
    tabLabel: 'Web-Shelf',
    num: '07 / 10',
    name: 'Web-Shelf',
    category: 'TEMPORARY FILE DROP',
    description:
      'Quickly access and manage files through an interactive notch drop zone. Drag files, screenshots, and URLs straight into the notch for temporary staging.',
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
    tabLabel: 'Clipboard',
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
    tabLabel: 'Daily-Bugle',
    num: '09 / 10',
    name: 'Daily Bugle',
    category: 'WEATHER & FEEDS',
    description:
      'Keep useful weather forecasts, barometric air pressure, radar, and environmental insights accessible above your work in real-time.',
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
    tabLabel: 'Mask-Glance',
    num: '10 / 10',
    name: 'Mask Glance',
    category: 'OPTICAL MIRROR',
    description:
      'Quickly preview your camera and check your appearance before meetings. Instant FaceTime HD preview overlay with mic VU feedback and zero latency.',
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

export const MacBookStage: React.FC = () => {
  const containerRef = useRef<HTMLDivElement>(null);
  const stageRef = useRef<HTMLDivElement>(null);
  const lidRef = useRef<HTMLDivElement>(null);
  const lidShellRef = useRef<HTMLDivElement>(null);
  const screenContentRef = useRef<HTMLDivElement>(null);
  const cursorRef = useRef<HTMLDivElement>(null);
  const notchCollapsedRef = useRef<HTMLDivElement>(null);
  const notchExpandedRef = useRef<HTMLDivElement>(null);
  const editorialIntroRef = useRef<HTMLDivElement>(null);
  const editorialShowcaseRef = useRef<HTMLDivElement>(null);
  const promptRef = useRef<HTMLDivElement>(null);

  const [activeModuleIndex, setActiveModuleIndex] = useState(0);

  useEffect(() => {
    const ctx = gsap.context(() => {
      // MASTER SCROLL TIMELINE: Controls opening -> cursor -> notch expansion -> 10-module showcase
      const masterTL = gsap.timeline({
        scrollTrigger: {
          trigger: containerRef.current,
          start: 'top top',
          end: '+=4800',
          pin: true,
          scrub: 1,
          anticipatePin: 1,
          onUpdate: (self) => {
            const p = self.progress;

            // Module Switcher range: 0.35 to 0.95
            if (p >= 0.32) {
              const modProgress = Math.min(1, Math.max(0, (p - 0.32) / 0.62));
              const idx = Math.min(
                MODULES.length - 1,
                Math.floor(modProgress * MODULES.length)
              );
              setActiveModuleIndex(idx);
            } else {
              setActiveModuleIndex(0);
            }
          },
        },
      });

      // -------------------------------------------------------------
      // ACT 1: LID OPENING ANIMATION (0.00 -> 0.22)
      // Lid rotates UPWARD and BACKWARD around the rear hinge (y = 0)
      // Base stays 100% stationary!
      // -------------------------------------------------------------
      masterTL.to(
        lidRef.current,
        {
          rotateX: -10, // Opens to 105 degrees relative to base
          ease: 'power2.inOut',
          duration: 2.2,
        },
        0
      );

      // Shell (Apple logo) fades out as display turns on and faces viewer
      masterTL.to(
        lidShellRef.current,
        {
          opacity: 0,
          duration: 1.2,
          ease: 'power1.in',
        },
        0.5
      );

      // Screen turns on and illuminates
      masterTL.to(
        screenContentRef.current,
        {
          opacity: 1,
          duration: 1.5,
          ease: 'power2.out',
        },
        0.8
      );

      // Scroll prompt and intro headline fade out smoothly
      masterTL.to(
        promptRef.current,
        {
          opacity: 0,
          y: -15,
          duration: 0.8,
        },
        0.3
      );

      masterTL.to(
        editorialIntroRef.current,
        {
          opacity: 0,
          y: -30,
          duration: 1.2,
          ease: 'power1.out',
        },
        0.8
      );

      // -------------------------------------------------------------
      // ACT 1B: CURSOR ENGAGEMENT & NOTCH EXPANSION (0.20 -> 0.35)
      // -------------------------------------------------------------
      // Stage camera centers the screen in the viewport and gently moves in
      masterTL.to(
        stageRef.current,
        {
          scale: 1.15,
          y: 285, // Centers the open Liquid Retina screen in the viewport!
          rotateX: 8,
          duration: 2.2,
          ease: 'power2.inOut',
        },
        0.5
      );

      // Mouse cursor appears and glides up to the notch
      masterTL.to(
        cursorRef.current,
        {
          opacity: 1,
          x: 0,
          y: -140,
          duration: 1.5,
          ease: 'power2.out',
        },
        1.8
      );

      // Cursor hovers
      masterTL.to(
        cursorRef.current,
        {
          scale: 0.85,
          duration: 0.3,
          yoyo: true,
          repeat: 1,
        },
        3.2
      );

      // Notch expands downward into the Spidey-Notch HUD
      masterTL.to(
        notchCollapsedRef.current,
        {
          opacity: 0,
          scaleY: 0,
          duration: 0.4,
        },
        3.4
      );

      masterTL.fromTo(
        notchExpandedRef.current,
        {
          opacity: 0,
          scaleY: 0.1,
          scaleX: 0.4,
          transformOrigin: 'top center',
        },
        {
          opacity: 1,
          scaleY: 1,
          scaleX: 1,
          duration: 2,
          ease: 'power3.out',
        },
        3.5
      );

      // Fade out cursor as HUD takes center stage
      masterTL.to(
        cursorRef.current,
        {
          opacity: 0,
          duration: 0.5,
        },
        4.2
      );

      // Reveal the editorial showcase metadata overlay
      masterTL.to(
        editorialShowcaseRef.current,
        {
          opacity: 1,
          y: 0,
          duration: 1.2,
          ease: 'power2.out',
        },
        3.6
      );

      // Hold stable through the 10 modules showcase
      masterTL.to(
        stageRef.current,
        {
          y: 285,
          scale: 1.16,
          duration: 6,
          ease: 'none',
        },
        4.0
      );
    }, containerRef);

    return () => ctx.revert();
  }, []);

  const activeModule = MODULES[activeModuleIndex];

  const handleTabClick = (index: number) => {
    setActiveModuleIndex(index);
    const trigger = ScrollTrigger.getById('master-stage-trigger');
    if (trigger) {
      const targetProgress = 0.34 + (index / (MODULES.length - 1)) * 0.6;
      const targetY = trigger.start + targetProgress * (trigger.end - trigger.start);
      window.scrollTo({ top: targetY, behavior: 'smooth' });
    }
  };

  return (
    <section
      id="awakening"
      ref={containerRef}
      className="relative w-full h-screen bg-[#08090B] overflow-hidden flex flex-col items-center justify-between pt-20 sm:pt-24 pb-4 sm:pb-8 select-none"
    >
      {/* Studio Ambient Backlighting */}
      <div className="absolute top-1/4 left-1/2 -translate-x-1/2 w-[750px] h-[400px] bg-red-950/15 blur-[160px] pointer-events-none rounded-full" />
      <div className="absolute top-1/2 left-1/2 -translate-x-1/2 w-[550px] h-[300px] bg-cyan-950/10 blur-[140px] pointer-events-none rounded-full" />

      {/* =========================================================
          EDITORIAL INTRO HEADLINE (Visible when closed, recedes on scroll)
          ========================================================= */}
      <div
        ref={editorialIntroRef}
        className="relative z-30 text-center max-w-3xl px-6 transition-all duration-300 pointer-events-none"
      >
        <div className="inline-flex items-center gap-2 px-3 py-1 rounded-full bg-[#111317] border border-white/[0.08] mb-3">
          <span className="w-2 h-2 rounded-full bg-[#E53945] animate-pulse" />
          <span className="text-[10px] sm:text-[11px] font-mono tracking-widest text-[#92959B] uppercase">
            SPIDEY-NOTCH // MACOS PRODUCTIVITY SYSTEM
          </span>
        </div>

        <h1 className="text-3xl sm:text-5xl md:text-6xl font-medium tracking-tight text-[#F3F1ED] mb-2 leading-[1.08]">
          Your Mac.
          <br />
          <span className="text-[#92959B]">A little more capable.</span>
        </h1>

        <p className="text-xs sm:text-sm text-[#92959B] max-w-lg mx-auto leading-relaxed">
          Meet the productivity command center hiding in your MacBook&apos;s notch.
        </p>
      </div>

      {/* =========================================================
          EDITORIAL SHOWCASE OVERLAY (Appears during module exploration)
          ========================================================= */}
      <div
        ref={editorialShowcaseRef}
        style={{ opacity: 0, transform: 'translateY(15px)' }}
        className="absolute top-16 sm:top-20 left-4 sm:left-8 z-40 max-w-sm pointer-events-none transition-all duration-300"
      >
        <div className="pointer-events-auto bg-[#08090B]/92 backdrop-blur-md p-4 sm:p-5 rounded-xl border border-white/[0.08] shadow-2xl">
          <div className="flex items-center gap-2 mb-2">
            <span className="text-xs font-mono text-[#E53945] font-semibold tracking-wider">
              {activeModule.num}
            </span>
            <span className="text-white/20">•</span>
            <span className="text-[10px] font-mono tracking-widest text-[#46C9E8] uppercase">
              {activeModule.category}
            </span>
          </div>

          <h2 className="text-lg sm:text-xl font-medium tracking-tight text-[#F3F1ED] mb-1.5">
            {activeModule.name}
          </h2>

          <p className="text-xs text-[#92959B] leading-relaxed mb-3 font-normal">
            {activeModule.description}
          </p>

          <div className="hidden sm:flex flex-col gap-1.5 pt-2 border-t border-white/[0.06]">
            {activeModule.highlights.slice(0, 2).map((h, i) => (
              <div key={i} className="flex items-center gap-2 text-[11px] text-[#D1D3D9]">
                <CheckCircle2 className="w-3.5 h-3.5 text-[#E53945] flex-shrink-0" />
                <span className="truncate">{h}</span>
              </div>
            ))}
          </div>

          <div className="mt-3 pt-2 border-t border-white/[0.04] flex items-center justify-between text-[10px] font-mono text-[#92959B]">
            <span>Active HUD Hotkey</span>
            <span className="px-2 py-0.5 rounded bg-[#181A20] text-[#F3F1ED] font-bold border border-white/10">
              {activeModule.hotkey}
            </span>
          </div>
        </div>
      </div>

      {/* =========================================================
          AUTHENTIC 3D MACBOOK PRO STAGE
          (Contains Base + Physically Hinged Lid)
          ========================================================= */}
      <div className="relative z-10 w-full flex-1 flex items-center justify-center perspective-1500 overflow-visible py-2">
        <div
          ref={stageRef}
          style={{
            transformStyle: 'preserve-3d',
            transform: 'rotateX(24deg) translateY(40px) scale(0.95)',
          }}
          className="relative w-[310px] xs:w-[360px] sm:w-[620px] md:w-[780px] lg:w-[900px] flex flex-col items-center transition-transform will-change-transform"
        >
          {/* =====================================================
              1. THE KEYBOARD BASE (Stationary, rests flat on table)
              ===================================================== */}
          <div
            style={{
              transformStyle: 'preserve-3d',
              transformOrigin: '50% 0%',
              transform: 'rotateX(40deg)', // Tilted back on table
            }}
            className="relative w-full h-[200px] xs:h-[230px] sm:h-[360px] md:h-[450px] lg:h-[500px] rounded-b-[20px] sm:rounded-b-[26px] bg-gradient-to-b from-[#18191E] via-[#101115] to-[#0A0B0E] border-x border-b border-white/[0.14] shadow-[0_40px_100px_rgba(0,0,0,0.95)] p-3 sm:p-6 flex flex-col justify-between z-10"
          >
            {/* Front Lip Thumb Scoop */}
            <div className="absolute bottom-0 left-1/2 -translate-x-1/2 w-20 sm:w-32 h-1.5 sm:h-2 bg-[#07080A] rounded-t-md border-x border-t border-white/[0.10]" />

            {/* Rear Hinge Cylinder */}
            <div className="w-full h-3 sm:h-4 bg-[#090A0C] -mt-3 sm:-mt-6 rounded-t-md border-b border-white/[0.05] shadow-inner" />

            {/* Keyboard Deck & Stereo Speakers */}
            <div className="flex-1 flex gap-2 sm:gap-5 items-center justify-between px-1 sm:px-3 pt-2 sm:pt-4">
              {/* Left Speaker Grill */}
              <div className="w-4 sm:w-9 h-3/4 rounded-sm bg-radial-dots opacity-45 border border-white/[0.05]" />

              {/* Anodized Black Keyboard Well */}
              <div className="flex-1 h-full rounded-xl bg-[#08090C] border border-black p-1.5 sm:p-3 flex flex-col justify-between shadow-inner">
                {/* Function Key Row */}
                <div className="grid grid-cols-14 gap-0.5 sm:gap-1 h-2.5 sm:h-5">
                  {Array.from({ length: 14 }).map((_, i) => (
                    <div
                      key={i}
                      className="bg-[#131418] rounded-[2px] border-b border-black shadow-[0_1px_0_rgba(255,255,255,0.04)]"
                    />
                  ))}
                </div>
                {/* Number Row */}
                <div className="grid grid-cols-14 gap-0.5 sm:gap-1 h-3.5 sm:h-6">
                  {Array.from({ length: 14 }).map((_, i) => (
                    <div
                      key={i}
                      className="bg-[#131418] rounded-[2px] border-b border-black shadow-[0_1px_0_rgba(255,255,255,0.04)]"
                    />
                  ))}
                </div>
                {/* QWERTY Row */}
                <div className="grid grid-cols-14 gap-0.5 sm:gap-1 h-3.5 sm:h-6">
                  {Array.from({ length: 14 }).map((_, i) => (
                    <div
                      key={i}
                      className="bg-[#131418] rounded-[2px] border-b border-black shadow-[0_1px_0_rgba(255,255,255,0.04)]"
                    />
                  ))}
                </div>
                {/* ASDF Row */}
                <div className="grid grid-cols-13 gap-0.5 sm:gap-1 h-3.5 sm:h-6">
                  {Array.from({ length: 13 }).map((_, i) => (
                    <div
                      key={i}
                      className="bg-[#131418] rounded-[2px] border-b border-black shadow-[0_1px_0_rgba(255,255,255,0.04)]"
                    />
                  ))}
                </div>
                {/* Bottom Row with Spacebar */}
                <div className="flex gap-1 h-3.5 sm:h-6">
                  <div className="w-8 sm:w-12 bg-[#131418] rounded-[2px]" />
                  <div className="w-8 sm:w-12 bg-[#131418] rounded-[2px]" />
                  <div className="w-9 sm:w-14 bg-[#131418] rounded-[2px]" />
                  <div className="flex-1 bg-[#16171D] rounded-[2px] border-b border-black shadow-[0_1px_0_rgba(255,255,255,0.06)]" />
                  <div className="w-9 sm:w-14 bg-[#131418] rounded-[2px]" />
                  <div className="w-8 sm:w-12 bg-[#131418] rounded-[2px]" />
                  <div className="w-10 sm:w-14 bg-[#131418] rounded-[2px]" />
                </div>
              </div>

              {/* Right Speaker Grill */}
              <div className="w-4 sm:w-9 h-3/4 rounded-sm bg-radial-dots opacity-45 border border-white/[0.05]" />
            </div>

            {/* Massive Force Touch Trackpad */}
            <div className="w-2/5 sm:w-1/3 aspect-[1.5/1] mx-auto mt-2 sm:mt-4 rounded-xl bg-[#0F1014] border border-white/[0.08] shadow-[inset_0_1px_1px_rgba(255,255,255,0.08)]" />
          </div>

          {/* =====================================================
              2. THE PHYSICALLY HINGED LID
              Positioned at top of base (y = -height)
              Pivots around bottom edge (transform-origin: 50% 100%)
              When closed: rotateX(40deg) (resting parallel on base)
              When open: rotateX(-10deg) (swings up to ~105deg)
              ===================================================== */}
          <div
            ref={lidRef}
            style={{
              transformStyle: 'preserve-3d',
              transformOrigin: '50% 100%', // Exact rear hinge axis
              transform: 'rotateX(40deg)', // Closed: rests flat on top of the keyboard base
            }}
            className="absolute top-[-200px] xs:top-[-230px] sm:top-[-360px] md:top-[-450px] lg:top-[-500px] left-0 w-full h-[200px] xs:h-[230px] sm:h-[360px] md:h-[450px] lg:h-[500px] rounded-[18px] sm:rounded-[24px] transition-transform will-change-transform z-30 shadow-2xl"
          >
            {/* -------------------------------------------------
                A. INNER LIQUID RETINA DISPLAY (Visible when open)
                ------------------------------------------------- */}
            <div
              ref={screenContentRef}
              style={{ opacity: 0 }}
              className="absolute inset-0 rounded-[18px] sm:rounded-[24px] bg-[#050507] border border-white/[0.20] p-2 sm:p-3.5 flex flex-col overflow-hidden shadow-2xl transition-opacity z-20"
            >
              {/* Inner Screen Display Surface */}
              <div className="relative flex-1 w-full rounded-xl bg-[#090A0E] border border-black overflow-hidden flex flex-col justify-between shadow-inner">
                {/* Desktop Wallpaper Texture */}
                <div className="absolute inset-0 bg-gradient-to-b from-[#13151D] via-[#090A0D] to-[#060709] opacity-95" />
                <div className="absolute inset-0 bg-[radial-gradient(ellipse_at_top,_var(--tw-gradient-stops))] from-red-950/25 via-transparent to-transparent pointer-events-none" />

                {/* NATIVE macOS MENU BAR */}
                <div className="relative z-40 w-full h-5 sm:h-7 px-3 bg-black/75 backdrop-blur-md flex items-center justify-between text-[8px] sm:text-[11px] font-mono text-[#D6D7DC] border-b border-white/[0.05]">
                  <div className="flex items-center gap-2 sm:gap-3.5">
                    <span className="text-[10px] sm:text-[13px] text-white"></span>
                    <span className="font-semibold text-white">Finder</span>
                    <span className="hidden sm:inline opacity-70">File</span>
                    <span className="hidden sm:inline opacity-70">Edit</span>
                    <span className="hidden sm:inline opacity-70">View</span>
                    <span className="hidden sm:inline opacity-70">Go</span>
                    <span className="hidden md:inline opacity-70">Window</span>
                    <span className="hidden md:inline opacity-70">Help</span>
                  </div>

                  <div className="flex items-center gap-2 sm:gap-3 text-[9px] sm:text-[10px]">
                    <div className="flex items-center gap-1 px-1.5 py-0.5 rounded-full bg-white/[0.08] text-white/90">
                      <span className="w-1.5 h-1.5 rounded-full bg-[#E53945] animate-pulse" />
                      <span className="text-[8px] sm:text-[9px] font-mono">Spidey-Notch Active</span>
                    </div>
                    <span className="hidden sm:inline opacity-70">100%</span>
                    <span className="opacity-90">Fri 9:41 AM</span>
                  </div>
                </div>

                {/* PHYSICAL HARDWARE NOTCH (Centered at top) */}
                <div className="absolute top-0 left-1/2 -translate-x-1/2 z-50 flex flex-col items-center">
                  {/* Collapsed Hardware Notch */}
                  <div
                    ref={notchCollapsedRef}
                    className="w-20 sm:w-36 h-4 sm:h-6 bg-black rounded-b-xl flex items-center justify-center gap-2 px-3 border-x border-b border-white/[0.08] shadow-lg"
                  >
                    <div className="w-1.5 sm:w-2 h-1.5 sm:h-2 rounded-full bg-[#15171C] border border-white/20 relative flex items-center justify-center">
                      <div className="w-0.5 h-0.5 rounded-full bg-emerald-400" />
                    </div>
                    <div className="w-1 sm:w-1.5 h-1 sm:h-1.5 rounded-full bg-[#111215]" />
                  </div>

                  {/* =============================================
                      EXPANDED SPIDEY-NOTCH HUD WINDOW
                      (Contains the 10-tab navigation & screenshots)
                      ============================================= */}
                  <div
                    ref={notchExpandedRef}
                    style={{ opacity: 0 }}
                    className="relative w-[290px] xs:w-[335px] sm:w-[570px] md:w-[710px] lg:w-[820px] -mt-1 origin-top transition-transform shadow-[0_25px_70px_rgba(0,0,0,0.98)]"
                  >
                    <div className="relative rounded-b-2xl overflow-hidden border-x border-b border-[#E53945]/50 bg-[#0B0C10] shadow-[0_0_35px_rgba(229,57,69,0.25)] flex flex-col">
                      {/* Top App Header with Authentic Spidey Emblem and Status */}
                      <div className="px-2.5 sm:px-4 pt-2 pb-1.5 bg-[#0e0f14] border-b border-white/[0.06] flex items-center justify-between text-[9px] sm:text-xs">
                        <div className="flex items-center gap-2">
                          <div className="w-4 h-4 rounded-full bg-[#E53945] flex items-center justify-center shadow-[0_0_8px_#E53945]">
                            <div className="w-1.5 h-1.5 rounded-full bg-white" />
                          </div>
                          <span className="font-mono font-bold tracking-wider text-white text-[10px] sm:text-xs">
                            SPIDEY-NOTCH <span className="text-[#46C9E8] font-normal">PRO</span>
                          </span>
                        </div>

                        {/* Audio Wave Indicator */}
                        <div className="flex items-center gap-0.5 h-3">
                          <span className="w-0.5 h-1.5 bg-[#E53945] animate-pulse" />
                          <span className="w-0.5 h-3 bg-[#E53945]" />
                          <span className="w-0.5 h-2 bg-[#E53945] animate-pulse" />
                          <span className="w-0.5 h-2.5 bg-[#E53945]" />
                        </div>

                        <div className="flex items-center gap-2 text-[9px] sm:text-[10px] font-mono text-[#92959B]">
                          <span className="text-[#46C9E8]">ACTIVE // WEB: 2026</span>
                          <span>78%</span>
                        </div>
                      </div>

                      {/* AUTHENTIC 10-MODULE TAB NAVIGATION BAR (Inside the app window) */}
                      <div className="px-1.5 sm:px-3 py-1.5 bg-[#090A0D] border-b border-white/[0.05] flex items-center gap-1 sm:gap-1.5 overflow-x-auto no-scrollbar">
                        {MODULES.map((mod, i) => {
                          const isActive = activeModuleIndex === i;
                          return (
                            <button
                              key={mod.id}
                              onClick={() => handleTabClick(i)}
                              className={`px-2 sm:px-2.5 py-1 rounded-md text-[8px] sm:text-[10px] font-mono tracking-wide transition-all duration-200 whitespace-nowrap border flex items-center gap-1 ${
                                isActive
                                  ? 'bg-[#121E28] text-[#25D9FF] border-[#25D9FF] shadow-[0_0_12px_rgba(37,217,255,0.35)] font-semibold'
                                  : 'bg-[#101116] text-[#8A8D96] border-white/[0.04] hover:text-white hover:border-white/10'
                              }`}
                            >
                              <span>{mod.tabLabel}</span>
                            </button>
                          );
                        })}
                      </div>

                      {/* LIVE PRODUCT SCREENSHOT DISPLAY */}
                      <div className="relative w-full h-[120px] xs:h-[145px] sm:h-[240px] md:h-[300px] lg:h-[340px] bg-[#07080B] flex items-center justify-center p-1 sm:p-2 overflow-hidden">
                        {MODULES.map((mod, i) => {
                          const isCurrent = activeModuleIndex === i;
                          return (
                            <div
                              key={mod.id}
                              className={`absolute inset-0 flex items-center justify-center p-1 sm:p-2 transition-opacity duration-300 ${
                                isCurrent ? 'opacity-100 z-10' : 'opacity-0 z-0 pointer-events-none'
                              }`}
                            >
                              <img
                                src={mod.screenshot}
                                alt={mod.name}
                                className="w-full h-full object-contain filter brightness-[1.03] contrast-[1.04] drop-shadow-[0_10px_25px_rgba(0,0,0,0.9)]"
                                loading="eager"
                              />
                            </div>
                          );
                        })}
                      </div>
                    </div>
                  </div>
                </div>

                {/* Simulated Interactive Mouse Cursor */}
                <div
                  ref={cursorRef}
                  style={{
                    transform: 'translate(110px, 130px)',
                    opacity: 0,
                  }}
                  className="absolute z-50 pointer-events-none drop-shadow-[0_4px_8px_rgba(0,0,0,0.8)]"
                >
                  <svg
                    className="w-5 sm:w-6 h-5 sm:h-6 text-white filter drop-shadow-[0_2px_4px_rgba(0,0,0,0.9)]"
                    viewBox="0 0 24 24"
                    fill="none"
                  >
                    <path
                      d="M5.5 3.5L18.5 14.5L12.5 15.5L9.5 21.5L6.5 20.5L9.5 14.5L5.5 3.5Z"
                      fill="white"
                      stroke="#08090B"
                      strokeWidth="1.5"
                      strokeLinejoin="round"
                    />
                  </svg>
                </div>

                {/* Subtle macOS Desktop hint */}
                <div className="relative z-10 p-3 sm:p-5 flex flex-col justify-end items-start opacity-25">
                  <span className="text-[9px] sm:text-[11px] font-mono text-white/50 tracking-wider">
                    macOS Sonoma // Active Mission
                  </span>
                </div>
              </div>
            </div>

            {/* -------------------------------------------------
                B. OUTER ALUMINUM SHELL (Visible when lid is closed)
                ------------------------------------------------- */}
            <div
              ref={lidShellRef}
              className="absolute inset-0 rounded-[18px] sm:rounded-[24px] bg-gradient-to-tr from-[#16181E] via-[#242732] to-[#111216] border border-white/[0.22] shadow-[0_30px_70px_rgba(0,0,0,0.95),inset_0_1px_1px_rgba(255,255,255,0.25)] flex items-center justify-center p-6 sm:p-8 overflow-hidden z-25 pointer-events-none"
            >
              {/* Brushed Aluminum Specular Streak */}
              <div className="absolute inset-0 bg-gradient-to-br from-white/[0.08] via-transparent to-black/30 pointer-events-none" />

              {/* Polished Apple Emblem */}
              <div className="relative flex flex-col items-center justify-center">
                <svg
                  className="w-12 h-12 sm:w-16 sm:h-16 text-[#8E93A0] drop-shadow-[0_2px_8px_rgba(0,0,0,0.9)]"
                  viewBox="0 0 170 170"
                  fill="currentColor"
                >
                  <path d="M150.37 130.25c-2.45 5.66-5.35 10.87-8.71 15.66-4.58 6.53-8.33 11.05-11.22 13.56-4.48 4.12-9.28 6.23-14.42 6.35-3.69 0-8.14-1.05-13.32-3.18-5.19-2.12-9.97-3.17-14.34-3.17-4.58 0-9.49 1.05-14.75 3.17-5.26 2.13-9.5 3.24-12.74 3.35-4.35.13-9.16-1.9-14.42-6.08-3.7-3.07-7.8-8.08-12.31-15.03-6.52-10.02-11.75-21.73-15.68-35.12-3.93-13.39-5.9-25.96-5.9-37.72 0-14.39 3.6-26.4 10.79-36.04 7.2-9.64 16.29-14.57 27.27-14.79 4.8.12 10.09 1.34 15.86 3.66 5.77 2.33 9.4 3.55 10.88 3.66 2.05-.23 5.86-1.51 11.44-3.83 5.58-2.33 10.59-3.43 15.03-3.32 10.46.46 19.16 4.09 26.11 10.88 6.95 6.79 11.2 14.89 12.76 24.31-9.28 5.61-13.84 13.3-13.68 23.07.16 8.35 3.42 15.34 9.78 20.97 6.36 5.63 13.88 8.92 22.56 9.87-1.74 5.76-4.01 11.95-6.81 18.57zM119.22 33.15c0-6.72 2.37-13.06 7.11-19.01 4.74-5.95 10.74-9.87 18-11.76.65 6.07-.63 12.26-3.84 18.57-3.21 6.31-8.17 10.77-14.88 13.38-1.5-.44-3.25-.97-5.25-1.59-1.99-.63-3.37-1.12-4.14-1.46z" />
                </svg>
              </div>

              {/* Laser etched signature */}
              <div className="absolute bottom-3 sm:bottom-5 left-1/2 -translate-x-1/2 text-[9px] sm:text-[10px] font-mono tracking-widest text-white/40 uppercase whitespace-nowrap">
                MacBook Pro // Apple Silicon
              </div>
            </div>
          </div>
        </div>
      </div>

      {/* Bottom Scroll Prompt */}
      <div
        ref={promptRef}
        className="relative z-30 flex flex-col items-center gap-1.5 text-center pointer-events-none transition-all duration-300"
      >
        <span className="text-[10px] sm:text-[11px] font-mono tracking-widest text-[#92959B] uppercase flex items-center gap-1.5">
          <span>Scroll to open the MacBook</span>
          <ArrowDown className="w-3 h-3 text-[#E53945] animate-bounce" />
        </span>
      </div>
    </section>
  );
};
