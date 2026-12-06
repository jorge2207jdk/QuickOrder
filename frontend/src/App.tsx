function App() {
  return (
    <main className="welcome">
      <section className="welcome__card">
        <span className="welcome__eyebrow">PLATAFORMA PARA RESTAURANTES</span>
        <div className="welcome__brand">
          <span className="welcome__logo" aria-hidden="true">Q</span>
          <h1>QuickOrder</h1>
        </div>
        <h2>Tu restaurante, mejor organizado.</h2>
        <p>
          Estamos preparando una plataforma sencilla para administrar tu
          negocio y recibir pedidos en línea.
        </p>
        <span className="welcome__status">
          <span className="welcome__dot" />
          Proyecto en construcción
        </span>
      </section>
    </main>
  );
}

export default App;