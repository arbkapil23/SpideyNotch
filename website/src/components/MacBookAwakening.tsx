import React, { useEffect, useRef } from 'react';
import gsap from 'gsap';
import { ScrollTrigger } from 'gsap/ScrollTrigger';
import { ArrowDown } from 'lucide-react';

gsap.registerPlugin(ScrollTrigger);

export const MacBookAwakening: React.FC = () => {
  const containerRef = useRef<HTMLDivElement>(null);
  const textRef = useRef<HTMLDivElement>(null);
  const stageRef = useRef<HTMLDivElement>(null);
  const lidRef = useRef<HTMLDivElement>(null);
  const screenGlowRef = useRef<HTMLDivElement>(null);
  const cursorRef = useRef<HTMLDivElement>(null);
  const notchCollapsedRef = useRef<HTMLDivElement>(null);
  const notchExpandedRef = useRef<HTMLDivElement>(null);
  const promptRef = useRef<HTMLDivElement>(null);

  useEffect(() => {
    const ctx = gsap.context(() => {
      // Main pinned timeline for Act One
      const tl = gsap.timeline({
        scrollTrigger: {
          trigger: containerRef.current,
          start: 'top top',
          end: '+=2400',
          pin: true,
          scrub: 1,
          anticipatePin: 1,
        },
      });

      // 0% -> 30%: Closed lid rotates UPWARD from 48deg (resting on base) to -12deg (upright facing user)
      tl.to(
        lidRef.current,
        {
          rotateX: -12,
          ease: 'power2.inOut',
          duration: 3,
        },
        0
      );

      // Camera push and subtle stage tilt to bring screen straight-on
      tl.to(
        stageRef.current,
        {
          scale: 1.15,
          y: 20,
          rotateX: 8,
          ease: 'power1.inOut',
          duration: 3,
        },
        0
      );

      // Screen turns on and illuminates
      tl.to(
        screenGlowRef.current,
        {
          opacity: 1,
          duration: 1.8,
          ease: 'power2.out',
        },
        0.8
      );

      // Fade out scroll instruction and intro title smoothly
      tl.to(
        promptRef.current,
        {
          opacity: 0,
          y: -20,
          duration: 1,
          ease: 'power2.in',
        },
        0.5
      );

      tl.to(
        textRef.current,
        {
          opacity: 0.1,
          y: -40,
          duration: 2,
          ease: 'power1.out',
        },
        0.8
      );

      // 30% -> 60%: Cursor glides up toward the MacBook notch
      tl.to(
        cursorRef.current,
        {
          opacity: 1,
          x: 0,
          y: -160,
          duration: 2.5,
          ease: 'power2.out',
        },
        3
      );

      // 60% -> 70%: Cursor reaches notch and pulses hover
      tl.to(
        cursorRef.current,
        {
          scale: 0.88,
          duration: 0.4,
          ease: 'power1.inOut',
          yoyo: true,
          repeat: 1,
        },
        5.5
      );

      // 65% -> 95%: Notch activates and expands into full Spidey-Notch HUD!
      tl.to(
        notchCollapsedRef.current,
        {
          opacity: 0,
          scaleY: 0,
          duration: 0.4,
          ease: 'power2.in',
        },
        6
      );

      tl.fromTo(
        notchExpandedRef.current,
        {
          opacity: 0,
          scaleY: 0.15,
          scaleX: 0.4,
          transformOrigin: 'top center',
        },
        {
          opacity: 1,
          scaleY: 1,
          scaleX: 1,
          duration: 3,
          ease: 'power3.out',
        },
        6.2
      );

      // Camera zooms right into the expanded HUD for transition into Act Two
      tl.to(
        stageRef.current,
        {
          scale: 1.5,
          y: 70,
          rotateX: 4,
          duration: 3,
          ease: 'power2.inOut',
        },
        6.5
      );

      // Fade out cursor as HUD takes over
      tl.to(
        cursorRef.current,
        {
          opacity: 0,
          duration: 0.8,
        },
        7.5
      );
    }, containerRef);

    return () => ctx.revert();
  }, []);

  return (
    <section
      id="awakening"
      ref={containerRef}
      className="relative w-full h-screen bg-[#08090B] overflow-hidden flex flex-col items-center justify-between pt-24 pb-8 select-none"
    >
      {/* Subtle atmospheric ambient glow */}
      <div className="absolute top-1/4 left-1/2 -translate-x-1/2 w-[700px] h-[400px] bg-red-950/10 blur-[140px] pointer-events-none rounded-full" />
      <div className="absolute top-1/2 left-1/2 -translate-x-1/2 w-[500px] h-[300px] bg-cyan-950/10 blur-[120px] pointer-events-none rounded-full" />

      {/* Editorial Header */}
      <div
        ref={textRef}
        className="relative z-20 text-center max-w-3xl px-6 transition-all duration-300"
      >
        <div className="inline-flex items-center gap-2 px-3 py-1 rounded-full bg-[#111317] border border-white/[0.08] mb-4">
          <span className="w-2 h-2 rounded-full bg-[#E53945] animate-pulse" />
          <span className="text-[11px] font-mono tracking-widest text-[#92959B] uppercase">
            SPIDEY-NOTCH // MACOS PRODUCTIVITY SYSTEM
          </span>
        </div>

        <h1 className="text-4xl sm:text-5xl md:text-6xl font-medium tracking-tight text-[#F3F1ED] mb-3 leading-[1.08]">
          Your Mac.
          <br />
          <span className="text-[#92959B]">A little more capable.</span>
        </h1>

        <p className="text-sm sm:text-base text-[#92959B] font-normal max-w-xl mx-auto leading-relaxed">
          Meet the productivity command center hiding in your MacBook&apos;s notch.
        </p>
      </div>

      {/* 3D Scene Viewport */}
      <div className="relative z-10 w-full flex-1 flex items-center justify-center perspective-1500 overflow-visible py-2 sm:py-6">
        {/* The Complete MacBook 3D Stage */}
        <div
          ref={stageRef}
          style={{
            transformStyle: 'preserve-3d',
            transform: 'rotateX(22deg) rotateY(0deg) scale(0.92)',
          }}
          className="relative w-[280px] xs:w-[320px] sm:w-[540px] md:w-[700px] lg:w-[820px] flex flex-col items-center transition-transform will-change-transform"
        >
          {/* =========================================
              PART 1: DISPLAY LID (Opens upward)
              ========================================= */}
          <div
            ref={lidRef}
            style={{
              transformStyle: 'preserve-3d',
              transformOrigin: '50% 100%', // Hinge axis at the bottom edge of the lid
              transform: 'rotateX(48deg)', // Closed: resting flat on top of the base
            }}
            className="relative w-full aspect-[16/10] rounded-[16px] sm:rounded-[22px] transition-transform will-change-transform z-30 shadow-2xl"
          >
            {/* FRONT FACE: Liquid Retina XDR Screen + Authentic Notch (Visible when open) */}
            <div
              style={{
                backfaceVisibility: 'hidden',
                transform: 'rotateY(0deg)',
              }}
              className="absolute inset-0 rounded-[22px] bg-[#050507] border border-white/[0.18] p-2.5 sm:p-3.5 flex flex-col overflow-hidden shadow-2xl z-20"
            >
              {/* Inner Screen Display Surface */}
              <div
                ref={screenGlowRef}
                className="relative flex-1 w-full rounded-xl bg-[#090A0E] border border-black overflow-hidden opacity-0 flex flex-col justify-between transition-opacity"
              >
                {/* Desktop Wallpaper Texture */}
                <div className="absolute inset-0 bg-gradient-to-b from-[#12141A] via-[#090A0D] to-[#060709] opacity-90" />
                <div className="absolute inset-0 bg-[radial-gradient(ellipse_at_top,_var(--tw-gradient-stops))] from-red-950/20 via-transparent to-transparent pointer-events-none" />

                {/* macOS Menu Bar */}
                <div className="relative z-30 w-full h-6 sm:h-7 px-3 bg-black/60 backdrop-blur-md flex items-center justify-between text-[9px] sm:text-[11px] font-mono text-[#D6D7DC] border-b border-white/[0.04]">
                  {/* Left Menu Items */}
                  <div className="flex items-center gap-3">
                    <span className="text-[12px] text-white"></span>
                    <span className="font-semibold text-white">Finder</span>
                    <span className="hidden sm:inline opacity-70">File</span>
                    <span className="hidden sm:inline opacity-70">Edit</span>
                    <span className="hidden sm:inline opacity-70">View</span>
                    <span className="hidden sm:inline opacity-70">Go</span>
                    <span className="hidden md:inline opacity-70">Window</span>
                    <span className="hidden md:inline opacity-70">Help</span>
                  </div>

                  {/* Right Status Items */}
                  <div className="flex items-center gap-2 sm:gap-3 text-[10px]">
                    <div className="flex items-center gap-1.5 px-2 py-0.5 rounded-full bg-white/[0.06] text-white/80">
                      <span className="w-1.5 h-1.5 rounded-full bg-[#E53945] animate-pulse" />
                      <span className="hidden sm:inline text-[9px] font-mono">Spidey Pro</span>
                    </div>
                    <span className="hidden sm:inline opacity-70">100%</span>
                    <span className="opacity-80">Fri 9:41 AM</span>
                  </div>
                </div>

                {/* PHYSICAL HARDWARE NOTCH (Centered at top) */}
                <div className="absolute top-0 left-1/2 -translate-x-1/2 z-40 flex flex-col items-center">
                  {/* The Unexpanded Hardware Notch */}
                  <div
                    ref={notchCollapsedRef}
                    className="w-24 sm:w-36 h-5 sm:h-6 bg-black rounded-b-xl flex items-center justify-center gap-2 px-3 border-x border-b border-white/[0.06] shadow-md"
                  >
                    {/* Camera Lens */}
                    <div className="w-2 h-2 rounded-full bg-[#15171C] border border-white/20 relative flex items-center justify-center">
                      <div className="w-0.5 h-0.5 rounded-full bg-emerald-400" />
                    </div>
                    {/* Ambient Sensor */}
                    <div className="w-1.5 h-1.5 rounded-full bg-[#111215]" />
                  </div>

                  {/* EXPANDED SPIDEY-NOTCH HUD INTERFACE */}
                  <div
                    ref={notchExpandedRef}
                    className="relative w-[310px] sm:w-[480px] md:w-[600px] lg:w-[660px] -mt-1 origin-top transition-transform shadow-[0_20px_60px_rgba(0,0,0,0.95)]"
                  >
                    <div className="relative rounded-b-2xl overflow-hidden border-x border-b border-[#E53945]/40 bg-[#0B0C10] shadow-[0_0_35px_rgba(229,57,69,0.2)]">
                      <img
                        src="/screenshots/web-controls.png"
                        alt="Spidey-Notch Active HUD"
                        className="w-full h-auto block object-cover filter brightness-[1.03] contrast-[1.05]"
                      />
                    </div>
                  </div>
                </div>

                {/* Interactive Mouse Cursor */}
                <div
                  ref={cursorRef}
                  style={{
                    transform: 'translate(140px, 160px)',
                    opacity: 0,
                  }}
                  className="absolute z-50 pointer-events-none drop-shadow-[0_4px_8px_rgba(0,0,0,0.6)]"
                >
                  <svg
                    className="w-6 h-6 text-white filter drop-shadow-[0_2px_4px_rgba(0,0,0,0.8)]"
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

                {/* macOS Desktop subtle indicator */}
                <div className="relative z-10 p-6 flex flex-col justify-end items-start opacity-30">
                  <div className="text-xs font-mono text-white/50 tracking-wider">
                    macOS Sonoma // Active Workspace
                  </div>
                </div>
              </div>
            </div>

            {/* BACK FACE: Outer Aluminum Shell with Apple Logo (Visible when lid is closed) */}
            <div
              style={{
                backfaceVisibility: 'hidden',
                transform: 'rotateY(180deg)',
              }}
              className="absolute inset-0 rounded-[16px] sm:rounded-[22px] bg-gradient-to-tr from-[#16181E] via-[#232630] to-[#121317] border border-white/[0.22] shadow-[0_25px_60px_rgba(0,0,0,0.9),inset_0_1px_1px_rgba(255,255,255,0.25)] flex items-center justify-center p-6 sm:p-8 overflow-hidden z-10"
            >
              {/* Brushed Aluminum Specular Highlight */}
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

              {/* Laser etched badge */}
              <div className="absolute bottom-3 sm:bottom-4 left-1/2 -translate-x-1/2 text-[9px] sm:text-[10px] font-mono tracking-widest text-white/40 uppercase whitespace-nowrap">
                MacBook Pro // Apple Silicon
              </div>
            </div>
          </div>

          {/* =========================================
              PART 2: KEYBOARD BASE (Chassis)
              ========================================= */}
          <div
            style={{
              transformStyle: 'preserve-3d',
              transformOrigin: '50% 0%',
              transform: 'rotateX(52deg) translateY(-2px)',
            }}
            className="relative w-full h-[170px] sm:h-[260px] md:h-[320px] rounded-b-[16px] sm:rounded-b-[22px] bg-gradient-to-b from-[#18191E] via-[#101115] to-[#0A0B0E] border-x border-b border-white/[0.12] shadow-[0_30px_70px_rgba(0,0,0,0.95)] p-2 sm:p-5 flex flex-col justify-between -mt-1 z-10"
          >
            {/* Front Lip Thumb Notch Opening */}
            <div className="absolute bottom-0 left-1/2 -translate-x-1/2 w-20 sm:w-28 h-1.5 bg-[#07080A] rounded-t-md border-x border-t border-white/[0.08]" />

            {/* Keyboard Deck & Speakers Area */}
            <div className="flex-1 flex gap-2 sm:gap-4 items-center justify-between px-1 sm:px-3 pt-2">
              {/* Left Speaker */}
              <div className="w-5 sm:w-8 h-3/4 rounded-sm bg-radial-dots opacity-40 border border-white/[0.04]" />

              {/* Anodized Keyboard Recess */}
              <div className="flex-1 h-full rounded-xl bg-[#090A0D] border border-black p-1.5 sm:p-2.5 flex flex-col justify-between shadow-inner">
                <div className="grid grid-cols-14 gap-0.5 sm:gap-1 h-3 sm:h-5">
                  {Array.from({ length: 14 }).map((_, i) => (
                    <div
                      key={i}
                      className="bg-[#14151A] rounded-[2px] border-b border-black shadow-[0_1px_0_rgba(255,255,255,0.05)]"
                    />
                  ))}
                </div>
                <div className="grid grid-cols-14 gap-0.5 sm:gap-1 h-4 sm:h-6">
                  {Array.from({ length: 14 }).map((_, i) => (
                    <div
                      key={i}
                      className="bg-[#14151A] rounded-[2px] border-b border-black shadow-[0_1px_0_rgba(255,255,255,0.05)]"
                    />
                  ))}
                </div>
                <div className="grid grid-cols-13 gap-0.5 sm:gap-1 h-4 sm:h-6">
                  {Array.from({ length: 13 }).map((_, i) => (
                    <div
                      key={i}
                      className="bg-[#14151A] rounded-[2px] border-b border-black shadow-[0_1px_0_rgba(255,255,255,0.05)]"
                    />
                  ))}
                </div>
                {/* Bottom Row with Spacebar */}
                <div className="flex gap-1 h-4 sm:h-6">
                  <div className="w-10 bg-[#14151A] rounded-[2px]" />
                  <div className="w-10 bg-[#14151A] rounded-[2px]" />
                  <div className="w-12 bg-[#14151A] rounded-[2px]" />
                  <div className="flex-1 bg-[#16181E] rounded-[2px] border-b border-black" />
                  <div className="w-12 bg-[#14151A] rounded-[2px]" />
                  <div className="w-10 bg-[#14151A] rounded-[2px]" />
                  <div className="w-12 bg-[#14151A] rounded-[2px]" />
                </div>
              </div>

              {/* Right Speaker */}
              <div className="w-5 sm:w-8 h-3/4 rounded-sm bg-radial-dots opacity-40 border border-white/[0.04]" />
            </div>

            {/* Glass Force Touch Trackpad */}
            <div className="w-2/5 sm:w-1/3 aspect-[1.5/1] mx-auto mt-2 rounded-lg bg-[#0F1014] border border-white/[0.08] shadow-[inset_0_1px_1px_rgba(255,255,255,0.08)]" />
          </div>
        </div>
      </div>

      {/* Scroll indicator prompt */}
      <div
        ref={promptRef}
        className="relative z-20 flex flex-col items-center gap-2 text-center pointer-events-none transition-all duration-300"
      >
        <span className="text-[11px] font-mono tracking-widest text-[#92959B] uppercase flex items-center gap-1.5">
          <span>Scroll to awaken the MacBook</span>
          <ArrowDown className="w-3 h-3 text-[#E53945] animate-bounce" />
        </span>
      </div>
    </section>
  );
};
