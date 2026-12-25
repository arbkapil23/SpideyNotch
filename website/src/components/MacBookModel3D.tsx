import React, { useRef, useMemo, useEffect } from 'react';
import { useFrame } from '@react-three/fiber';
import * as THREE from 'three';
import { SPIDEY_MODULES } from '../types/modules';

interface MacBookModelProps {
  lidAngle: number; // radians: 0 = closed, ~1.8326 = 105° open
  textureUrl: string;
}

export const MacBookModel3D: React.FC<MacBookModelProps> = ({ lidAngle, textureUrl }) => {
  const hingeRef = useRef<THREE.Group>(null);
  const screenMeshRef = useRef<THREE.Mesh>(null);

  // Preload and cache all desktop textures synchronously in a map
  const textureMap = useMemo(() => {
    const loader = new THREE.TextureLoader();
    const map = new Map<string, THREE.Texture>();

    // Load clean standby desktop (with small notch, app closed)
    const standbyTex = loader.load('/desktop-screens/clean-standby.webp');
    standbyTex.colorSpace = THREE.SRGBColorSpace;
    standbyTex.generateMipmaps = true;
    standbyTex.minFilter = THREE.LinearMipmapLinearFilter;
    standbyTex.magFilter = THREE.LinearFilter;
    map.set('/desktop-screens/clean-standby.webp', standbyTex);

    // Fallback wallpaper
    const wallTex = loader.load('/assets/real-desktop.jpg');
    wallTex.colorSpace = THREE.SRGBColorSpace;
    wallTex.generateMipmaps = true;
    map.set('/assets/real-desktop.jpg', wallTex);

    // Load each module composited desktop screenshot
    SPIDEY_MODULES.forEach((mod) => {
      const tex = loader.load(mod.paths.webp || mod.paths.png);
      tex.colorSpace = THREE.SRGBColorSpace;
      tex.generateMipmaps = true;
      tex.minFilter = THREE.LinearMipmapLinearFilter;
      tex.magFilter = THREE.LinearFilter;
      map.set(mod.paths.webp, tex);
      map.set(mod.paths.png, tex);
    });

    return map;
  }, []);

  // Keyboard and Apple Logo textures
  const { keyboardTexture, appleLogoTexture } = useMemo(() => {
    const loader = new THREE.TextureLoader();

    const kbTex = loader.load('/assets/macbook-keyboard.png');
    kbTex.colorSpace = THREE.SRGBColorSpace;
    kbTex.generateMipmaps = true;
    kbTex.anisotropy = 16;
    kbTex.minFilter = THREE.LinearMipmapLinearFilter;
    kbTex.magFilter = THREE.LinearFilter;

    const logoTex = loader.load('/assets/apple-logo.png');
    logoTex.colorSpace = THREE.SRGBColorSpace;
    logoTex.generateMipmaps = true;

    return { keyboardTexture: kbTex, appleLogoTexture: logoTex };
  }, []);

  const currentTexture =
    textureMap.get(textureUrl) ||
    textureMap.get('/desktop-screens/clean-standby.webp') ||
    textureMap.get('/assets/real-desktop.jpg');

  // Update texture directly on screen material when textureUrl changes
  useEffect(() => {
    if (screenMeshRef.current && currentTexture) {
      const mat = screenMeshRef.current.material as THREE.MeshBasicMaterial;
      mat.map = currentTexture;
      mat.needsUpdate = true;
    }
  }, [currentTexture]);

  // Smooth frame interpolation for lid rotation (60/120fps)
  // Rotating around X axis: 0 when closed, -lidAngle (~ -1.8326 rad) when open
  useFrame(() => {
    if (hingeRef.current) {
      hingeRef.current.rotation.x = THREE.MathUtils.lerp(
        hingeRef.current.rotation.x,
        -lidAngle,
        0.18
      );
    }
  });

  // Space Black anodized aluminum PBR
  const aluminumMaterial = useMemo(
    () =>
      new THREE.MeshStandardMaterial({
        color: new THREE.Color('#1B1D22'),
        metalness: 0.88,
        roughness: 0.28,
      }),
    []
  );

  const keyboardWellMaterial = useMemo(
    () =>
      new THREE.MeshStandardMaterial({
        color: new THREE.Color('#FFFFFF'),
        metalness: 0.2,
        roughness: 0.65,
        map: keyboardTexture,
      }),
    [keyboardTexture]
  );

  const trackpadMaterial = useMemo(
    () =>
      new THREE.MeshStandardMaterial({
        color: new THREE.Color('#1A1C22'),
        metalness: 0.84,
        roughness: 0.36,
      }),
    []
  );

  const bezelMaterial = useMemo(
    () =>
      new THREE.MeshStandardMaterial({
        color: new THREE.Color('#050507'),
        metalness: 0.1,
        roughness: 0.95,
      }),
    []
  );

  const appleLogoMaterial = useMemo(
    () =>
      new THREE.MeshStandardMaterial({
        color: new THREE.Color('#E5E8F2'),
        metalness: 0.98,
        roughness: 0.05,
        map: appleLogoTexture,
        transparent: true,
      }),
    [appleLogoTexture]
  );

  // Chassis Proportions matching 14-inch/16-inch MacBook Pro
  const width = 3.12;
  const depth = 2.21;
  const baseThickness = 0.09;
  const hingeY = baseThickness / 2;
  const hingeZ = -depth / 2 + 0.04;
  const lidThickness = 0.045;
  const screenHeight = depth - 0.08;

  return (
    <group position={[0, -0.34, 0]}>
      {/* -------------------------------------------------------- */}
      {/* 1. STATIONARY BOTTOM CHASSIS                             */}
      {/* -------------------------------------------------------- */}
      <group position={[0, 0, 0]}>
        {/* Main Base Aluminum Enclosure */}
        <mesh position={[0, 0, 0]} material={aluminumMaterial} castShadow receiveShadow>
          <boxGeometry args={[width, baseThickness, depth]} />
        </mesh>

        {/* Front thumb scoop */}
        <mesh position={[0, baseThickness * 0.25, depth / 2 - 0.015]} material={aluminumMaterial}>
          <boxGeometry args={[0.55, 0.025, 0.04]} />
        </mesh>

        {/* Recessed Keyboard Well with Magic Keyboard Keycaps Texture */}
        <mesh
          position={[0, baseThickness / 2 + 0.003, -0.22]}
          rotation={[-Math.PI / 2, 0, 0]}
          material={keyboardWellMaterial}
        >
          <planeGeometry args={[2.58, 1.24]} />
        </mesh>

        {/* Tactile Keycap Rim Inset */}
        <lineSegments
          position={[0, baseThickness / 2 + 0.004, -0.22]}
          rotation={[-Math.PI / 2, 0, 0]}
        >
          <edgesGeometry args={[new THREE.PlaneGeometry(2.585, 1.245)]} />
          <lineBasicMaterial color="#0A0B0E" />
        </lineSegments>

        {/* Large Force Touch Trackpad */}
        <mesh position={[0, baseThickness / 2 + 0.002, 0.60]} material={trackpadMaterial}>
          <boxGeometry args={[1.22, 0.004, 0.76]} />
        </mesh>

        {/* Trackpad Accent Border */}
        <lineSegments position={[0, baseThickness / 2 + 0.003, 0.60]}>
          <edgesGeometry args={[new THREE.BoxGeometry(1.222, 0.004, 0.762)]} />
          <lineBasicMaterial color="#2E313A" />
        </lineSegments>

        {/* Speaker Perforations (Left & Right) */}
        <mesh position={[-1.42, baseThickness / 2 + 0.002, -0.22]} material={aluminumMaterial}>
          <boxGeometry args={[0.16, 0.002, 1.18]} />
        </mesh>
        <mesh position={[1.42, baseThickness / 2 + 0.002, -0.22]} material={aluminumMaterial}>
          <boxGeometry args={[0.16, 0.002, 1.18]} />
        </mesh>

        {/* Rubber Feet beneath bottom */}
        {[-1.38, 1.38].map((fx) =>
          [-0.92, 0.92].map((fz) => (
            <mesh key={`${fx}-${fz}`} position={[fx, -baseThickness / 2 - 0.006, fz]}>
              <cylinderGeometry args={[0.042, 0.042, 0.012, 16]} />
              <meshStandardMaterial color="#0A0B0E" roughness={0.9} />
            </mesh>
          ))
        )}

        {/* Rear Hinge Cylinder */}
        <mesh
          position={[0, hingeY, hingeZ]}
          rotation={[0, 0, Math.PI / 2]}
          material={aluminumMaterial}
        >
          <cylinderGeometry args={[0.038, 0.038, width - 0.42, 32]} />
        </mesh>
      </group>

      {/* -------------------------------------------------------- */}
      {/* 2. ROTATING DISPLAY LID (Around Rear Hinge Pivot)        */}
      {/* -------------------------------------------------------- */}
      <group ref={hingeRef} position={[0, hingeY, hingeZ]}>
        {/*
          When closed (rotation.x = 0):
          - Lid extends forward along +Z from z=0 to z=screenHeight
          - Top surface is at +Y (skyward)
          - Bottom surface is at 0 (touching keyboard)
          When open (rotation.x = +lidAngle ~ 105°):
          - Lid arches UP towards +Y and tilts slightly backward (-Z)
          - Screen faces forward (+Z) towards user/camera
          - Apple logo faces backward (-Z)
        */}
        <group position={[0, 0, screenHeight / 2]}>
          {/* Outer Shell Enclosure */}
          <mesh position={[0, lidThickness / 2, 0]} material={aluminumMaterial} castShadow>
            <boxGeometry args={[width, lidThickness, screenHeight]} />
          </mesh>

          {/* Mirror-Polished Apple Logo Silhouette on outer lid (Facing skyward when closed) */}
          <mesh
            position={[0, lidThickness + 0.002, 0]}
            rotation={[-Math.PI / 2, 0, 0]}
            material={appleLogoMaterial}
          >
            <planeGeometry args={[0.38, 0.38]} />
          </mesh>

          {/* Hardware Camera Notch Geometry */}
          <mesh
            position={[0, -lidThickness / 2 - 0.005, screenHeight / 2 - 0.038]}
            material={bezelMaterial}
          >
            <boxGeometry args={[0.28, 0.004, 0.068]} />
          </mesh>

          {/* Camera Lens Aperture */}
          <mesh
            position={[0, -lidThickness / 2 - 0.008, screenHeight / 2 - 0.038]}
            rotation={[Math.PI / 2, 0, 0]}
          >
            <circleGeometry args={[0.014, 16]} />
            <meshBasicMaterial color="#050810" />
          </mesh>

          {/* Camera Indicator LED */}
          <mesh
            position={[0.05, -lidThickness / 2 - 0.008, screenHeight / 2 - 0.038]}
            rotation={[Math.PI / 2, 0, 0]}
          >
            <circleGeometry args={[0.004, 12]} />
            <meshBasicMaterial color="#35C8F2" />
          </mesh>

          {/* Liquid Retina Display Screen Plane */}
          <mesh
            ref={screenMeshRef}
            position={[0, -lidThickness / 2 - 0.002, 0]}
            rotation={[Math.PI / 2, 0, 0]}
          >
            <planeGeometry args={[width - 0.08, screenHeight - 0.08]} />
            <meshBasicMaterial
              map={currentTexture}
              side={THREE.DoubleSide}
              toneMapped={false}
            />
          </mesh>
        </group>
      </group>
    </group>
  );
};
