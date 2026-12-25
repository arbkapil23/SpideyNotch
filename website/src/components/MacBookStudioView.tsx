import React, { useMemo, useEffect, useRef } from 'react';
import { useFrame } from '@react-three/fiber';
import * as THREE from 'three';
import { createLaptop, LaptopInstance } from './macbook-studio/laptop';
import { SPIDEY_MODULES } from '../types/modules';

interface MacBookStudioViewProps {
  progressRef: React.MutableRefObject<number>;
  activeTextureUrl: string;
  notchScreenRef?: React.MutableRefObject<{ x: number; y: number } | null>;
}

export const MacBookStudioView: React.FC<MacBookStudioViewProps> = ({
  progressRef,
  activeTextureUrl,
  notchScreenRef,
}) => {
  const laptopRef = useRef<LaptopInstance | null>(null);
  const tempVec = useMemo(() => new THREE.Vector3(), []);

  // Preload and cache all desktop textures synchronously in a map
  const textureMap = useMemo(() => {
    const loader = new THREE.TextureLoader();
    const map = new Map<string, THREE.Texture>();

    // Load clean standby desktop (with notch and dock, app closed)
    const standbyTex = loader.load('/desktop-screens/clean-standby.webp');
    standbyTex.colorSpace = THREE.SRGBColorSpace;
    standbyTex.generateMipmaps = true;
    standbyTex.minFilter = THREE.LinearMipmapLinearFilter;
    standbyTex.magFilter = THREE.LinearFilter;
    map.set('/desktop-screens/clean-standby.webp', standbyTex);

    // Fallback
    const fallbackTex = loader.load('/desktop-screens/clean-standby.png');
    fallbackTex.colorSpace = THREE.SRGBColorSpace;
    fallbackTex.generateMipmaps = true;
    map.set('/desktop-screens/clean-standby.png', fallbackTex);

    // Load each sanitized module composite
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

  // Instantiate the procedural 16-inch notebook
  const laptop = useMemo(() => {
    const instance = createLaptop();
    laptopRef.current = instance;
    return instance;
  }, []);

  // Update screen texture when activeTextureUrl changes
  useEffect(() => {
    if (laptop && activeTextureUrl) {
      const tex =
        textureMap.get(activeTextureUrl) ||
        textureMap.get('/desktop-screens/clean-standby.webp');
      if (tex) {
        laptop.screenMaterial.map = tex;
        laptop.screenMaterial.needsUpdate = true;
      }
    }
  }, [laptop, activeTextureUrl, textureMap]);

  // Clean up Three.js resources on unmount
  useEffect(() => {
    return () => {
      if (laptopRef.current) {
        laptopRef.current.root.traverse((obj) => {
          if (obj instanceof THREE.Mesh) {
            obj.geometry?.dispose();
            if (Array.isArray(obj.material)) {
              obj.material.forEach((m) => m.dispose());
            } else if (obj.material) {
              obj.material.dispose();
            }
          }
        });
      }
    };
  }, []);

  // 60/120fps reactive frame update: calculate smooth lid opening angle and track notch world coordinates
  useFrame(({ camera, size }) => {
    if (!laptop) return;

    const progress = progressRef.current;

    // Act 1: 0.00 to 0.22 opens lid smoothly from 0 deg to 105 deg
    // Using smooth cubic ease out for buttery physics
    const t = Math.min(1, Math.max(0, progress / 0.22));
    const smoothT = t * t * (3 - 2 * t);
    const targetDegrees = smoothT * 105;

    laptop.setLid(targetDegrees);

    // Track subpixel screen coordinates of the physical notch
    if (notchScreenRef && laptop.notchTarget) {
      laptop.notchTarget.getWorldPosition(tempVec);
      tempVec.project(camera);
      const px = (tempVec.x * 0.5 + 0.5) * size.width;
      const py = (-tempVec.y * 0.5 + 0.5) * size.height;
      notchScreenRef.current = { x: px, y: py };
    }
  });

  return (
    <primitive
      object={laptop.root}
      position={[0, -0.22, 0.15]}
      scale={[0.82, 0.82, 0.82]}
      castShadow
      receiveShadow
    />
  );
};
