import React from 'react';
import { Html } from '@react-three/drei';
import type { OrganicDeviceTelemetry } from '../../types/telemetry';
import { CAPACITY_STATUS_LABELS } from '../../types/telemetry';

interface IoTHotspotsProps {
  bay: OrganicDeviceTelemetry;
  opacity: number;
  activePin: string | null;
  onSelectPin: (pinId: string | null) => void;
}

interface PinItem {
  id: string;
  position: [number, number, number];
  code: string;
  label: string;
  reading: string;
  detail: string;
  dotColor: string;
  borderColor: string;
}

export const IoTHotspots: React.FC<IoTHotspotsProps> = ({
  bay,
  opacity,
  activePin,
  onSelectPin
}) => {
  if (opacity < 0.12) return null;

  const ex = bay.extra_data;

  const pins: PinItem[] = [
    {
      id: 'esp32',
      position: [0.35, 0.85, -0.34],
      code: 'MCU',
      label: 'ESP32 IP65',
      reading: bay.online ? 'ONLINE' : 'OFFLINE',
      detail: `Node ${bay.device_code} mengirim JSON berat & ketinggian via HTTP POST ke server.`,
      dotColor: '#15803d',
      borderColor: '#3f6b3a'
    },
    {
      id: 'height',
      position: [0.02, 0.72, -0.04],
      code: 'TINGGI',
      label: 'Sensor Ketinggian',
      reading: `${bay.height_cm.toFixed(0)} cm (${bay.capacity_percent.toFixed(0)}%)`,
      detail: `Status: ${CAPACITY_STATUS_LABELS[bay.capacity_status]}. Tinggi tumpukan dari dasar wadah (maks. ${bay.max_height_cm} cm).`,
      dotColor: bay.capacity_percent >= 90 ? '#b91c1c' : bay.capacity_percent >= 65 ? '#b45309' : '#0369a1',
      borderColor: bay.capacity_percent >= 90 ? '#b91c1c' : bay.capacity_percent >= 65 ? '#b45309' : '#0369a1'
    },
    {
      id: 'weight',
      position: [-0.26, 0.34, 0.16],
      code: 'BERAT',
      label: 'Sensor Berat (Load Cell)',
      reading: `${bay.weight_kg.toFixed(1)} kg`,
      detail: `Mengukur massa sampah organik di dalam bilik (kapasitas acuan ${bay.max_weight_kg} kg).`,
      dotColor: '#3f6b3a',
      borderColor: '#3f6b3a'
    },
    {
      id: 'extra_temp',
      position: [-0.04, 0.86, -0.37],
      code: 'OPSIONAL',
      label: 'Slot Sensor Tambahan',
      reading: `${ex.compost_temp.toFixed(1)}°C · ${ex.gas_ppm} ppm`,
      detail: 'Tersimpan pada kolom extra_data JSON jika tim Elektro memasang sensor suhu/gas.',
      dotColor: '#9a3412',
      borderColor: '#9a3412'
    },
    {
      id: 'actuators',
      position: [-0.46, 0.84, -0.08],
      code: 'AKTUATOR',
      label: 'Kipas & Nozzle EM4',
      reading: ex.fan_on ? 'KIPAS ON' : ex.pump_on ? 'POMPA ON' : 'SIAGA',
      detail: `Kipas Aerasi: ${ex.fan_on ? 'MENYALA' : 'MATI'} · Nozzle EM4: ${ex.pump_on ? 'MENYALA' : 'MATI'}.`,
      dotColor: ex.fan_on || ex.pump_on ? '#0f766e' : '#52635b',
      borderColor: '#0f766e'
    }
  ];

  return (
    <group name="IoTHotspots">
      {pins.map((pin) => {
        const isSelected = activePin === pin.id;
        return (
          <Html key={pin.id} position={pin.position} center zIndexRange={[30, 0]}>
            <div
              style={{ opacity }}
              className="relative flex flex-col items-center transition-opacity duration-300"
            >
              <button
                type="button"
                onClick={() => onSelectPin(isSelected ? null : pin.id)}
                aria-expanded={isSelected}
                aria-label={`${pin.label}: ${pin.reading}`}
                style={{ borderColor: pin.borderColor }}
                className="group flex cursor-pointer items-center gap-1.5 whitespace-nowrap rounded-lg border bg-white/90 px-2.5 py-1 text-left shadow-sm backdrop-blur-md transition-transform duration-200 hover:-translate-y-0.5"
              >
                <span
                  style={{ backgroundColor: pin.dotColor }}
                  className="h-2 w-2 shrink-0 rounded-full"
                />
                <span className="font-mono text-[10px] font-semibold uppercase tracking-wider text-ink-muted">
                  {pin.code}
                </span>
                <span className="font-mono text-[11px] font-semibold tabular-nums text-ink">
                  {pin.reading}
                </span>
              </button>

              {isSelected && (
                <div className="mt-1.5 w-60 rounded-xl border border-forest/25 bg-white/95 p-2.5 text-left shadow-md backdrop-blur-md">
                  <div className="flex items-center justify-between gap-2 border-b border-blueprint pb-1">
                    <span className="text-xs font-semibold text-ink">{pin.label}</span>
                    <span className="font-mono text-[11px] font-semibold text-forest">
                      {pin.reading}
                    </span>
                  </div>
                  <p className="mt-1.5 text-[11px] leading-relaxed text-ink-muted">{pin.detail}</p>
                </div>
              )}
            </div>
          </Html>
        );
      })}
    </group>
  );
};
