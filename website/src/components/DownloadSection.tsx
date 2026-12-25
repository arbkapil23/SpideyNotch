import React from 'react';
import { Download, ShieldCheck, Cpu, Lock, Sparkles, ArrowRight } from 'lucide-react';

export const DownloadSection: React.FC = () => {
  return (
    <section
      id="download"
      className="relative w-full bg-[#08090D] py-28 px-6 sm:px-8 overflow-hidden border-t border-white/[0.06]"
    >
      {/* Background Web Crimson Ambient Glows */}
      <div className="absolute top-1/2 left-1/2 -translate-x-1/2 -translate-y-1/2 w-[750px] h-[450px] bg-[#241014]/60 blur-[160px] pointer-events-none rounded-full" />
      <div className="absolute bottom-10 left-1/2 -translate-x-1/2 w-[500px] h-[250px] bg-[#35C8F2]/10 blur-[130px] pointer-events-none rounded-full" />

      {/* Subtle Geometric Web Background Overlay */}
      <div className="absolute inset-0 bg-web-grid opacity-60 pointer-events-none" />

      <div className="relative z-10 max-w-5xl mx-auto flex flex-col items-center text-center">
        {/* Telemetry Tag */}
        <div className="inline-flex items-center gap-2 px-3.5 py-1.5 rounded-full bg-[#12141A] border border-[#E83345]/30 mb-8 shadow-[0_0_15px_rgba(232,51,69,0.15)]">
          <span className="w-2 h-2 rounded-full bg-[#E83345] animate-pulse" />
          <span className="text-[11px] font-mono tracking-widest text-[#9A969C] uppercase">
            PRODUCTION RELEASE // MACOS 14.0+
          </span>
        </div>

        {/* Headings from prompt */}
        <h2 className="text-4xl sm:text-6xl md:text-7xl font-medium tracking-tight text-[#F1F0ED] mb-6 leading-[1.05]">
          Your notch.
          <br />
          <span className="text-[#E83345]">Your superpower.</span>
        </h2>

        {/* Supporting copy from prompt */}
        <p className="text-base sm:text-xl text-[#9A969C] max-w-2xl mx-auto leading-relaxed mb-10 font-sans">
          Your everyday tools, one extraordinary little space.
        </p>

        {/* Primary CTA Button (Verified Local Download Destination) */}
        <div className="flex flex-col sm:flex-row items-center gap-4 mb-16">
          <a
            href="/downloads/Spidey-Notch-v1.0.0.zip"
            download="Spidey-Notch-v1.0.0.zip"
            className="group relative inline-flex items-center gap-3 px-8 py-4 rounded-xl bg-gradient-to-r from-[#E83345] to-[#B01826] text-white font-mono text-sm font-semibold tracking-wide shadow-[0_0_30px_rgba(232,51,69,0.4)] hover:shadow-[0_0_45px_rgba(232,51,69,0.6)] transition-all duration-300 hover:scale-[1.02] active:scale-[0.98]"
          >
            <Download className="w-4 h-4 transition-transform group-hover:-translate-y-0.5" />
            <span>Download Spidey-Notch</span>
            <span className="text-xs text-white/70 font-normal">v1.0.0 • 16 MB</span>
          </a>

          <a
            href="#showcase"
            className="inline-flex items-center gap-2 px-6 py-4 rounded-xl bg-[#12141A] border border-white/[0.08] text-sm font-mono text-gray-300 hover:text-white hover:border-[#35C8F2]/40 transition-all duration-200"
          >
            <span>Explore Modules</span>
            <ArrowRight className="w-3.5 h-3.5 text-[#35C8F2]" />
          </a>
        </div>

        {/* Verified macOS Specifications & Privacy Grid */}
        <div className="w-full max-w-4xl grid grid-cols-1 sm:grid-cols-2 md:grid-cols-4 gap-4 text-left">
          <div className="p-4 rounded-xl bg-[#0D0E12]/80 border border-white/[0.06] backdrop-blur-sm">
            <div className="flex items-center gap-2 mb-2 text-[#35C8F2]">
              <Cpu className="w-4 h-4" />
              <span className="text-xs font-mono font-semibold uppercase tracking-wider">Architecture</span>
            </div>
            <p className="text-sm font-semibold text-white">Apple silicon</p>
            <p className="text-xs text-[#9A969C] mt-1">This ZIP contains an arm64 executable.</p>
          </div>

          <div className="p-4 rounded-xl bg-[#0D0E12]/80 border border-white/[0.06] backdrop-blur-sm">
            <div className="flex items-center gap-2 mb-2 text-[#E83345]">
              <ShieldCheck className="w-4 h-4" />
              <span className="text-xs font-mono font-semibold uppercase tracking-wider">Compatibility</span>
            </div>
            <p className="text-sm font-semibold text-white">macOS 14.0+</p>
            <p className="text-xs text-[#9A969C] mt-1">On-device model availability depends on your Mac and macOS version.</p>
          </div>

          <div className="p-4 rounded-xl bg-[#0D0E12]/80 border border-white/[0.06] backdrop-blur-sm">
            <div className="flex items-center gap-2 mb-2 text-emerald-400">
              <Lock className="w-4 h-4" />
              <span className="text-xs font-mono font-semibold uppercase tracking-wider">Privacy</span>
            </div>
            <p className="text-sm font-semibold text-white">Local and connected tools</p>
            <p className="text-xs text-[#9A969C] mt-1">Weather uses online services. Optional cloud AI sends prompts to your selected provider.</p>
          </div>

          <div className="p-4 rounded-xl bg-[#0D0E12]/80 border border-white/[0.06] backdrop-blur-sm">
            <div className="flex items-center gap-2 mb-2 text-amber-400">
              <Sparkles className="w-4 h-4" />
              <span className="text-xs font-mono font-semibold uppercase tracking-wider">Security</span>
            </div>
            <p className="text-sm font-semibold text-white">Ad-hoc signed</p>
            <p className="text-xs text-[#9A969C] mt-1">This build has an ad-hoc signature and no Developer ID identity.</p>
          </div>
        </div>
      </div>
    </section>
  );
};
