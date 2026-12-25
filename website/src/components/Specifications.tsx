import React from 'react';
import { Cpu, ShieldCheck, Zap, Layers, Monitor, Terminal } from 'lucide-react';

export const Specifications: React.FC = () => {
  const specs = [
    {
      icon: Cpu,
      title: 'Apple Silicon Native',
      badge: 'M1 / M2 / M3 / M4',
      description:
        'Compiled directly for ARM64 architecture with zero Rosetta emulation. Launches in under 120 milliseconds.',
    },
    {
      icon: Zap,
      title: '0.1% CPU Idle Overhead',
      badge: '< 25 MB RAM',
      description:
        'Sleeps alongside macOS power management. When the notch is closed, all timers and visualizers pause instantly.',
    },
    {
      icon: ShieldCheck,
      title: '100% On-Device Privacy',
      badge: 'Zero Telemetry',
      description:
        'No cloud relays, analytics tracking, or remote servers. All notes, calendar events, and clipboard buffers stay local.',
    },
    {
      icon: Layers,
      title: 'SwiftUI 5.9 Architecture',
      badge: 'macOS 14+ Sonoma & Sequoia',
      description:
        'Built with native Apple AppKit & SwiftUI paradigms. Follows the official macOS Human Interface Guidelines.',
    },
    {
      icon: Monitor,
      title: 'Dynamic Notch Bridging',
      badge: 'Hardware Aware',
      description:
        'Detects MacBook Pro 14", 16", and MacBook Air notch geometry down to physical sub-pixel coordinates.',
    },
    {
      icon: Terminal,
      title: 'Global Hotkey Matrix',
      badge: '⌥ Space / ⌥ 1-9',
      description:
        'Configurable low-level CGEvent tap enables instant HUD toggle even while working in full-screen IDEs and games.',
    },
  ];

  return (
    <section
      id="specifications"
      className="relative w-full bg-[#08090B] py-28 px-6 sm:px-8 border-t border-white/[0.04]"
    >
      <div className="max-w-7xl mx-auto">
        {/* Section Header */}
        <div className="flex flex-col md:flex-row md:items-end justify-between mb-16 gap-6">
          <div>
            <div className="inline-flex items-center gap-2 px-3 py-1 rounded-full bg-[#111317] border border-white/[0.08] mb-4">
              <span className="w-1.5 h-1.5 rounded-full bg-[#46C9E8]" />
              <span className="text-[11px] font-mono tracking-widest text-[#92959B] uppercase">
                ENGINEERING SPECIFICATIONS
              </span>
            </div>
            <h2 className="text-3xl sm:text-4xl md:text-5xl font-medium tracking-tight text-[#F3F1ED] leading-tight">
              Engineered with precision.
              <br />
              <span className="text-[#92959B]">Zero compromises.</span>
            </h2>
          </div>

          <p className="text-sm text-[#92959B] max-w-md font-normal leading-relaxed">
            Spidey-Notch isn&apos;t a bloated web wrapper. It is written in pure Swift,
            respecting battery life, thermal limits, and your privacy.
          </p>
        </div>

        {/* Specifications Grid */}
        <div className="grid grid-cols-1 md:grid-cols-2 lg:grid-cols-3 gap-6">
          {specs.map((item, i) => {
            const Icon = item.icon;
            return (
              <div
                key={i}
                className="group rounded-xl bg-[#0F1014] border border-white/[0.06] hover:border-white/[0.14] transition-all duration-300 p-6 flex flex-col justify-between"
              >
                <div>
                  <div className="flex items-center justify-between mb-5">
                    <div className="w-10 h-10 rounded-lg bg-[#15171D] border border-white/[0.08] flex items-center justify-center text-[#E53945] group-hover:scale-105 transition-transform">
                      <Icon className="w-5 h-5" />
                    </div>
                    <span className="text-[10px] font-mono px-2 py-0.5 rounded bg-[#181A20] border border-white/[0.08] text-[#92959B]">
                      {item.badge}
                    </span>
                  </div>

                  <h3 className="text-base font-medium text-[#F3F1ED] mb-2">
                    {item.title}
                  </h3>
                  <p className="text-xs text-[#92959B] leading-relaxed">
                    {item.description}
                  </p>
                </div>

                <div className="mt-6 pt-4 border-t border-white/[0.04] flex items-center justify-between text-[10px] font-mono text-white/30">
                  <span>METRIC // VERIFIED</span>
                  <span className="text-emerald-400">PASSED</span>
                </div>
              </div>
            );
          })}
        </div>
      </div>
    </section>
  );
};
