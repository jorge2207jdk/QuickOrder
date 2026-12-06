const metrics = [
  { label: "Ventas de hoy", value: "$ 248.50", change: "+12.8%", icon: "$" },
  { label: "Pedidos recibidos", value: "32", change: "+8.2%", icon: "↗" },
  { label: "Ticket promedio", value: "$ 18.40", change: "+4.6%", icon: "◉" },
  { label: "Por preparar", value: "6", change: "Requieren atención", icon: "◷" },
];

const recentOrders = [
  { id: "#QO-1048", customer: "María Rodríguez", detail: "2 productos · Entrega", total: "$ 24.00", status: "En preparación", tone: "preparing" },
  { id: "#QO-1047", customer: "Carlos Pérez", detail: "1 producto · Recogida", total: "$ 12.50", status: "Pendiente", tone: "pending" },
  { id: "#QO-1046", customer: "Ana Martínez", detail: "3 productos · Entrega", total: "$ 36.80", status: "En camino", tone: "delivery" },
];

export default function DashboardPage() {
  return (
    <div className="dashboard">
      <div className="page-heading">
        <div><p className="eyebrow">DOMINGO, 6 DE DICIEMBRE</p><h1>Buenos días 👋</h1><p className="muted">Aquí tienes el resumen de tu restaurante.</p></div>
        <button className="primary-button" type="button">＋ Crear pedido</button>
      </div>
      <section className="metric-grid" aria-label="Indicadores principales">
        {metrics.map((metric) => <article className="metric-card" key={metric.label}>
          <div className="metric-top"><span>{metric.label}</span><span className="metric-icon">{metric.icon}</span></div>
          <strong className="metric-value">{metric.value}</strong>
          <span className={metric.label === "Por preparar" ? "metric-note neutral" : "metric-note"}>{metric.change}</span>
        </article>)}
      </section>
      <section className="content-grid">
        <article className="panel orders-panel">
          <div className="panel-heading"><div><h2>Pedidos recientes</h2><p className="muted">Actividad de tu restaurante</p></div><a href="/pedidos">Ver todos →</a></div>
          <div className="orders-list">{recentOrders.map((order) => <div className="order-row" key={order.id}>
            <div className="order-symbol">▤</div><div className="order-info"><strong>{order.id}</strong><span>{order.customer} · {order.detail}</span></div>
            <div className="order-total"><strong>{order.total}</strong><span className={`status-pill ${order.tone}`}>{order.status}</span></div>
          </div>)}</div>
        </article>
        <article className="panel quick-panel"><h2>Accesos rápidos</h2><p className="muted">Gestiona las tareas habituales.</p>
          <a href="/productos" className="quick-link"><span>＋</span><div><strong>Añadir producto</strong><small>Actualiza tu catálogo</small></div><b>→</b></a>
          <a href="/inventario" className="quick-link"><span>▧</span><div><strong>Revisar inventario</strong><small>Consulta existencias</small></div><b>→</b></a>
          <a href="/analitica" className="quick-link"><span>⌁</span><div><strong>Ver ganancias</strong><small>Revisa tus resultados</small></div><b>→</b></a>
        </article>
      </section>
      <p className="demo-notice">Datos ilustrativos para el diseño inicial. Todavía no están conectados a una base de datos.</p>
    </div>
  );
}