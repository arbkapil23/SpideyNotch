import React from 'react';
import { Navbar } from './components/Navbar';
import { CinematicMasterStage } from './components/CinematicMasterStage';
import { DownloadSection } from './components/DownloadSection';
import { Footer } from './components/Footer';

export const App: React.FC = () => {
  return (
    <div className="relative w-full min-h-screen bg-[#08090D] text-[#F1F0ED] selection:bg-[#E83345] selection:text-white">
      <Navbar />
      <main className="w-full">
        <CinematicMasterStage />
        <DownloadSection />
      </main>
      <Footer />
    </div>
  );
};

export default App;
