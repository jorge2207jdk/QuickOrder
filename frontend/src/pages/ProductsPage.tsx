import { useMemo, useState, type FormEvent } from "react";
import { Badge, Button, Card, EmptyState, PageHeader } from "../components/ui";

type Product = {
  id: number;
  name: string;
  category: string;
  price: number;
  description: string;
  available: boolean;
};

const initialProducts: Product[] = [
  { id: 1, name: "Hamburguesa de la casa", category: "Hamburguesas", price: 12.5, description: "Carne, queso, vegetales y salsa especial.", available: true },
  { id: 2, name: "Pizza artesanal", category: "Pizzas", price: 15, description: "Tomate, mozzarella y albahaca fresca.", available: true },
  { id: 3, name: "Ensalada fresca", category: "Ensaladas", price: 9.8, description: "Vegetales de temporada.", available: false },
];

const initialCategories = ["Todas", "Hamburguesas", "Pizzas", "Ensaladas", "Bebidas"];

export default function ProductsPage() {
  const [products, setProducts] = useState(initialProducts);
  const [categories, setCategories] = useState(initialCategories.slice(1));
  const [activeCategory, setActiveCategory] = useState("Todas");
  const [search, setSearch] = useState("");
  const [showForm, setShowForm] = useState(false);
  const [name, setName] = useState("");
  const [category, setCategory] = useState(initialCategories[1]);
  const [price, setPrice] = useState("");
  const [description, setDescription] = useState("");
  const [formError, setFormError] = useState("");

  const visibleProducts = useMemo(() => products.filter((product) => {
    const matchesCategory = activeCategory === "Todas" || product.category === activeCategory;
    const matchesSearch = product.name.toLocaleLowerCase().includes(search.toLocaleLowerCase());
    return matchesCategory && matchesSearch;
  }), [products, activeCategory, search]);

  function addCategory() {
    const newCategory = window.prompt("Nombre de la nueva categoría:");
    const cleaned = newCategory?.trim();
    if (cleaned && !categories.some((item) => item.toLocaleLowerCase() === cleaned.toLocaleLowerCase())) {
      setCategories((current) => [...current, cleaned]);
      setCategory(cleaned);
      setActiveCategory(cleaned);
    }
  }

  function handleSubmit(event: FormEvent<HTMLFormElement>) {
    event.preventDefault();
    const numericPrice = Number(price);
    if (!name.trim() || !category || !Number.isFinite(numericPrice) || numericPrice <= 0) {
      setFormError("Completa el nombre, la categoría y un precio mayor que cero.");
      return;
    }
    setProducts((current) => [...current, {
      id: Date.now(),
      name: name.trim(),
      category,
      price: numericPrice,
      description: description.trim(),
      available: true,
    }]);
    setName("");
    setPrice("");
    setDescription("");
    setFormError("");
    setShowForm(false);
    setActiveCategory("Todas");
  }

  function toggleAvailability(id: number) {
    setProducts((current) => current.map((product) => product.id === id
      ? { ...product, available: !product.available }
      : product));
  }

  return (
    <div className="products-page">
      <PageHeader
        eyebrow="CATÁLOGO DEL RESTAURANTE"
        title="Productos"
        description="Administra los platos, bebidas y categorías de tu tienda."
        action={<Button onClick={() => setShowForm((visible) => !visible)}>{showForm ? "Cancelar" : "＋ Nuevo producto"}</Button>}
      />

      {showForm && (
        <Card className="product-form-card">
          <div className="panel-heading"><div><h2>Crear producto</h2><p className="muted">Añade un artículo al menú de tu restaurante.</p></div></div>
          <form className="product-form" onSubmit={handleSubmit}>
            <label>Nombre del producto<input value={name} onChange={(event) => setName(event.target.value)} placeholder="Ej. Hamburguesa clásica" required /></label>
            <label>Categoría<div className="category-input-row"><select value={category} onChange={(event) => setCategory(event.target.value)}>{categories.map((item) => <option key={item} value={item}>{item}</option>)}</select><Button type="button" variant="secondary" size="sm" onClick={addCategory}>＋ Categoría</Button></div></label>
            <label>Precio<input type="number" min="0.01" step="0.01" value={price} onChange={(event) => setPrice(event.target.value)} placeholder="0.00" required /></label>
            <label className="product-description-field">Descripción<textarea value={description} onChange={(event) => setDescription(event.target.value)} placeholder="Describe brevemente el producto." rows={3} /></label>
            {formError && <p className="form-error" role="alert">{formError}</p>}
            <div className="product-form-actions"><Button type="submit">Guardar producto</Button><Button type="button" variant="ghost" onClick={() => { setShowForm(false); setFormError(""); }}>Cancelar</Button></div>
          </form>
        </Card>
      )}

      <div className="products-toolbar">
        <label className="product-search"><span aria-hidden="true">⌕</span><input value={search} onChange={(event) => setSearch(event.target.value)} placeholder="Buscar producto..." aria-label="Buscar producto" /></label>
        <span className="products-count">{products.length} productos en el catálogo</span>
      </div>

      <div className="category-tabs" aria-label="Filtrar por categoría">
        {["Todas", ...categories].map((item) => <button key={item} type="button" className={activeCategory === item ? "category-tab active" : "category-tab"} onClick={() => setActiveCategory(item)}>{item}</button>)}
      </div>

      {visibleProducts.length ? (
        <div className="products-grid">
          {visibleProducts.map((product) => <Card key={product.id} className="product-card">
            <div className="product-card-top"><span className="product-emoji" aria-hidden="true">🍽️</span><Badge tone={product.available ? "success" : "neutral"}>{product.available ? "Disponible" : "No disponible"}</Badge></div>
            <p className="product-category">{product.category}</p>
            <h2>{product.name}</h2>
            <p className="product-description">{product.description || "Sin descripción por el momento."}</p>
            <div className="product-card-bottom"><strong>{product.price.toFixed(2)}</strong><Button size="sm" variant="secondary" onClick={() => toggleAvailability(product.id)}>{product.available ? "Desactivar" : "Activar"}</Button></div>
          </Card>)}
        </div>
      ) : (
        <Card padding="none"><EmptyState title="No encontramos productos" description="Prueba otra búsqueda o selecciona una categoría diferente." action={<Button variant="secondary" onClick={() => { setSearch(""); setActiveCategory("Todas"); }}>Limpiar filtros</Button>} /></Card>
      )}
      <p className="demo-notice">Datos de demostración: los cambios se mantienen mientras esta pantalla esté abierta. Todavía no se guardan en Supabase.</p>
    </div>
  );
}
