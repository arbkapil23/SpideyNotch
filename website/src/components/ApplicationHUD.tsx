import React from 'react';
import {
  Calendar,
  Sliders,
  FileText,
  Music,
  Timer,
  Volume2,
  FolderDown,
  Clipboard,
  Newspaper,
  Camera,
  BatteryCharging,
  Settings,
  X,
  Sparkles
} from 'lucide-react';
import { SPIDEY_MODULES } from '../types/modules';

interface ApplicationHUDProps {
  activeModuleIndex: number;
  onSelectModule: (index: number) => void;
  isExpanded?: boolean;
  notchProgress: number; // 0 (tiny notch) to 1 (fully expanded HUD)
  activationEffectProgress?: number; // 0 to 1 for web lines convergence
}

export const ApplicationHUD: React.FC<ApplicationHUDProps> = ({
  activeModuleIndex,
  onSelectModule,
  isExpanded: _isExpanded,
  notchProgress,
  activationEffectProgress = 0,
}) => {
  const activeModule = SPIDEY_MODULES[activeModuleIndex] || SPIDEY_MODULES[0];

  // Map module IDs to Lucide icons
  const getModuleIcon = (id: string, color: string) => {
    const props = { className: 'w-3.5 h-3.5', style: { color } };
    switch (id) {
      case 'calendar':
        return <Calendar {...props} />;
      case 'controls':
        return <Sliders {...props} />;
      case 'notes':
        return <FileText {...props} />;
      case 'beats':
        return <Music {...props} />;
      case 'timer':
        return <Timer {...props} />;
      case 'audio':
        return <Volume2 {...props} />;
      case 'shelf':
        return <FolderDown {...props} />;
      case 'clipboard':
        return <Clipboard {...props} />;
      case 'weather':
        return <Newspaper {...props} />;
      case 'mirror':
        return <Camera {...props} />;
      default:
        return <Sparkles {...props} />;
    }
  };

  // Dimensions interpolated based on notchProgress
  // Closed notch: width ~180px, height ~32px
  // Expanded HUD: width ~930px, height ~470px
  const currentWidth = 180 + (930 - 180) * notchProgress;
  const currentHeight = 32 + (470 - 32) * notchProgress;
  const currentTopRadius = 6 + (18 - 6) * notchProgress;
  const currentBottomRadius = 14 + (24 - 14) * notchProgress;

  return (
    <div className="relative w-full flex justify-center items-start select-none">
      {/* Spider-Verse Web Activation Lines Effect (Act 2) */}
      {activationEffectProgress > 0.05 && (
        <svg
          className="absolute -top-6 w-[600px] h-[300px] pointer-events-none z-0"
          style={{
            opacity: Math.sin(activationEffectProgress * Math.PI) * 0.85,
          }}
          viewBox="0 0 600 300"
          fill="none"
        >
          {/* Converging red laser web filaments */}
          <path
            d="M 50 250 Q 200 120 300 35"
            stroke="#E83345"
            strokeWidth="1.2"
            strokeDasharray="4 4"
            className="animate-pulse"
          />
          <path
            d="M 550 250 Q 400 120 300 35"
            stroke="#E83345"
            strokeWidth="1.2"
            strokeDasharray="4 4"
            className="animate-pulse"
          />
          <path
            d="M 120 280 Q 240 100 300 35"
            stroke="#35C8F2"
            strokeWidth="0.9"
            opacity="0.8"
          />
          <path
            d="M 480 280 Q 360 100 300 35"
            stroke="#35C8F2"
            strokeWidth="0.9"
            opacity="0.8"
          />
          {/* Concentric telemetry arcs */}
          <circle
            cx="300"
            cy="35"
            r={30 + activationEffectProgress * 40}
            stroke="#E83345"
            strokeWidth="0.75"
            opacity="0.6"
          />
          <circle
            cx="300"
            cy="35"
            r={15 + activationEffectProgress * 20}
            stroke="#35C8F2"
            strokeWidth="1"
            opacity="0.9"
          />
        </svg>
      )}

      {/* Morphing Notch Container */}
      <div
        className="relative overflow-hidden transition-all duration-300 ease-out z-10"
        style={{
          width: `${currentWidth}px`,
          height: `${currentHeight}px`,
          borderTopLeftRadius: `${currentTopRadius}px`,
          borderTopRightRadius: `${currentTopRadius}px`,
          borderBottomLeftRadius: `${currentBottomRadius}px`,
          borderBottomRightRadius: `${currentBottomRadius}px`,
          backgroundColor: '#08090D',
          boxShadow:
            notchProgress > 0.4
              ? '0 20px 60px rgba(0, 0, 0, 0.95), 0 0 30px rgba(232, 51, 69, 0.25)'
              : '0 8px 25px rgba(0,0,0,0.8)',
          border:
            notchProgress > 0.1
              ? `1.2px solid ${activeModule.accentColor}66`
              : '1px solid rgba(255,255,255,0.06)',
        }}
      >
        {/* Subtle Top Seam (Matches MacBook hardware camera bezel) */}
        <div className="absolute top-0 left-0 right-0 h-[2px] bg-black" />

        {/* ----------------------------------------------------------- */}
        {/* UNEXPANDED COMPACT NOTCH (Physical State)                   */}
        {/* ----------------------------------------------------------- */}
        {notchProgress < 0.35 ? (
          <div className="w-full h-full flex items-center justify-between px-3">
            {/* Left: Mini Spidey Eye */}
            <div className="w-3.5 h-3.5 rounded-full bg-red-950/80 border border-red-500/50 flex items-center justify-center">
              <span className="w-1.5 h-1.5 rounded-full bg-[#E83345] shadow-[0_0_6px_#E83345]" />
            </div>

            {/* Center Hardware Camera Pin & LED */}
            <div className="flex items-center gap-2">
              <div className="w-2 h-2 rounded-full bg-[#030406] border border-white/20" />
              <div className="w-1 h-1 rounded-full bg-[#35C8F2] shadow-[0_0_4px_#35C8F2]" />
            </div>

            {/* Right: Status Pulse */}
            <div className="w-3.5 h-3.5 rounded-full bg-cyan-950/80 border border-cyan-500/50 flex items-center justify-center">
              <span className="w-1.5 h-1.5 rounded-full bg-[#35C8F2]" />
            </div>
          </div>
        ) : (
          /* ----------------------------------------------------------- */
          /* EXPANDED SPIDEY-NOTCH HUD (Active State)                    */
          /* ----------------------------------------------------------- */
          <div
            className="w-full h-full flex flex-col p-3 transition-opacity duration-300"
            style={{ opacity: Math.min(1, (notchProgress - 0.3) / 0.7) }}
          >
            {/* Top NotchHeaderBar */}
            <div className="flex items-center justify-between pb-2.5 border-b border-white/[0.08]">
              {/* Left Brand Area */}
              <div className="flex items-center gap-2.5">
                <div className="w-6 h-6 rounded-md bg-[#12141A] border border-[#35C8F2]/50 flex items-center justify-center shadow-[0_0_8px_rgba(53,200,242,0.4)]">
                  <span className="text-[11px] font-black text-[#E83345]">S</span>
                </div>
                <div className="flex flex-col text-left">
                  <div className="flex items-center gap-1.5">
                    <span className="text-[12px] font-bold tracking-tight text-white font-mono">
                      SPIDEY-NOTCH
                    </span>
                    <span className="text-[8px] font-mono px-1.5 py-0.2 rounded bg-gradient-to-r from-gray-100 to-gray-300 text-black font-black uppercase tracking-wider">
                      PRO
                    </span>
                  </div>
                  <span className="text-[8.5px] font-mono text-[#E83345] tracking-widest uppercase">
                    ACTIVE // {activeModule.badge}
                  </span>
                </div>
              </div>

              {/* Trailing Telemetry & Controls */}
              <div className="flex items-center gap-3 text-xs font-mono">
                {/* Spider Battery Widget */}
                <div className="flex items-center gap-1.5 px-2 py-1 rounded bg-[#101217] border border-white/[0.08] text-[10px] text-gray-300">
                  <BatteryCharging className="w-3 h-3 text-[#35C8F2]" />
                  <span>98%</span>
                </div>

                {/* Focus Timer Mini Pill */}
                <div className="hidden sm:flex items-center gap-1.5 px-2 py-1 rounded bg-[#101217] border border-emerald-500/20 text-[10px] text-emerald-400">
                  <span className="w-1.5 h-1.5 rounded-full bg-emerald-400 animate-pulse" />
                  <span>24:50</span>
                </div>

                {/* Action Icons */}
                <div className="flex items-center gap-1 text-gray-400">
                  <button className="p-1 hover:text-white transition-colors">
                    <Settings className="w-3.5 h-3.5" />
                  </button>
                  <button className="p-1 hover:text-[#E83345] transition-colors">
                    <X className="w-3.5 h-3.5" />
                  </button>
                </div>
              </div>
            </div>

            {/* 10 Navigation Tabs Strip */}
            <div className="relative flex items-center gap-1 py-2 overflow-x-auto scrollbar-none border-b border-white/[0.06]">
              {SPIDEY_MODULES.map((mod, idx) => {
                const isActive = idx === activeModuleIndex;
                return (
                  <button
                    key={mod.id}
                    onClick={() => onSelectModule(idx)}
                    className={`relative flex items-center gap-1.5 px-2.5 py-1.5 rounded-md text-[10.5px] font-mono whitespace-nowrap transition-all duration-200 ${
                      isActive
                        ? 'text-white bg-[#161821] shadow-sm font-semibold'
                        : 'text-gray-400 hover:text-gray-200 hover:bg-white/[0.03]'
                    }`}
                  >
                    {/* Active Tab Glowing Border / Underline */}
                    {isActive && (
                      <span
                        className="absolute inset-0 rounded-md border"
                        style={{
                          borderColor: `${mod.accentColor}90`,
                          boxShadow: `0 0 12px ${mod.accentColor}30`,
                        }}
                      />
                    )}

                    {getModuleIcon(mod.id, isActive ? mod.accentColor : '#656267')}
                    <span className="relative z-10">{mod.title.split(' ')[0]}</span>

                    {isActive && (
                      <span
                        className="w-1 h-1 rounded-full ml-0.5"
                        style={{ backgroundColor: mod.accentColor }}
                      />
                    )}
                  </button>
                );
              })}
            </div>

            {/* Active Module Screenshot & Content Presentation */}
            <div className="relative flex-1 rounded-lg overflow-hidden mt-2 bg-[#050608] border border-white/[0.06] flex items-center justify-center">
              {/* Refined Application Screenshot */}
              <picture className="w-full h-full flex items-center justify-center p-1">
                <source srcSet={activeModule.paths.webp} type="image/webp" />
                <img
                  src={activeModule.paths.png}
                  alt={activeModule.title}
                  className="w-full h-full object-contain filter brightness-[1.02] contrast-[1.02] transition-all duration-300"
                />
              </picture>

              {/* Floating Bottom Telemetry Badge */}
              <div className="absolute bottom-2.5 right-3 flex items-center gap-2 bg-[#08090D]/90 backdrop-blur-md px-2.5 py-1 rounded-md border border-white/[0.08] text-[9.5px] font-mono text-gray-300">
                <span
                  className="w-1.5 h-1.5 rounded-full"
                  style={{ backgroundColor: activeModule.accentColor }}
                />
                <span>{activeModule.category}</span>
                <span className="text-gray-600">•</span>
                <span className="text-[#35C8F2]">{activeModule.metrics?.latency || 'Active'}</span>
              </div>
            </div>
          </div>
        )}
      </div>
    </div>
  );
};
