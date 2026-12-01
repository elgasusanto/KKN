import React, { createContext, useCallback, useContext, useEffect, useMemo, useState } from 'react';
import type { OrganicDeviceTelemetry, SimulatorScenario } from '../types/telemetry';
import {
  addWasteLoad,
  applyDeviceScenario,
  createInitialDevices,
  stepDeviceTelemetry
} from './iotSimulator';

interface TelemetryContextValue {
  devices: OrganicDeviceTelemetry[];
  penampunganBays: OrganicDeviceTelemetry[];
  wargaPoints: OrganicDeviceTelemetry[];
  selectedBayNumber: number;
  selectedBay: OrganicDeviceTelemetry;
  isRunning: boolean;
  lastUpdated: Date;
  selectBay: (bayNumber: number) => void;
  toggleRunning: () => void;
  triggerScenario: (scenario: SimulatorScenario, deviceCode?: string) => void;
  toggleActuator: (actuator: 'fan_on' | 'pump_on') => void;
  simulateWasteDeposit: (deviceCode: string, deltaKg: number) => void;
  emptyDevice: (deviceCode: string) => void;
  resetAllSimulation: () => void;
}

const TelemetryContext = createContext<TelemetryContextValue | null>(null);

export const TelemetryProvider: React.FC<{ children: React.ReactNode }> = ({ children }) => {
  const [devices, setDevices] = useState<OrganicDeviceTelemetry[]>(() => createInitialDevices());
  const [selectedBayNumber, setSelectedBayNumber] = useState<number>(2);
  const [isRunning, setIsRunning] = useState<boolean>(true);
  const [lastUpdated, setLastUpdated] = useState<Date>(() => new Date());

  useEffect(() => {
    if (!isRunning) return;
    const timer = window.setInterval(() => {
      setDevices((prev) => prev.map(stepDeviceTelemetry));
      setLastUpdated(new Date());
    }, 2500);
    return () => window.clearInterval(timer);
  }, [isRunning]);

  const selectBay = useCallback((bayNumber: number) => {
    setSelectedBayNumber(bayNumber);
  }, []);

  const toggleRunning = useCallback(() => {
    setIsRunning((v) => !v);
  }, []);

  const triggerScenario = useCallback(
    (scenario: SimulatorScenario, deviceCode?: string) => {
      setDevices((prev) =>
        prev.map((d) => {
          const match = deviceCode
            ? d.device_code === deviceCode
            : d.source_type === 'tempat_penampungan' && d.bay_number === selectedBayNumber;
          return match ? applyDeviceScenario(d, scenario) : d;
        })
      );
      setLastUpdated(new Date());
    },
    [selectedBayNumber]
  );

  const toggleActuator = useCallback(
    (actuator: 'fan_on' | 'pump_on') => {
      setDevices((prev) =>
        prev.map((d) => {
          if (d.source_type !== 'tempat_penampungan' || d.bay_number !== selectedBayNumber) {
            return d;
          }
          return {
            ...d,
            recorded_at: new Date().toISOString(),
            extra_data: {
              ...d.extra_data,
              auto_mode: false,
              [actuator]: !d.extra_data[actuator]
            }
          };
        })
      );
      setLastUpdated(new Date());
    },
    [selectedBayNumber]
  );

  const simulateWasteDeposit = useCallback((deviceCode: string, deltaKg: number) => {
    setDevices((prev) =>
      prev.map((d) => (d.device_code === deviceCode ? addWasteLoad(d, deltaKg) : d))
    );
    setLastUpdated(new Date());
  }, []);

  const emptyDevice = useCallback((deviceCode: string) => {
    setDevices((prev) =>
      prev.map((d) => {
        if (d.device_code !== deviceCode) return d;
        return {
          ...d,
          weight_kg: 1.5,
          height_cm: 3.0,
          capacity_percent: 4.0,
          capacity_status: d.source_type === 'tempat_penampungan' ? 'kosong' : 'tersedia',
          status_note:
            d.source_type === 'tempat_penampungan'
              ? 'Bilik baru saja dikosongkan dan siap menerima batch baru.'
              : 'Wadah warga sudah dikosongkan dan siap digunakan kembali.',
          lid_open: d.source_type === 'tempat_penampungan',
          recorded_at: new Date().toISOString(),
          history: [
            ...d.history.slice(0, -1),
            { label: 'Hari ini', weight_kg: 1.5, height_cm: 3.0, capacity_percent: 4.0 }
          ]
        };
      })
    );
    setLastUpdated(new Date());
  }, []);

  const resetAllSimulation = useCallback(() => {
    setDevices(createInitialDevices());
    setLastUpdated(new Date());
  }, []);

  const penampunganBays = useMemo(
    () => devices.filter((d) => d.source_type === 'tempat_penampungan'),
    [devices]
  );

  const wargaPoints = useMemo(
    () => devices.filter((d) => d.source_type === 'lingkungan_warga'),
    [devices]
  );

  const selectedBay = useMemo(
    () => penampunganBays.find((b) => b.bay_number === selectedBayNumber) ?? penampunganBays[0],
    [penampunganBays, selectedBayNumber]
  );

  const value = useMemo<TelemetryContextValue>(
    () => ({
      devices,
      penampunganBays,
      wargaPoints,
      selectedBayNumber,
      selectedBay,
      isRunning,
      lastUpdated,
      selectBay,
      toggleRunning,
      triggerScenario,
      toggleActuator,
      simulateWasteDeposit,
      emptyDevice,
      resetAllSimulation
    }),
    [
      devices,
      penampunganBays,
      wargaPoints,
      selectedBayNumber,
      selectedBay,
      isRunning,
      lastUpdated,
      selectBay,
      toggleRunning,
      triggerScenario,
      toggleActuator,
      simulateWasteDeposit,
      emptyDevice,
      resetAllSimulation
    ]
  );

  return <TelemetryContext.Provider value={value}>{children}</TelemetryContext.Provider>;
};

export function useTelemetry(): TelemetryContextValue {
  const ctx = useContext(TelemetryContext);
  if (!ctx) throw new Error('useTelemetry must be used within TelemetryProvider');
  return ctx;
}
