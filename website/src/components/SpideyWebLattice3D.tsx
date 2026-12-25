import React, { useRef, useMemo } from 'react';
import { useFrame } from '@react-three/fiber';
import * as THREE from 'three';

interface SpideyWebLattice3DProps {
  progressRef: React.MutableRefObject<number>;
}

export const SpideyWebLattice3D: React.FC<SpideyWebLattice3DProps> = ({ progressRef }) => {
  const groupRef = useRef<THREE.Group>(null);
  const pointsRef = useRef<THREE.Points>(null);

  // Procedural 3D Spider-Verse Web Filament Network
  const { linePositions, lineColors, nodePositions, nodeColors } = useMemo(() => {
    const lines: number[] = [];
    const colors: number[] = [];
    const nodes: number[] = [];
    const nColors: number[] = [];

    const radialSpokes = 16;
    const webRings = 9;
    const maxRadius = 5.8;
    const baseZ = -1.8;

    const crimson = new THREE.Color('#E83345');
    const cyan = new THREE.Color('#35C8F2');
    const deepCrimson = new THREE.Color('#5E121B');

    // Store calculated vertices for ring connections: ringIndex -> spokeIndex -> Vector3
    const ringVertices: THREE.Vector3[][] = [];

    // 1. Generate concentric polygonal web rings with slight organic catenary droop
    for (let r = 0; r < webRings; r++) {
      const ringRatio = (r + 1) / webRings;
      const radius = Math.pow(ringRatio, 1.25) * maxRadius;
      // Parabolic depth in Z: rings curve back into space
      const z = baseZ - Math.pow(ringRatio, 1.4) * 2.8;

      const ringList: THREE.Vector3[] = [];

      for (let s = 0; s < radialSpokes; s++) {
        const angle = (s / radialSpokes) * Math.PI * 2;
        // Subtle organic offset
        const jitterR = radius * (1 + Math.sin(s * 3.7 + r * 1.9) * 0.04);
        const x = Math.cos(angle) * jitterR;
        const y = Math.sin(angle) * jitterR + 0.35; // centered behind upper display
        const vertex = new THREE.Vector3(x, y, z);
        ringList.push(vertex);

        // Store intersection nodes
        nodes.push(x, y, z);
        const nodeColor = s % 2 === 0 ? crimson : cyan;
        nColors.push(nodeColor.r, nodeColor.g, nodeColor.b);
      }
      ringVertices.push(ringList);
    }

    // 2. Connect radial spokes from center outward
    const centerPoint = new THREE.Vector3(0, 0.35, baseZ + 0.2);
    for (let s = 0; s < radialSpokes; s++) {
      let prev = centerPoint;
      for (let r = 0; r < webRings; r++) {
        const curr = ringVertices[r][s];
        lines.push(prev.x, prev.y, prev.z, curr.x, curr.y, curr.z);

        const col = s % 3 === 0 ? cyan : s % 2 === 0 ? crimson : deepCrimson;
        colors.push(col.r, col.g, col.b, col.r, col.g, col.b);
        prev = curr;
      }
    }

    // 3. Connect concentric polygonal spiral rings
    for (let r = 0; r < webRings; r++) {
      for (let s = 0; s < radialSpokes; s++) {
        const p1 = ringVertices[r][s];
        const p2 = ringVertices[r][(s + 1) % radialSpokes];

        // Midpoint slight sag/droop
        const mid = new THREE.Vector3().addVectors(p1, p2).multiplyScalar(0.5);
        mid.y -= 0.04 * (r + 1);

        lines.push(p1.x, p1.y, p1.z, mid.x, mid.y, mid.z);
        lines.push(mid.x, mid.y, mid.z, p2.x, p2.y, p2.z);

        const ringCol = r % 2 === 0 ? crimson : cyan;
        colors.push(ringCol.r, ringCol.g, ringCol.b, ringCol.r, ringCol.g, ringCol.b);
        colors.push(ringCol.r, ringCol.g, ringCol.b, ringCol.r, ringCol.g, ringCol.b);
      }
    }

    return {
      linePositions: new Float32Array(lines),
      lineColors: new Float32Array(colors),
      nodePositions: new Float32Array(nodes),
      nodeColors: new Float32Array(nColors),
    };
  }, []);

  // Subtle floating ember micro-sparks
  const particles = useMemo(() => {
    const count = 90;
    const positions = new Float32Array(count * 3);
    for (let i = 0; i < count; i++) {
      positions[i * 3 + 0] = (Math.random() - 0.5) * 8.5;
      positions[i * 3 + 1] = (Math.random() - 0.5) * 5.5 + 0.3;
      positions[i * 3 + 2] = -1.2 - Math.random() * 4.2;
    }
    return positions;
  }, []);

  useFrame((state) => {
    if (!groupRef.current) return;
    const time = state.clock.getElapsedTime();
    const p = progressRef.current;

    // Organic floating breathing & scroll-driven parallax rotation
    groupRef.current.rotation.z = Math.sin(time * 0.18) * 0.04 + p * 0.15;
    groupRef.current.position.y = Math.sin(time * 0.35) * 0.05 - p * 0.22;
    groupRef.current.position.z = THREE.MathUtils.lerp(
      groupRef.current.position.z,
      -p * 0.6,
      0.08,
    );

    // Node pulse intensity
    if (pointsRef.current) {
      const s = 1.0 + Math.sin(time * 2.4) * 0.15;
      pointsRef.current.scale.set(s, s, s);
    }
  });

  return (
    <group ref={groupRef} position={[0, 0, 0]}>
      {/* 3D Web Lines */}
      <lineSegments>
        <bufferGeometry>
          <bufferAttribute
            attach="attributes-position"
            args={[linePositions, 3]}
          />
          <bufferAttribute
            attach="attributes-color"
            args={[lineColors, 3]}
          />
        </bufferGeometry>
        <lineBasicMaterial
          vertexColors
          transparent
          opacity={0.38}
          blending={THREE.AdditiveBlending}
          depthWrite={false}
        />
      </lineSegments>

      {/* Glowing Intersection Nodes */}
      <points ref={pointsRef}>
        <bufferGeometry>
          <bufferAttribute
            attach="attributes-position"
            args={[nodePositions, 3]}
          />
          <bufferAttribute
            attach="attributes-color"
            args={[nodeColors, 3]}
          />
        </bufferGeometry>
        <pointsMaterial
          size={0.042}
          vertexColors
          transparent
          opacity={0.75}
          blending={THREE.AdditiveBlending}
          depthWrite={false}
        />
      </points>

      {/* Drifting Embers */}
      <points>
        <bufferGeometry>
          <bufferAttribute
            attach="attributes-position"
            args={[particles, 3]}
          />
        </bufferGeometry>
        <pointsMaterial
          size={0.024}
          color="#35C8F2"
          transparent
          opacity={0.55}
          blending={THREE.AdditiveBlending}
          depthWrite={false}
        />
      </points>
    </group>
  );
};
