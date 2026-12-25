import React, { useState, useEffect } from 'react';
import { Download } from 'lucide-react';

export const Navbar: React.FC = () => {
  const [scrolled, setScrolled] = useState(false);

  useEffect(() => {
    const handleScroll = () => {
      setScrolled(window.scrollY > 40);
    };
    window.addEventListener('scroll', handleScroll, { passive: true });
    return () => window.removeEventListener('scroll', handleScroll);
  }, []);

  const scrollTo = (id: string) => {
    const el = document.getElementById(id);
    if (el) {
      el.scrollIntoView({ behavior: 'smooth' });
    }
  };

  return (
    <header
      className={`fixed top-0 left-0 right-0 z-50 transition-all duration-300 ${
        scrolled
          ? 'bg-[#08090D]/85 backdrop-blur-md border-b border-white/[0.06] py-3.5 shadow-2xl'
          : 'bg-transparent py-5'
      }`}
    >
      <div className="max-w-7xl mx-auto px-6 sm:px-8 flex items-center justify-between">
        {/* Brand */}
        <button
          onClick={() => window.scrollTo({ top: 0, behavior: 'smooth' })}
          className="flex items-center gap-3 group text-left"
        >
          <div className="w-7 h-7 rounded-lg bg-[#12141A] border border-white/10 flex items-center justify-center relative overflow-hidden transition-colors group-hover:border-[#E83345]/60 shadow-[0_0_8px_rgba(232,51,69,0.2)]">
            <span className="text-[11px] font-black text-[#E83345]">S</span>
          </div>
          <div className="flex flex-col">
            <span className="text-sm font-semibold tracking-wider text-[#F1F0ED] font-mono">
              SPIDEY-NOTCH
            </span>
            <span className="text-[10px] text-[#9A969C] tracking-widest uppercase font-mono">
              macOS Utility
            </span>
          </div>
        </button>

        {/* Links */}
        <nav className="hidden md:flex items-center gap-8 text-xs font-mono tracking-wider text-[#9A969C]">
          <button
            onClick={() => scrollTo('awakening')}
            className="hover:text-[#F1F0ED] transition-colors"
          >
            Awakening
          </button>
          <button
            onClick={() => scrollTo('showcase')}
            className="hover:text-[#F1F0ED] transition-colors"
          >
            12 Modules
          </button>
          <button
            onClick={() => scrollTo('download')}
            className="hover:text-[#F1F0ED] transition-colors"
          >
            Download
          </button>
        </nav>

        {/* Download Action */}
        <a
          href="/downloads/Spidey-Notch-v1.0.0.zip"
          download="Spidey-Notch-v1.0.0.zip"
          className="inline-flex items-center gap-2 px-4 py-2 rounded-lg bg-[#12141A] border border-white/[0.08] hover:border-[#E83345]/50 text-xs font-mono text-[#F1F0ED] transition-all hover:shadow-[0_0_15px_rgba(232,51,69,0.25)] group"
        >
          <Download className="w-3.5 h-3.5 text-[#35C8F2] group-hover:text-[#E83345] transition-colors" />
          <span>Get Spidey-Notch</span>
        </a>
      </div>
    </header>
  );
};
