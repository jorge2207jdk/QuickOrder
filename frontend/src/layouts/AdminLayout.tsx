import { NavLink, Outlet } from "react-router-dom";

const navigation = [
  { to: "/", label: "Resumen", icon: "▦" },
  { to: "/pedidos", label: "Pedidos", icon: "▤" },
  { to: "/productos", label: "Productos", icon: "◈" },
  { to: "/inventario", label: "Inventario", icon: "▧" },
  { to: "/clientes", label: "Clientes", icon: "♙" },
  { to: "/analitica", label: "Analítica", icon: "⌁" },
];

export default function AdminLayout() {
  return (
    <div className="admin-shell">
      <aside className="sidebar">
        <a className="sidebar-brand" href="/" aria-label="QuickOrder inicio">
          <span className="brand-mark">Q</span>
          <span>QuickOrder</span>
        </a>
        <div className="sidebar-caption">GESTIÓN DEL RESTAURANTE</div>
        <nav className="sidebar-nav" aria-label="Navegación principal">
          {navigation.map((item) => (
            <NavLink key={item.to} to={item.to} end={item.to === "/"}>
              <span className="nav-icon" aria-hidden="true">{item.icon}</span>
              {item.label}
            </NavLink>
          ))}
        </nav>
        <div className="sidebar-bottom">
          <div className="restaurant-avatar">RC</div>
          <div><strong>Restaurante Demo</strong><small>Cuenta de prueba</small></div>
        </div>
      </aside>
      <div className="admin-main">
        <header className="topbar">
          <div><span className="topbar-label">ESPACIO DE TRABAJO</span><strong>Panel de administración</strong></div>
          <div className="topbar-right"><span className="online-dot" /> Vista de demostración</div>
        </header>
        <main className="page-content"><Outlet /></main>
      </div>
    </div>
  );
}