import React from 'react';

/**
 * Pure decorative architectural drafting overlay inspired by Reference #4:
 * hairline concentric drafting rings, subtle organic contour waves, and (+) crosshairs.
 */
export const BlueprintDecor: React.FC = () => {
  return (
    <div aria-hidden="true" className="pointer-events-none absolute inset-0 overflow-hidden">
      <svg
        viewBox="0 0 1440 900"
        preserveAspectRatio="xMidYMid slice"
        className="h-full w-full"
        fill="none"
      >
        {/* Subtle concentric drafting rings behind the centered 3D composter */}
        <circle
          cx="720"
          cy="455"
          r="250"
          stroke="#3F6B3A"
          strokeOpacity="0.1"
          strokeWidth="1"
        />
        <circle
          cx="720"
          cy="455"
          r="355"
          stroke="#3F6B3A"
          strokeOpacity="0.065"
          strokeWidth="1"
          strokeDasharray="4 6"
        />

        {/* Delicate horizontal organic topography lines */}
        <path
          d="M 0 190 C 310 155, 520 235, 760 205 C 1020 175, 1210 230, 1440 198"
          stroke="#3F6B3A"
          strokeOpacity="0.08"
          strokeWidth="1"
        />
        <path
          d="M 0 715 C 290 745, 560 675, 820 710 C 1080 742, 1260 688, 1440 720"
          stroke="#3F6B3A"
          strokeOpacity="0.08"
          strokeWidth="1"
        />

        {/* Subtle vertical axis guide */}
        <line
          x1="720"
          y1="80"
          x2="720"
          y2="165"
          stroke="#3F6B3A"
          strokeOpacity="0.14"
          strokeWidth="1"
        />

        {/* Architectural (+) registration crosshairs */}
        {[
          [340, 150],
          [1100, 150],
          [340, 740],
          [1100, 740]
        ].map(([x, y], idx) => (
          <g key={idx} stroke="#3F6B3A" strokeOpacity="0.28" strokeWidth="1">
            <line x1={x - 7} y1={y} x2={x + 7} y2={y} />
            <line x1={x} y1={y - 7} x2={x} y2={y + 7} />
          </g>
        ))}
      </svg>
    </div>
  );
};
