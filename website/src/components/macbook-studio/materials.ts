import * as T from 'three';

export type Finish = 'silver' | 'space-gray' | 'space-black';

export function createMaterials() {
  const metal = new T.MeshPhysicalMaterial({
    color: 0x1b1c20, // Stealth Space Black
    metalness: 0.94,
    roughness: 0.38,
    clearcoat: 0.08,
    clearcoatRoughness: 0.32,
  });

  // Fine machining grain is generated in the shader. No photographic texture maps.
  metal.onBeforeCompile = (shader) => {
    shader.vertexShader = 'varying vec3 vGrain;\n' + shader.vertexShader;
    shader.vertexShader = shader.vertexShader.replace(
      '#include <begin_vertex>',
      '#include <begin_vertex>\nvGrain = position;',
    );
    shader.fragmentShader = 'varying vec3 vGrain;\n' + shader.fragmentShader;
    shader.fragmentShader = shader.fragmentShader.replace(
      '#include <roughnessmap_fragment>',
      `
      #include <roughnessmap_fragment>
      vec3 grainCell = floor(vGrain * 9000.0);
      float grain = fract(sin(dot(grainCell, vec3(12.9898,78.233,37.719))) * 43758.5453);
      float grainFade = 1.0 / (1.0 + length(fwidth(vGrain)) * 9000.0);
      roughnessFactor = clamp(roughnessFactor + (grain - 0.5) * 0.08 * grainFade, 0.22, 0.65);
    `,
    );
  };
  metal.customProgramCacheKey = () => 'original-machined-aluminum';

  const trackpad = metal.clone();
  trackpad.roughness = 0.44;

  const edge = metal.clone();
  edge.roughness = 0.22;

  const black = new T.MeshStandardMaterial({
    color: 0x060709,
    roughness: 0.75,
    metalness: 0.12,
  });

  const key = new T.MeshPhysicalMaterial({
    color: 0x07080a,
    roughness: 0.62,
    metalness: 0.05,
    clearcoat: 0.05,
    specularIntensity: 0.35,
  });

  const rubber = new T.MeshStandardMaterial({
    color: 0x121214,
    roughness: 0.96,
  });

  const glass = new T.MeshPhysicalMaterial({
    color: 0x030304,
    roughness: 0.15,
    metalness: 0.02,
    specularIntensity: 0.4,
    clearcoat: 0.3,
    clearcoatRoughness: 0.05,
  });

  // Authentic Liquid Retina XDR protective display glass overlay
  const displayGlass = new T.MeshPhysicalMaterial({
    color: 0x040508,
    roughness: 0.05,
    metalness: 0.08,
    transmission: 0.94,
    transparent: true,
    opacity: 0.88,
    ior: 1.52,
    specularIntensity: 0.55,
    clearcoat: 0.9,
    clearcoatRoughness: 0.04,
    side: T.DoubleSide,
  });

  const logo = new T.MeshPhysicalMaterial({
    color: 0x040405,
    metalness: 0.65,
    roughness: 0.14,
    envMapIntensity: 0.55,
    polygonOffset: true,
    polygonOffsetFactor: -1,
    polygonOffsetUnits: -2,
    side: T.DoubleSide,
  });

  const gold = new T.MeshStandardMaterial({
    color: 0xb7a674,
    metalness: 0.85,
    roughness: 0.3,
  });

  const silver = new T.Color(0xbfc1c5);
  const spaceBlack = new T.Color(0x191a1e);

  return {
    metal,
    trackpad,
    edge,
    black,
    key,
    rubber,
    glass,
    displayGlass,
    logo,
    gold,
    setFinish(blend: number) {
      for (const m of [metal, trackpad, edge])
        m.color.lerpColors(silver, spaceBlack, blend);
    },
  };
}

export type Materials = ReturnType<typeof createMaterials>;
