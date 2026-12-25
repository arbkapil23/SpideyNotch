import React, { useRef, useState, useEffect, useMemo } from 'react';
import { Canvas, useFrame, useThree } from '@react-three/fiber';
import { ContactShadows, Environment } from '@react-three/drei';
import * as THREE from 'three';
import gsap from 'gsap';
import { ScrollTrigger } from 'gsap/ScrollTrigger';
import Lenis from 'lenis';
import {
  ChevronDown,
  ArrowRight,
  Calendar,
  Sliders,
  FileText,
  Music,
  Timer,
  FolderDown,
  Clipboard,
  Newspaper,
  Camera,
  CheckCircle2,
  Sparkles,
  Bot,
  ListTodo
} from 'lucide-react';
import { MacBookStudioView } from './MacBookStudioView';
import { SpideyWebLattice3D } from './SpideyWebLattice3D';
import { SPIDEY_MODULES } from '../types/modules';

gsap.registerPlugin(ScrollTrigger);

// -------------------------------------------------------------
// DYNAMIC 3D CAMERA RIG (Smooth 60/120fps with Zero React Re-renders)
// -------------------------------------------------------------
interface CameraRigProps {
  progressRef: React.MutableRefObject<number>;
}

const CameraRig: React.FC<CameraRigProps> = ({ progressRef }) => {
  const { camera } = useThree();

  useFrame(() => {
    const progress = progressRef.current;

    // Responsive camera position:
    // Act 1 (0.00 - 0.22): Awakening Overview [0, 1.15, 2.50] -> [0, 1.15, 2.20]
    // Act 2 (0.22 - 0.36): Push-in to Screen [0, 1.15, 2.20] -> [0, 1.28, 0.78]
    // Act 3 (0.36 - 0.82): UPPER-MIDDLE NOTCH HERO ZOOM [0, 1.28, 0.78], lookAt: [0, 1.22, -0.95]
    // Act 4 (0.82 - 1.00): Hero Overview Pullback [0, 1.15, 2.75], lookAt: [0, 0.85, -0.65]
    let targetX = 0;
    let targetY = 1.15;
    let targetZ = 2.50;
    let lookY = 0.05;
    let lookZ = 0.15;

    if (progress < 0.22) {
      const t = progress / 0.22;
      targetY = THREE.MathUtils.lerp(1.15, 1.15, t);
      targetZ = THREE.MathUtils.lerp(2.50, 2.20, t);
      lookY = THREE.MathUtils.lerp(0.05, 0.70, t);
      lookZ = THREE.MathUtils.lerp(0.15, -0.40, t);
    } else if (progress < 0.36) {
      const t = (progress - 0.22) / 0.14;
      // Smoothly push into the upper-middle notch area
      targetY = THREE.MathUtils.lerp(1.15, 1.28, t);
      targetZ = THREE.MathUtils.lerp(2.20, 0.78, t);
      lookY = THREE.MathUtils.lerp(0.70, 1.22, t);
      lookZ = THREE.MathUtils.lerp(-0.40, -0.95, t);
    } else if (progress < 0.82) {
      // Act 3: Zoomed in to Upper Middle Notch Region where Spidey-Notch hangs
      targetY = 1.28;
      targetZ = 0.78;
      lookY = 1.22;
      lookZ = -0.95;
    } else {
      // Act 4: Pull back to full hero overview (both screen and keyboard in frame)
      const t = Math.min(1, (progress - 0.82) / 0.14);
      targetY = THREE.MathUtils.lerp(1.28, 1.15, t);
      targetZ = THREE.MathUtils.lerp(0.78, 2.75, t);
      lookY = THREE.MathUtils.lerp(1.22, 0.85, t);
      lookZ = THREE.MathUtils.lerp(-0.95, -0.65, t);
    }

    camera.position.x = THREE.MathUtils.lerp(camera.position.x, targetX, 0.12);
    camera.position.y = THREE.MathUtils.lerp(camera.position.y, targetY, 0.12);
    camera.position.z = THREE.MathUtils.lerp(camera.position.z, targetZ, 0.12);
    camera.lookAt(targetX, lookY, lookZ);
  });

  return null;
};

// -------------------------------------------------------------
// MASTER CINEMATIC STAGE
// -------------------------------------------------------------
export const CinematicMasterStage: React.FC = () => {
  const containerRef = useRef<HTMLDivElement>(null);
  const canvasContainerRef = useRef<HTMLDivElement>(null);
  const scrollProgressRef = useRef<number>(0);
  const activeIndexRef = useRef<number>(0);
  const notchScreenRef = useRef<{ x: number; y: number } | null>(null);

  // Discrete React state ONLY updated when tab index changes (not on every scroll frame)
  const [activeModuleIndex, setActiveModuleIndex] = useState(0);
  const [currentProgress, setCurrentProgress] = useState(0);
  const [responsiveFov, setResponsiveFov] = useState(42);

  useEffect(() => {
    const handleResize = () => {
      if (window.innerWidth < 640) {
        setResponsiveFov(56);
      } else if (window.innerWidth < 1024) {
        setResponsiveFov(48);
      } else {
        setResponsiveFov(42);
      }
    };
    handleResize();
    window.addEventListener('resize', handleResize);
    return () => window.removeEventListener('resize', handleResize);
  }, []);

  useEffect(() => {
    const lenis = new Lenis({
      duration: 1.0,
      easing: (t) => Math.min(1, 1.001 - Math.pow(2, -10 * t)),
      orientation: 'vertical',
      smoothWheel: true,
    });

    let rafId: number;
    function raf(time: number) {
      lenis.raf(time);
      rafId = requestAnimationFrame(raf);
    }
    rafId = requestAnimationFrame(raf);

    if (containerRef.current) {
      const trigger = ScrollTrigger.create({
        trigger: containerRef.current,
        start: 'top top',
        end: 'bottom bottom',
        scrub: 0.3,
        onUpdate: (self) => {
          const p = self.progress;
          scrollProgressRef.current = p;

          // Update module index across all 12 modules (0.32 - 0.84 range)
          if (p >= 0.32 && p <= 0.84) {
            const normalized = (p - 0.32) / 0.52;
            const idx = Math.min(SPIDEY_MODULES.length - 1, Math.max(0, Math.floor(normalized * SPIDEY_MODULES.length)));
            if (idx !== activeIndexRef.current) {
              activeIndexRef.current = idx;
              setActiveModuleIndex(idx);
            }
          }

          // Progress update for DOM overlays
          setCurrentProgress(p);
        },
      });

      return () => {
        trigger.kill();
        lenis.destroy();
        cancelAnimationFrame(rafId);
      };
    }
  }, []);

  // Determine active display texture:
  // Before Act 2 (progress < 0.24): clean standby desktop with notch closed
  // From Act 2 onwards: active module composited onto authentic macOS desktop
  const activeModule = SPIDEY_MODULES[activeModuleIndex] || SPIDEY_MODULES[0];
  const activeTexture = useMemo(() => {
    if (currentProgress < 0.255) {
      return '/desktop-screens/clean-standby.webp';
    }
    return activeModule.paths.webp || activeModule.paths.png;
  }, [currentProgress, activeModule]);

  // Animated Cursor gliding directly and fully into the physical notch aperture
  const cursorState = useMemo(() => {
    // Visible during Act 1 lid opening completion into Act 2 notch click (0.19 to 0.28)
    if (currentProgress < 0.19 || currentProgress > 0.28) {
      return { visible: false, x: 0, y: 0, targetX: 0, targetY: 0, clicking: false, ripple: false, opacity: 0 };
    }

    // t progresses from 0 (at p=0.19) to 1.0 (at p=0.255)
    const t = Math.min(1, Math.max(0, (currentProgress - 0.19) / 0.065));
    const smoothT = t * t * (3 - 2 * t);

    // Target coordinates from real-time 3D projection of notchTarget
    const targetX = notchScreenRef.current?.x ?? (canvasContainerRef.current ? canvasContainerRef.current.clientWidth / 2 : window.innerWidth / 2);
    const targetY = notchScreenRef.current?.y ?? (canvasContainerRef.current ? canvasContainerRef.current.clientHeight * 0.075 : 60);

    // Start cursor 80px to the right and 240px below the notch (over trackpad/keyboard)
    const startX = targetX + 80;
    const startY = targetY + 240;

    const currentX = THREE.MathUtils.lerp(startX, targetX, smoothT);
    const currentY = THREE.MathUtils.lerp(startY, targetY, smoothT);

    const isAtNotch = t >= 0.95;
    const opacity = currentProgress > 0.265 ? Math.max(0, 1 - (currentProgress - 0.265) / 0.015) : 1;

    return {
      visible: true,
      x: currentX,
      y: currentY,
      targetX,
      targetY,
      clicking: isAtNotch,
      ripple: isAtNotch,
      opacity,
    };
  }, [currentProgress]);

  // Tab switch handler
  const handleSelectModule = (index: number) => {
    activeIndexRef.current = index;
    setActiveModuleIndex(index);
    if (containerRef.current) {
      const startP = 0.32;
      const step = 0.52 / SPIDEY_MODULES.length;
      const targetP = startP + index * step + step * 0.5;
      const totalH = containerRef.current.offsetHeight - window.innerHeight;
      window.scrollTo({
        top: containerRef.current.offsetTop + targetP * totalH,
        behavior: 'smooth',
      });
    }
  };

  const getModuleIcon = (id: string, color: string) => {
    const props = { className: 'w-3.5 h-3.5', style: { color } };
    switch (id) {
      case 'spidey-ai': return <Bot {...props} />;
      case 'teleprompter': return <Camera {...props} />;
      case 'web-shelf': return <FolderDown {...props} />;
      case 'web-reminders': return <ListTodo {...props} />;
      case 'apple-notes': return <FileText {...props} />;
      case 'clipboard': return <Clipboard {...props} />;
      case 'multiverse-calendar': return <Calendar {...props} />;
      case 'focus-timer': return <Timer {...props} />;
      case 'spider-beats': return <Music {...props} />;
      case 'web-controls': return <Sliders {...props} />;
      case 'mask-glance': return <Camera {...props} />;
      case 'daily-bugle': return <Newspaper {...props} />;
      default: return <Sparkles {...props} />;
    }
  };

  return (
    <div
      ref={containerRef}
      id="awakening"
      className="relative w-full h-[620vh] bg-[#08090D] overflow-clip"
    >
      <div id="showcase" className="absolute top-[168vh] h-px" aria-hidden="true" />
      {/* Sticky 100vh Stage Viewport */}
      <div className="sticky top-0 w-full h-screen flex flex-col justify-between items-center overflow-hidden z-20 pt-16 sm:pt-20">
        {/* Subtle Spider-Verse Tech Lab Ambient Backdrop */}
        <div className="absolute inset-0 bg-web-radial pointer-events-none z-0" />
        <div className="absolute inset-0 bg-web-grid opacity-35 pointer-events-none z-0" />

        {/* ----------------------------------------------------------- */}
        {/* ACT 1: HERO TYPOGRAPHY (Visible at start)                   */}
        {/* ----------------------------------------------------------- */}
        <div
          className="absolute top-24 left-0 right-0 z-30 max-w-4xl mx-auto px-6 text-center pointer-events-none transition-opacity duration-300"
          style={{
            opacity: Math.max(0, 1 - currentProgress / 0.12),
            transform: `translateY(${currentProgress * -70}px)`,
          }}
        >
          {/* Eyebrow */}
          <div className="inline-flex items-center gap-2 px-3 py-1 rounded-full bg-[#12141A] border border-[#E83345]/30 mb-5 shadow-[0_0_12px_rgba(232,51,69,0.15)]">
            <span className="w-1.5 h-1.5 rounded-full bg-[#E83345]" />
            <span className="text-[11px] font-mono tracking-widest text-[#9A969C] uppercase">
              SPIDEY-NOTCH // MACOS PRODUCTIVITY
            </span>
          </div>

          {/* Headline */}
          <h1 className="text-4xl sm:text-6xl md:text-7xl font-medium tracking-tight text-[#F1F0ED] mb-4 leading-[1.05]">
            Your Mac.
            <br />
            <span className="text-[#9A969C]">A little more super.</span>
          </h1>

          {/* Supporting copy */}
          <p className="text-base sm:text-lg text-[#9A969C] max-w-xl mx-auto leading-relaxed mb-6 font-sans">
            Transform your MacBook&apos;s notch into your personal productivity command center.
          </p>

          {/* Scroll CTA indicator */}
          <div className="inline-flex items-center gap-2 text-xs font-mono text-[#E83345] tracking-wider uppercase animate-pulse">
            <ChevronDown className="w-3.5 h-3.5" />
            <span>Scroll to awaken</span>
          </div>
        </div>

        {/* ----------------------------------------------------------- */}
        {/* 3D WEBGL MACBOOK PRO SCENE WITH SPIDER-MAN 3D WEB LATTICE   */}
        {/* ----------------------------------------------------------- */}
        <div
          ref={canvasContainerRef}
          className="relative z-10 w-full flex-1 flex items-center justify-center min-h-[380px]"
        >
          <Canvas
            shadows
            dpr={[1, 1.5]}
            gl={{ antialias: true, powerPreference: 'high-performance' }}
            camera={{ position: [0, 0.88, 2.7], fov: responsiveFov }}
            className="w-full h-full"
          >
            <ambientLight intensity={0.8} />

            {/* Main Studio Key Light */}
            <directionalLight
              position={[5, 10, 5]}
              intensity={2.0}
              castShadow
              shadow-mapSize={[1024, 1024]}
              shadow-bias={-0.0001}
            />

            {/* Spider-Verse Crimson Rim Light */}
            <directionalLight position={[-6, 4, -3]} intensity={1.4} color="#E83345" />

            {/* Suit Cyan Front Fill */}
            <pointLight position={[0, 2.0, 1.4]} intensity={0.65} color="#35C8F2" />

            {/* Camera Controller reading directly from scrollProgressRef */}
            <CameraRig progressRef={scrollProgressRef} />

            {/* Atmospheric 3D Spider-Man Web Filament Lattice */}
            <SpideyWebLattice3D progressRef={scrollProgressRef} />

            {/* Procedural High-Fidelity 16-Inch MacBook Studio with Screen Glass */}
            <MacBookStudioView
              progressRef={scrollProgressRef}
              activeTextureUrl={activeTexture}
              notchScreenRef={notchScreenRef}
            />

            {/* Ground Contact Shadows beneath stationary unibody base */}
            <ContactShadows
              position={[0, -0.222, 0.15]}
              opacity={0.85}
              scale={7.0}
              blur={2.2}
              far={1.6}
            />

            <Environment preset="city" />
          </Canvas>

          {/* Act 2: Realistic Animated Cursor entering fully into physical notch */}
          {cursorState.visible && (
            <div
              className="absolute pointer-events-none z-30 transition-transform duration-75"
              style={{
                left: `${cursorState.x}px`,
                top: `${cursorState.y}px`,
                opacity: cursorState.opacity,
                transform: `translate(-3px, -3px) ${cursorState.clicking ? 'scale(0.88)' : 'scale(1)'}`,
              }}
            >
              <svg
                width="22"
                height="22"
                viewBox="0 0 24 24"
                fill="white"
                stroke="#000000"
                strokeWidth="1.2"
                className="drop-shadow-[0_2px_8px_rgba(0,0,0,0.85)] -rotate-12 origin-top-left"
              >
                <path d="M3 3l7 18 3-7 7-3L3 3z" />
              </svg>
            </div>
          )}

          {/* Notch Click Ripple Effect right at the physical notch */}
          {cursorState.ripple && (
            <div
              className="absolute pointer-events-none z-25 -translate-x-1/2 -translate-y-1/2 rounded-full border border-[#35C8F2] animate-ping"
              style={{
                left: `${cursorState.targetX}px`,
                top: `${cursorState.targetY}px`,
                width: '36px',
                height: '36px',
              }}
            />
          )}
        </div>

        {/* ----------------------------------------------------------- */}
        {/* ACT 3: DOCKED INTERACTIVE MODULE CONTROLLER & TELEMETRY     */}
        {/* ----------------------------------------------------------- */}
        {currentProgress >= 0.30 && currentProgress <= 0.86 && (
          <div
            className="relative z-30 w-full max-w-6xl mx-auto px-4 sm:px-6 pb-6 pointer-events-auto transition-all duration-300"
          >
            {/* 12-Tab Cyber Navigation Strip */}
            <div className="flex items-center justify-between gap-1 p-1.5 rounded-xl bg-[#0D0E12]/95 border border-white/[0.08] backdrop-blur-md shadow-2xl mb-3 overflow-x-auto scrollbar-none">
              {SPIDEY_MODULES.map((mod, idx) => {
                const isActive = idx === activeModuleIndex;
                return (
                  <button
                    key={mod.id}
                    aria-pressed={isActive}
                    onClick={() => handleSelectModule(idx)}
                    className={`relative flex items-center gap-1.5 px-2.5 py-1.5 rounded-lg text-xs font-mono whitespace-nowrap transition-all duration-200 ${
                      isActive
                        ? 'text-white bg-[#161822] shadow-md font-semibold'
                        : 'text-gray-400 hover:text-gray-200 hover:bg-white/[0.03]'
                    }`}
                  >
                    {isActive && (
                      <span
                        className="absolute inset-0 rounded-lg border"
                        style={{
                          borderColor: `${mod.accentColor}90`,
                          boxShadow: `0 0 12px ${mod.accentColor}30`,
                        }}
                      />
                    )}
                    {getModuleIcon(mod.id, isActive ? mod.accentColor : '#656267')}
                    <span className="relative z-10">{mod.title}</span>
                    {isActive && (
                      <span
                        className="w-1.5 h-1.5 rounded-full ml-0.5"
                        style={{ backgroundColor: mod.accentColor }}
                      />
                    )}
                  </button>
                );
              })}
            </div>

            {/* Active Module Editorial Telemetry Card */}
            <div className="p-4 sm:p-5 rounded-xl bg-[#0D0E12]/90 border border-white/[0.08] backdrop-blur-md shadow-2xl flex flex-col md:flex-row items-start md:items-center justify-between gap-4">
              <div className="flex flex-col text-left">
                <div className="flex items-center gap-2 mb-1">
                  <span
                    className="w-2 h-2 rounded-full"
                    style={{ backgroundColor: activeModule.accentColor }}
                  />
                  <span className="text-[10.5px] font-mono tracking-widest text-[#9A969C] uppercase">
                    MODULE {activeModuleIndex < 9 ? `0${activeModuleIndex + 1}` : `${activeModuleIndex + 1}`} // {activeModule.category} // {activeModule.badge}
                  </span>
                </div>
                <h3 className="text-xl font-medium text-white tracking-tight">
                  {activeModule.title}
                </h3>
                <p className="text-xs text-[#9A969C] mt-1 max-w-lg leading-relaxed">
                  {activeModule.description}
                </p>
              </div>

              {/* Verified Technical Badges */}
              <div className="flex flex-wrap items-center gap-3 text-xs font-mono text-[#9A969C]">
                {activeModule.features.slice(0, 2).map((feat, fidx) => (
                  <div
                    key={fidx}
                    className="flex items-center gap-1.5 px-3 py-1.5 rounded-lg bg-[#14161E] border border-white/[0.06] text-[11px]"
                  >
                    <CheckCircle2 className="w-3.5 h-3.5 text-[#35C8F2]" />
                    <span className="text-gray-300">{feat}</span>
                  </div>
                ))}


              </div>
            </div>
          </div>
        )}

        {/* ----------------------------------------------------------- */}
        {/* ACT 4: FINAL REVEAL ACTION                                  */}
        {/* ----------------------------------------------------------- */}
        {currentProgress > 0.85 && (
          <div className="relative z-30 w-full max-w-xl mx-auto px-6 pb-8 text-center pointer-events-auto transition-opacity duration-300">
            <a
              href="#download"
              className="inline-flex items-center gap-2 px-8 py-3.5 rounded-xl bg-gradient-to-r from-[#E83345] to-[#B01826] text-white font-mono text-sm font-semibold tracking-wide shadow-[0_0_30px_rgba(232,51,69,0.5)] hover:scale-105 transition-all"
            >
              <span>Download Spidey-Notch</span>
              <ArrowRight className="w-4 h-4" />
            </a>
          </div>
        )}
      </div>
    </div>
  );
};
