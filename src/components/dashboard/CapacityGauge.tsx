import React from 'react';
import type { CapacityStatus } from '../../types/telemetry';

interface CapacityGaugeProps {
  percent: number;
  heightCm: number;
  maxHeightCm: number;
  status: CapacityStatus;
  compact?: boolean;
}

const STATUS_STROKE: Record<CapacityStatus, string> = {
  tersedia: '#3F6B3A',
  hampir_penuh: '#D97706',
  penuh: '#DC2626',
  kosong: '#94A3B8'
};

export const CapacityGauge: React.FC<CapacityGaugeProps> = ({
  percent,
  heightCm,
  maxHeightCm,
  status,
  compact = false
}) => {
  const clamped = Math.max(0, Math.min(100, percent));
  const strokeColor = STATUS_STROKE[status];

  // Semi-circular arc geometry (180 degrees from left to right)
  const radius = compact ? 42 : 52;
  const strokeW = compact ? 8 : 10;
  const cx = radius + strokeW;
  const cy = radius + strokeW;
  const width = cx * 2;
  const height = cy + 8;

  const circumference = Math.PI * radius;
  const dashOffset = circumference * (1 - clamped / 100);

  // Architectural fine tick marks along the inner arc (inspired by Style #3 SolarSync)
  const tickCount = 13;
  const ticks = Array.from({ length: tickCount }, (_, i) => {
    const angle = Math.PI + (i / (tickCount - 1)) * Math.PI;
    const rInner = radius - strokeW * 0.95;
    const rOuter = radius - strokeW * 0.55;
    return {
      x1: cx + Math.cos(angle) * rInner,
      y1: cy + Math.sin(angle) * rInner,
      x2: cx + Math.cos(angle) * rOuter,
      y2: cy + Math.sin(angle) * rOuter
    };
  });

  return (
    <div className="flex flex-col items-center">
      <svg
        width={width}
        height={height}
        viewBox={`0 0 ${width} ${height}`}
        role="img"
        aria-label={`Kapasitas terisi ${clamped.toFixed(0)} persen, tinggi ${heightCm.toFixed(1)} dari ${maxHeightCm} sentimeter`}
        className="overflow-visible"
      >
        {/* Background track */}
        <path
          d={`M ${strokeW} ${cy} A ${radius} ${radius} 0 0 1 ${width - strokeW} ${cy}`}
          fill="none"
          stroke="#E6ECE6"
          strokeWidth={strokeW}
          strokeLinecap="round"
        />

        {/* Subtle architectural tick marks */}
        {ticks.map((tk, idx) => (
          <line
            key={idx}
            x1={tk.x1}
            y1={tk.y1}
            x2={tk.x2}
            y2={tk.y2}
            stroke="#CBD5CE"
            strokeWidth="1.2"
            strokeLinecap="round"
          />
        ))}

        {/* Active filled arc */}
        <path
          d={`M ${strokeW} ${cy} A ${radius} ${radius} 0 0 1 ${width - strokeW} ${cy}`}
          fill="none"
          stroke={strokeColor}
          strokeWidth={strokeW}
          strokeLinecap="round"
          strokeDasharray={circumference}
          strokeDashoffset={dashOffset}
          className="transition-[stroke-dashoffset,stroke] duration-500 ease-out"
        />

        {/* Center percentage readout */}
        <text
          x={cx}
          y={cy - 10}
          textAnchor="middle"
          className="fill-ink font-serif font-semibold tabular-nums"
          style={{ fontSize: compact ? '20px' : '24px' }}
        >
          {Math.round(clamped)}%
        </text>
        <text
          x={cx}
          y={cy + 5}
          textAnchor="middle"
          className="fill-ink-muted font-mono tabular-nums"
          style={{ fontSize: '10px' }}
        >
          {heightCm.toFixed(0)}/{maxHeightCm} cm
        </text>
      </svg>
    </div>
  );
};
