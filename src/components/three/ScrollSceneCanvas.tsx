import React, { useEffect, useRef } from 'react';
import * as THREE from 'three';
import { Canvas, useFrame, useThree } from '@react-three/fiber';
import { ContactShadows } from '@react-three/drei';
import type { OrganicDeviceTelemetry } from '../../types/telemetry';
import { ComposterBayMesh } from './ComposterBayMesh';
import { sampleMotion } from './motionConfig';

interface ScrollSceneCanvasProps {
  bay: OrganicDeviceTelemetry;
  scrollProgressRef: React.MutableRefObject<number>;
  pinsOpacity: number;
  dimsOpacity: number;
  showSketchEdges: boolean;
  xrayEnabled: boolean;
  activePin: string | null;
  onSelectPin: (pinId: string | null) => void;
}

interface SceneRigProps extends ScrollSceneCanvasProps {
  dragYawRef: React.MutableRefObject<number>;
  dragPitchRef: React.MutableRefObject<number>;
}

const SceneRig: React.FC<SceneRigProps> = ({
  bay,
  scrollProgressRef,
  pinsOpacity,
  dimsOpacity,
  showSketchEdges,
  xrayEnabled,
  activePin,
  onSelectPin,
  dragYawRef,
  dragPitchRef
}) => {
  const { camera, size } = useThree();
  const smoothProgressRef = useRef(0);
  const lidRadRef = useRef(0);
  const frontOpacityRef = useRef(1);
  const lookAtVec = useRef(new THREE.Vector3(0, 0.48, -0.02));
  const targetPosVec = useRef(new THREE.Vector3(2.75, 2.28, 3.35));
  const targetLookVec = useRef(new THREE.Vector3(0, 0.48, -0.02));
  const smoothYawRef = useRef(0);
  const smoothPitchRef = useRef(0);

  const reducedMotionRef = useRef(false);
  useEffect(() => {
    const mq = window.matchMedia('(prefers-reduced-motion: reduce)');
    reducedMotionRef.current = mq.matches;
    const onChange = (e: MediaQueryListEvent) => {
      reducedMotionRef.current = e.matches;
    };
    mq.addEventListener('change', onChange);
    return () => mq.removeEventListener('change', onChange);
  }, []);

  useFrame((_, delta) => {
    const dt = Math.min(delta, 0.05);
    const damp = reducedMotionRef.current ? 1 : Math.min(1, dt * 7.5);

    smoothProgressRef.current = THREE.MathUtils.lerp(
      smoothProgressRef.current,
      scrollProgressRef.current,
      damp
    );

    const sampled = sampleMotion(smoothProgressRef.current, xrayEnabled);
    lidRadRef.current = sampled.lidRad;
    frontOpacityRef.current = sampled.frontOpacity;

    smoothYawRef.current = THREE.MathUtils.lerp(smoothYawRef.current, dragYawRef.current, Math.min(1, dt * 8));
    smoothPitchRef.current = THREE.MathUtils.lerp(smoothPitchRef.current, dragPitchRef.current, Math.min(1, dt * 8));

    const aspect = size.width / Math.max(1, size.height);
    const isPortraitPhone = aspect < 0.72;
    const mobileScale = isPortraitPhone ? 1.88 : aspect < 0.95 ? 1.52 : aspect < 1.15 ? 1.2 : 1.0;

    // On portrait phones, gently offset camera look target slightly upward so 3D sits cleanly in middle zone
    const portraitLookYOffset = isPortraitPhone ? 0.06 : 0;
    targetLookVec.current.set(sampled.look[0], sampled.look[1] + portraitLookYOffset, sampled.look[2]);
    const relX = (sampled.cam[0] - sampled.look[0]) * mobileScale;
    const relY = (sampled.cam[1] - sampled.look[1]) * mobileScale;
    const relZ = (sampled.cam[2] - sampled.look[2]) * mobileScale;

    const r = Math.hypot(relX, relY, relZ);
    const theta = Math.atan2(relX, relZ) + smoothYawRef.current;
    const phi = THREE.MathUtils.clamp(
      Math.acos(THREE.MathUtils.clamp(relY / Math.max(0.001, r), -0.98, 0.98)) - smoothPitchRef.current,
      0.24,
      1.38
    );

    targetPosVec.current.set(
      targetLookVec.current.x + r * Math.sin(phi) * Math.sin(theta),
      targetLookVec.current.y + r * Math.cos(phi),
      targetLookVec.current.z + r * Math.sin(phi) * Math.cos(theta)
    );

    camera.position.lerp(targetPosVec.current, damp);
    lookAtVec.current.lerp(targetLookVec.current, damp);
    camera.lookAt(lookAtVec.current);
  });

  return (
    <>
      <hemisphereLight args={['#dceeff', '#ebe5d8', 0.98]} />
      <directionalLight
        position={[4.6, 6.8, 3.6]}
        intensity={1.75}
        color="#fffdf8"
        castShadow
        shadow-mapSize={[2048, 2048]}
        shadow-camera-near={1}
        shadow-camera-far={18}
        shadow-camera-left={-2.8}
        shadow-camera-right={2.8}
        shadow-camera-top={2.8}
        shadow-camera-bottom={-2.8}
        shadow-bias={-0.00035}
      />
      <directionalLight position={[-3.6, 2.8, 2.8]} intensity={0.45} color="#e6f2ff" />

      <ComposterBayMesh
        bay={bay}
        lidRadRef={lidRadRef}
        frontOpacityRef={frontOpacityRef}
        pinsOpacity={pinsOpacity}
        dimsOpacity={dimsOpacity}
        isCompactViewport={size.width < 768}
        showSketchEdges={showSketchEdges}
        xrayEnabled={xrayEnabled}
        activePin={activePin}
        onSelectPin={onSelectPin}
      />

      <ContactShadows
        position={[0, -0.091, 0.04]}
        opacity={0.34}
        scale={5.4}
        blur={1.9}
        far={2.2}
        color="#5b748f"
      />
    </>
  );
};

export const ScrollSceneCanvas: React.FC<ScrollSceneCanvasProps> = (props) => {
  const dragYawRef = useRef(0);
  const dragPitchRef = useRef(0);
  const draggingRef = useRef(false);
  const lastPointerRef = useRef({ x: 0, y: 0 });

  const onPointerDown = (e: React.PointerEvent<HTMLDivElement>) => {
    draggingRef.current = true;
    lastPointerRef.current = { x: e.clientX, y: e.clientY };
  };

  const onPointerMove = (e: React.PointerEvent<HTMLDivElement>) => {
    if (!draggingRef.current) return;
    const dx = e.clientX - lastPointerRef.current.x;
    const dy = e.clientY - lastPointerRef.current.y;
    dragYawRef.current = THREE.MathUtils.clamp(dragYawRef.current + dx * 0.006, -0.85, 0.85);
    dragPitchRef.current = THREE.MathUtils.clamp(dragPitchRef.current + dy * 0.004, -0.25, 0.35);
    lastPointerRef.current = { x: e.clientX, y: e.clientY };
  };

  const onPointerUp = () => {
    draggingRef.current = false;
  };

  const onDoubleClick = () => {
    dragYawRef.current = 0;
    dragPitchRef.current = 0;
  };

  return (
    <div
      onPointerDown={onPointerDown}
      onPointerMove={onPointerMove}
      onPointerUp={onPointerUp}
      onPointerLeave={onPointerUp}
      onDoubleClick={onDoubleClick}
      className="h-full w-full cursor-grab active:cursor-grabbing"
      aria-label="Model 3D interaktif bak komposter organik bergaya arsitektural. Geser untuk melihat sudut 3D, klik dua kali untuk mereset."
      role="region"
    >
      <Canvas
        shadows
        dpr={[1, 2]}
        camera={{ fov: 30, near: 0.1, far: 40, position: [2.75, 2.28, 3.35] }}
        gl={{ antialias: true, alpha: true, powerPreference: 'high-performance' }}
      >
        <SceneRig {...props} dragYawRef={dragYawRef} dragPitchRef={dragPitchRef} />
      </Canvas>
    </div>
  );
};
