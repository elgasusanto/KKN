import React from 'react';
import { BrowserRouter, Route, Routes } from 'react-router-dom';
import { TelemetryProvider } from './services/telemetryContext';
import { Navbar } from './components/layout/Navbar';
import { DashboardPage } from './pages/DashboardPage';
import { HomePage } from './pages/HomePage';
import { UnitsPlaceholderPage } from './pages/PlaceholderRoutePage';

export const App: React.FC = () => {
  return (
    <TelemetryProvider>
      <BrowserRouter>
        <Navbar />
        <Routes>
          <Route
            path="/"
            element={<HomePage />}
          />
          <Route path="/unit" element={<UnitsPlaceholderPage />} />
          <Route path="/dashboard" element={<DashboardPage />} />
        </Routes>
      </BrowserRouter>
    </TelemetryProvider>
  );
};

export default App;
