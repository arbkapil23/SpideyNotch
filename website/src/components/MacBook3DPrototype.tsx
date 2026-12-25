import React, { useRef, useState, useMemo } from 'react';
import { Canvas, useFrame } from '@react-three/fiber';
import { OrbitControls, ContactShadows, Environment } from '@react-three/drei';
import * as THREE from 'three';
import { Monitor, Sparkles, CheckCircle2 } from 'lucide-react';

interface MacBook3DProps {
  lidAngle: number; // in radians: 0 = closed, ~1.83 = 105 deg open
  textureUrl: string;
}

// -------------------------------------------------------------
// 3D MACBOOK PRO 14-INCH COMPONENT
// -------------------------------------------------------------
const MacBookModel: React.FC<MacBook3DProps> = ({ lidAngle, textureUrl }) => {
  const hingeRef = useRef<THREE.Group>(null);

  // Load and configure the screenshot texture
  const texture = useMemo(() => {
    const loader = new THREE.TextureLoader();
    const tex = loader.load(textureUrl);
    tex.colorSpace = THREE.SRGBColorSpace;
    tex.generateMipmaps = true;
    tex.minFilter = THREE.LinearMipmapLinearFilter;
    tex.magFilter = THREE.LinearFilter;
    return tex;
  }, [textureUrl]);

  // Materials
  const aluminumMaterial = useMemo(
    () =>
      new THREE.MeshStandardMaterial({
        color: new THREE.Color('#1E2026'), // Space Black / Dark Titanium
        metalness: 0.85,
        roughness: 0.28,
      }),
    []
  );

  const keyboardWellMaterial = useMemo(
    () =>
      new THREE.MeshStandardMaterial({
        color: new THREE.Color('#0A0B0E'),
        metalness: 0.4,
        roughness: 0.8,
      }),
    []
  );

  const keycapMaterial = useMemo(
    () =>
      new THREE.MeshStandardMaterial({
        color: new THREE.Color('#131418'),
        metalness: 0.2,
        roughness: 0.6,
      }),
    []
  );

  const trackpadMaterial = useMemo(
    () =>
      new THREE.MeshStandardMaterial({
        color: new THREE.Color('#16181E'),
        metalness: 0.6,
        roughness: 0.42,
      }),
    []
  );

  const appleLogoMaterial = useMemo(
    () =>
      new THREE.MeshStandardMaterial({
        color: new THREE.Color('#8E93A0'),
        metalness: 1.0,
        roughness: 0.1,
      }),
    []
  );

  const screenBezelMaterial = useMemo(
    () =>
      new THREE.MeshStandardMaterial({
        color: new THREE.Color('#050507'),
        metalness: 0.1,
        roughness: 0.9,
      }),
    []
  );

  // Smoothly lerp lid rotation to target angle
  useFrame((_, delta) => {
    if (hingeRef.current) {
      hingeRef.current.rotation.x = THREE.MathUtils.damp(
        hingeRef.current.rotation.x,
        -lidAngle, // Negative X rotation swings lid UPWARD and BACKWARD around rear hinge
        8,
        delta
      );
    }
  });

  // MacBook Dimensions (proportional to 14-inch MacBook Pro)
  const width = 3.12;
  const depth = 2.21;
  const baseThickness = 0.09;
  const lidThickness = 0.045;
  const hingeZ = -depth / 2 + 0.04; // Position of rear hinge
  const hingeY = baseThickness / 2; // Height of hinge at top of base

  return (
    <group position={[0, -0.2, 0]}>
      {/* =========================================================
          1. BOTTOM CHASSIS (BASE) - 100% Stationary! Never Rotates
          ========================================================= */}
      <group position={[0, 0, 0]}>
        {/* Main Aluminum Base Body */}
        <mesh position={[0, 0, 0]} material={aluminumMaterial} castShadow receiveShadow>
          <boxGeometry args={[width, baseThickness, depth]} />
        </mesh>

        {/* Front Lip Thumb Scoop */}
        <mesh position={[0, 0.015, depth / 2 - 0.01]} material={keyboardWellMaterial}>
          <boxGeometry args={[0.45, 0.03, 0.02]} />
        </mesh>

        {/* Anodized Keyboard Well */}
        <mesh position={[0, baseThickness / 2 + 0.001, -0.22]} material={keyboardWellMaterial}>
          <boxGeometry args={[2.7, 0.005, 1.25]} />
        </mesh>

        {/* Keyboard Key Rows (Simulated Chiclet Keycaps) */}
        <group position={[0, baseThickness / 2 + 0.005, -0.22]}>
          {/* Function keys */}
          <mesh position={[0, 0, -0.5]} material={keycapMaterial}>
            <boxGeometry args={[2.6, 0.008, 0.12]} />
          </mesh>
          {/* Number keys */}
          <mesh position={[0, 0, -0.32]} material={keycapMaterial}>
            <boxGeometry args={[2.6, 0.008, 0.16]} />
          </mesh>
          {/* QWERTY keys */}
          <mesh position={[0, 0, -0.12]} material={keycapMaterial}>
            <boxGeometry args={[2.6, 0.008, 0.16]} />
          </mesh>
          {/* ASDF keys */}
          <mesh position={[0, 0, 0.08]} material={keycapMaterial}>
            <boxGeometry args={[2.6, 0.008, 0.16]} />
          </mesh>
          {/* Spacebar row */}
          <mesh position={[0, 0, 0.32]} material={keycapMaterial}>
            <boxGeometry args={[1.2, 0.008, 0.18]} />
          </mesh>
        </group>

        {/* Left & Right Speaker Grilles */}
        <mesh position={[-1.42, baseThickness / 2 + 0.002, -0.22]} material={keyboardWellMaterial}>
          <boxGeometry args={[0.16, 0.003, 1.2]} />
        </mesh>
        <mesh position={[1.42, baseThickness / 2 + 0.002, -0.22]} material={keyboardWellMaterial}>
          <boxGeometry args={[0.16, 0.003, 1.2]} />
        </mesh>

        {/* Force Touch Glass Trackpad */}
        <mesh position={[0, baseThickness / 2 + 0.002, 0.65]} material={trackpadMaterial}>
          <boxGeometry args={[1.25, 0.004, 0.8]} />
        </mesh>

        {/* Rear Hinge Cylinder */}
        <mesh
          position={[0, hingeY, hingeZ]}
          rotation={[0, 0, Math.PI / 2]}
          material={aluminumMaterial}
        >
          <cylinderGeometry args={[0.038, 0.038, 2.7, 32]} />
        </mesh>
      </group>

      {/* =========================================================
          2. HINGE PIVOT GROUP
          Pivot point is EXACTLY at [0, hingeY, hingeZ] (the rear hinge)
          Rotates around local X axis:
          - At 0 rad (0 deg): Lid is closed, parallel to base.
          - At 1.83 rad (105 deg): Lid is open, screen faces camera.
          ========================================================= */}
      <group ref={hingeRef} position={[0, hingeY, hingeZ]}>
        {/* All lid geometry is offset from hinge: extending forward along Z (from 0 to +depth) */}
        <group position={[0, lidThickness / 2, depth / 2]}>
          {/* Outer Aluminum Display Shell (Visible when lid is closed or from back) */}
          <mesh position={[0, 0, 0]} material={aluminumMaterial} castShadow>
            <boxGeometry args={[width, lidThickness, depth]} />
          </mesh>

          {/* Apple Logo (Centered on top shell, faces UP when closed) */}
          <mesh position={[0, lidThickness / 2 + 0.001, 0]} rotation={[-Math.PI / 2, 0, 0]}>
            <circleGeometry args={[0.14, 32]} />
            <primitive object={appleLogoMaterial} attach="material" />
          </mesh>

          {/* Inner Display Bezel (Facing DOWN toward keyboard when closed, faces camera when open) */}
          <mesh
            position={[0, -lidThickness / 2 - 0.001, 0]}
            rotation={[Math.PI / 2, 0, 0]}
            material={screenBezelMaterial}
          >
            <planeGeometry args={[width - 0.04, depth - 0.04]} />
          </mesh>

          {/* Hardware Camera Notch (Centered at TOP of display when open) */}
          <mesh
            position={[0, -lidThickness / 2 - 0.003, depth / 2 - 0.06]}
            rotation={[Math.PI / 2, 0, 0]}
            material={screenBezelMaterial}
          >
            <boxGeometry args={[0.36, 0.07, 0.006]} />
          </mesh>

          {/* Camera Lens in Notch */}
          <mesh
            position={[0, -lidThickness / 2 - 0.004, depth / 2 - 0.06]}
            rotation={[Math.PI / 2, 0, 0]}
          >
            <circleGeometry args={[0.012, 16]} />
            <meshBasicMaterial color="#00ff66" />
          </mesh>

          {/* =====================================================
              ACTUAL SPIDEY-NOTCH APPLICATION SCREEN DISPLAY PLANE
              16:10 Aspect Ratio, High-Resolution Texture
              Correctly oriented right-side-up when open!
              ===================================================== */}
          <mesh
            position={[0, -lidThickness / 2 - 0.002, 0]}
            rotation={[Math.PI / 2, 0, 0]}
          >
            <planeGeometry args={[2.96, 1.85]} />
            <meshBasicMaterial map={texture} toneMapped={false} side={THREE.DoubleSide} />
          </mesh>
        </group>
      </group>
    </group>
  );
};

// -------------------------------------------------------------
// PROTOTYPE CONTAINER & INTERACTIVE CONTROLS
// -------------------------------------------------------------
export const MacBook3DPrototype: React.FC = () => {
  // Angle state: 0 = closed, 1.83 rad = 105 degrees open
  const [angleDeg, setAngleDeg] = useState(105);
  const [activeScreenshot, setActiveScreenshot] = useState<
    'controls' | 'calendar' | 'beats' | 'notes'
  >('controls');

  const screenshots = {
    controls: {
      name: 'Web Controls (System Matrix)',
      url: '/screenshots/web-controls.png',
      badge: 'Active HUD',
    },
    calendar: {
      name: 'Multiverse Calendar',
      url: '/screenshots/calender.png',
      badge: 'Schedule & Radar',
    },
    beats: {
      name: 'Spider-Beats',
      url: '/screenshots/Beats.png',
      badge: 'Audio & Media',
    },
    notes: {
      name: 'Venom Notes',
      url: '/screenshots/Notes.png',
      badge: 'Quick Scratchpad',
    },
  };

  const currentScreenshot = screenshots[activeScreenshot];
  const lidAngleRad = (angleDeg * Math.PI) / 180;

  return (
    <div className="relative w-full min-h-screen bg-[#08090B] text-[#F3F1ED] flex flex-col items-center justify-between p-4 sm:p-6 overflow-hidden">
      {/* Header Info */}
      <div className="relative z-20 w-full max-w-5xl flex flex-col sm:flex-row items-center justify-between gap-4 pt-4 border-b border-white/[0.08] pb-4">
        <div>
          <div className="flex items-center gap-2 mb-1">
            <span className="w-2 h-2 rounded-full bg-[#E53945] animate-pulse" />
            <span className="text-[10px] font-mono tracking-widest text-[#92959B] uppercase">
              PHASE 1 DELIVERABLE // 3D MACBOOK PRO PROTOTYPE
            </span>
          </div>
          <h1 className="text-xl sm:text-2xl font-medium tracking-tight text-white flex items-center gap-2">
            <span>MacBook Pro 14&quot; 3D Stage</span>
            <span className="text-xs px-2 py-0.5 rounded bg-[#181A20] text-[#46C9E8] font-mono border border-white/10">
              Three.js + R3F
            </span>
          </h1>
        </div>

        {/* Prototype Stats & Specs */}
        <div className="flex items-center gap-3 text-xs font-mono text-[#92959B]">
          <div className="flex items-center gap-1.5 px-3 py-1.5 rounded-lg bg-[#111317] border border-white/[0.08]">
            <Monitor className="w-3.5 h-3.5 text-[#46C9E8]" />
            <span>Lid: {angleDeg}°</span>
          </div>
          <div className="flex items-center gap-1.5 px-3 py-1.5 rounded-lg bg-[#111317] border border-white/[0.08]">
            <CheckCircle2 className="w-3.5 h-3.5 text-emerald-400" />
            <span>Base: Stationary</span>
          </div>
        </div>
      </div>

      {/* 3D Viewport Canvas */}
      <div className="relative z-10 w-full flex-1 max-w-6xl h-[62vh] min-h-[460px] flex items-center justify-center">
        <Canvas
          shadows
          camera={{ position: [0, 0.95, 2.4], fov: 42 }}
          className="w-full h-full cursor-grab active:cursor-grabbing"
        >
          {/* Studio Lighting */}
          <ambientLight intensity={0.7} />
          <directionalLight
            position={[4, 8, 4]}
            intensity={1.5}
            castShadow
            shadow-mapSize={[1024, 1024]}
            shadow-bias={-0.0001}
          />
          <directionalLight position={[-4, 4, -2]} intensity={0.5} />
          <pointLight position={[0, 2, 1]} intensity={0.4} color="#25D9FF" />

          {/* The MacBook Pro 14" Model */}
          <MacBookModel lidAngle={lidAngleRad} textureUrl={currentScreenshot.url} />

          {/* Contact Shadows beneath base */}
          <ContactShadows
            position={[0, -0.25, 0]}
            opacity={0.75}
            scale={6}
            blur={2.4}
            far={1.5}
          />

          {/* Orbit Controls with bounded angles for realistic showcase */}
          <OrbitControls
            target={[0, 0.5, -0.25]}
            enablePan={false}
            minDistance={1.8}
            maxDistance={4.5}
            minPolarAngle={Math.PI / 6}
            maxPolarAngle={Math.PI / 2.1}
          />
          <Environment preset="city" />
        </Canvas>

        {/* Ambient hint overlay */}
        <div className="absolute bottom-3 left-4 text-[10px] font-mono text-white/30 pointer-events-none">
          Click and drag to orbit • Scroll to zoom
        </div>
      </div>

      {/* Interactive Prototype Control Panel */}
      <div className="relative z-20 w-full max-w-4xl bg-[#111317]/95 backdrop-blur-md rounded-2xl border border-white/[0.12] p-4 sm:p-5 shadow-2xl flex flex-col gap-4">
        {/* Section 1: Hinge Animation Controls */}
        <div className="flex flex-col sm:flex-row sm:items-center justify-between gap-4 pb-3 border-b border-white/[0.08]">
          <div className="flex items-center gap-3">
            <span className="text-xs font-mono text-white font-medium">Hinge Angle:</span>
            <div className="flex items-center gap-2">
              <button
                onClick={() => setAngleDeg(0)}
                className={`px-3 py-1.5 rounded-md text-xs font-mono transition-all border ${
                  angleDeg === 0
                    ? 'bg-[#E53945] text-white border-[#E53945]'
                    : 'bg-[#181A20] text-[#92959B] border-white/10 hover:text-white'
                }`}
              >
                Close (0°)
              </button>
              <button
                onClick={() => setAngleDeg(105)}
                className={`px-3 py-1.5 rounded-md text-xs font-mono transition-all border ${
                  angleDeg === 105
                    ? 'bg-[#46C9E8] text-[#08090B] border-[#46C9E8] font-bold'
                    : 'bg-[#181A20] text-[#92959B] border-white/10 hover:text-white'
                }`}
              >
                Open (105°)
              </button>
            </div>
          </div>

          {/* Smooth Slider */}
          <div className="flex items-center gap-3 flex-1 max-w-xs">
            <span className="text-[10px] font-mono text-[#92959B]">0°</span>
            <input
              type="range"
              min="0"
              max="115"
              step="1"
              value={angleDeg}
              onChange={(e) => setAngleDeg(Number(e.target.value))}
              className="flex-1 accent-[#46C9E8] h-1.5 bg-[#202229] rounded-lg cursor-pointer"
            />
            <span className="text-[10px] font-mono text-[#92959B]">{angleDeg}°</span>
          </div>
        </div>

        {/* Section 2: Screenshot Texture Switcher Test */}
        <div className="flex flex-col sm:flex-row sm:items-center justify-between gap-3">
          <div className="flex items-center gap-2">
            <Sparkles className="w-3.5 h-3.5 text-[#46C9E8]" />
            <span className="text-xs font-mono text-white font-medium">
              Switch Display Screenshot:
            </span>
          </div>

          <div className="flex flex-wrap items-center gap-2">
            {(['controls', 'calendar', 'beats', 'notes'] as const).map((key) => {
              const item = screenshots[key];
              const isSelected = activeScreenshot === key;
              return (
                <button
                  key={key}
                  onClick={() => setActiveScreenshot(key)}
                  className={`px-3 py-1.5 rounded-lg text-xs font-mono tracking-wide transition-all border flex items-center gap-1.5 ${
                    isSelected
                      ? 'bg-[#1E2530] text-[#25D9FF] border-[#25D9FF] shadow-[0_0_12px_rgba(37,217,255,0.3)] font-semibold'
                      : 'bg-[#15171D] text-[#8A8D96] border-white/[0.06] hover:text-white hover:border-white/15'
                  }`}
                >
                  <span>{item.name}</span>
                </button>
              );
            })}
          </div>
        </div>
      </div>
    </div>
  );
};

export default MacBook3DPrototype;
