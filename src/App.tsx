import React, { Suspense, lazy } from 'react';
import { BrowserRouter, Route, Routes } from 'react-router-dom';
import { TelemetryProvider } from './services/telemetryContext';
import { Navbar } from './components/layout/Navbar';
import { DashboardPage } from './pages/DashboardPage';
import { UnitsPlaceholderPage } from './pages/PlaceholderRoutePage';

// Code-split the Three.js 3D homepage so /dashboard loads with ZERO WebGL bundle!
const HomePage = lazy(() =>
  import('./pages/HomePage').then((mod) => ({ default: mod.HomePage }))
);

const PageFallback: React.FC = () => (
  <div className="architectural-canvas flex min-h-screen items-center justify-center pt-20">
    <div className="rounded-2xl border border-white/80 bg-white/80 px-5 py-3 font-mono text-xs text-ink-muted shadow-sm backdrop-blur-md">
      Memuat tampilan 3D arsitektural...
    </div>
  </div>
);

export const App: React.FC = () => {
  return (
    <TelemetryProvider>
      <BrowserRouter>
        <Navbar />
        <Routes>
          <Route
            path="/"
            element={
              <Suspense fallback={<PageFallback />}>
                <HomePage />
              </Suspense>
            }
          />
          <Route path="/unit" element={<UnitsPlaceholderPage />} />
          <Route path="/dashboard" element={<DashboardPage />} />
        </Routes>
      </BrowserRouter>
    </TelemetryProvider>
  );
};

export default App;
