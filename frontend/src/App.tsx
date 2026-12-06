import { Navigate, Route, Routes } from "react-router-dom";
import AdminLayout from "./layouts/AdminLayout";
import DashboardPage from "./pages/DashboardPage";
import PlaceholderPage from "./pages/PlaceholderPage";
import ProductsPage from "./pages/ProductsPage";
import StorefrontPage from "./pages/StorefrontPage";

export default function App() {
  return (
    <Routes>
      <Route path="/tienda-demo" element={<StorefrontPage />} />
      <Route element={<AdminLayout />}>
        <Route path="/" element={<DashboardPage />} />
        <Route path="/pedidos" element={<PlaceholderPage />} />
        <Route path="/productos" element={<ProductsPage />} />
        <Route path="/inventario" element={<PlaceholderPage />} />
        <Route path="/clientes" element={<PlaceholderPage />} />
        <Route path="/analitica" element={<PlaceholderPage />} />
        <Route path="*" element={<Navigate to="/" replace />} />
      </Route>
    </Routes>
  );
}
