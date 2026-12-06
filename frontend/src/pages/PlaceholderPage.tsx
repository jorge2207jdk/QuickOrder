import { useLocation } from "react-router-dom";

const pageNames: Record<string, string> = {
  "/pedidos": "Pedidos",
  "/productos": "Productos",
  "/inventario": "Inventario",
  "/clientes": "Clientes",
  "/analitica": "Analítica y ganancias",
};

export default function PlaceholderPage() {
  const location = useLocation();
  const title = pageNames[location.pathname] ?? "Sección";
  return <section className="panel placeholder-page"><span className="placeholder-icon">◈</span><p className="eyebrow">MÓDULO EN PREPARACIÓN</p><h1>{title}</h1><p className="muted">Esta sección forma parte del plan de QuickOrder. Su funcionalidad se desarrollará en las próximas etapas.</p><a className="text-link" href="/">Volver al resumen →</a></section>;
}