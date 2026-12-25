import React from 'react';
import { Download } from 'lucide-react';

export const Footer: React.FC = () => {
  return (
    <footer className="relative w-full bg-[#050608] border-t border-white/[0.06] py-14 px-6 sm:px-8 text-[#9A969C] text-xs font-mono">
      <div className="max-w-6xl mx-auto flex flex-col md:flex-row items-start md:items-center justify-between gap-8 pb-10 border-b border-white/[0.04]">
        {/* Brand */}
        <div className="flex flex-col gap-2 max-w-sm">
          <div className="flex items-center gap-2.5">
            <div className="w-5 h-5 rounded-md bg-[#12141A] border border-[#E83345]/50 flex items-center justify-center">
              <span className="text-[10px] font-black text-[#E83345]">S</span>
            </div>
            <span className="font-semibold text-white tracking-wider">SPIDEY-NOTCH</span>
            <span className="px-1.5 py-0.5 rounded bg-white/10 text-[9px] text-gray-300">v1.0.0</span>
          </div>
          <p className="text-[11px] text-[#656267] leading-relaxed">
            The futuristic superhero productivity command center for MacBook Pro & MacBook Air.
          </p>
        </div>

        {/* Navigation Shortcuts */}
        <div className="flex flex-wrap items-center gap-6 text-[11px]">
          <a href="#awakening" className="hover:text-white transition-colors">
            Awakening
          </a>
          <a href="#showcase" className="hover:text-white transition-colors">
            12 Modules
          </a>
          <a href="#download" className="hover:text-white transition-colors">
            Download
          </a>
          <a
            href="/downloads/Spidey-Notch-v1.0.0.zip"
            download
            className="flex items-center gap-1 text-[#35C8F2] hover:underline"
          >
            <Download className="w-3 h-3" />
            <span>Direct Binary</span>
          </a>
        </div>
      </div>

      {/* Legal & Trademark Notice */}
      <div className="max-w-6xl mx-auto pt-8 flex flex-col sm:flex-row items-center justify-between gap-4 text-[10px] text-[#656267]">
        <div>
          © {new Date().getFullYear()} Spidey-Notch Labs. Built for macOS. All rights reserved.
        </div>
        <div className="text-center sm:text-right">
          macOS, MacBook Pro, MacBook Air, and Apple are registered trademarks of Apple Inc.
        </div>
      </div>
    </footer>
  );
};
