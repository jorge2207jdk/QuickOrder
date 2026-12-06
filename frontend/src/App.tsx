import { Navigate, Route, Routes } from "react-router-dom";
import AdminLayout from "./layouts/AdminLayout";
import DashboardPage from "./pages/DashboardPage";
import PlaceholderPage from "./pages/PlaceholderPage";

export default function App() {
  return (
    <Routes>
      <Route element={<AdminLayout />}>
        <Route path="/" element={<DashboardPage />} />
        <Route path="/pedidos" element={<PlaceholderPage />} />
        <Route path="/productos" element={<PlaceholderPage />} />
        <Route path="/inventario" element={<PlaceholderPage />} />
        <Route path="/clientes" element={<PlaceholderPage />} />
        <Route path="/analitica" element={<PlaceholderPage />} />
        <Route path="*" element={<Navigate to="/" replace />} />
      </Route>
    </Routes>
  );
}