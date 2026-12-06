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

const sampleProducts: Product[] = [
  { id: 1, name: "Hamburguesa de la casa", category: "Hamburguesas", price: 12.5, description: "Carne, queso, vegetales y salsa especial.", available: true },
  { id: 2, name: "Pizza artesanal", category: "Pizzas", price: 15, description: "Tomate, mozzarella y albahaca fresca.", available: true },
  { id: 3, name: "Ensalada fresca", category: "Ensaladas", price: 9.8, description: "Vegetales de temporada.", available: false },
];

const sampleCategories = ["Hamburguesas", "Pizzas", "Ensaladas", "Bebidas"];

export default function ProductsPage() {
  const [products, setProducts] = useState(sampleProducts);
  const [categories, setCategories] = useState(sampleCategories);
  const [activeCategory, setActiveCategory] = useState("Todas");
  const [search, setSearch] = useState("");
  const [showProductForm, setShowProductForm] = useState(false);
  const [editingProductId, setEditingProductId] = useState<number | null>(null);
  const [name, setName] = useState("");
  const [category, setCategory] = useState(sampleCategories[0]);
  const [price, setPrice] = useState("");
  const [description, setDescription] = useState("");
  const [formError, setFormError] = useState("");
  const [newCategory, setNewCategory] = useState("");
  const [categoryError, setCategoryError] = useState("");
  const [editingCategory, setEditingCategory] = useState<string | null>(null);
  const [renamedCategory, setRenamedCategory] = useState("");

  const visibleProducts = useMemo(() => products.filter((product) => {
    const matchesCategory = activeCategory === "Todas" || product.category === activeCategory;
    const matchesSearch = product.name.toLocaleLowerCase().includes(search.toLocaleLowerCase());
    return matchesCategory && matchesSearch;
  }), [products, activeCategory, search]);

  function resetProductForm() {
    setName("");
    setCategory(categories[0] ?? "");
    setPrice("");
    setDescription("");
    setFormError("");
    setEditingProductId(null);
    setShowProductForm(false);
  }

  function startNewProduct() {
    setEditingProductId(null);
    setName("");
    setCategory(categories[0] ?? "");
    setPrice("");
    setDescription("");
    setFormError("");
    setShowProductForm(true);
  }

  function startEditingProduct(product: Product) {
    setEditingProductId(product.id);
    setName(product.name);
    setCategory(product.category);
    setPrice(String(product.price));
    setDescription(product.description);
    setFormError("");
    setShowProductForm(true);
  }

  function saveProduct(event: FormEvent<HTMLFormElement>) {
    event.preventDefault();
    const numericPrice = Number(price);
    if (!name.trim() || !category || !Number.isFinite(numericPrice) || numericPrice <= 0) {
      setFormError("Completa el nombre, la categoría y un precio mayor que cero.");
      return;
    }
    if (editingProductId !== null) {
      setProducts((current) => current.map((product) => product.id === editingProductId
        ? { ...product, name: name.trim(), category, price: numericPrice, description: description.trim() }
        : product));
    } else {
      setProducts((current) => [...current, {
        id: Date.now(), name: name.trim(), category, price: numericPrice,
        description: description.trim(), available: true,
      }]);
    }
    resetProductForm();
    setActiveCategory("Todas");
  }

  function deleteProduct(product: Product) {
    if (!window.confirm(`¿Seguro que deseas eliminar "${product.name}" del catálogo?`)) return;
    setProducts((current) => current.filter((item) => item.id !== product.id));
  }

  function toggleAvailability(id: number) {
    setProducts((current) => current.map((product) => product.id === id
      ? { ...product, available: !product.available }
      : product));
  }

  function createCategory(event: FormEvent<HTMLFormElement>) {
    event.preventDefault();
    const cleaned = newCategory.trim();
    if (!cleaned) {
      setCategoryError("Escribe un nombre para la categoría.");
      return;
    }
    if (categories.some((item) => item.toLocaleLowerCase() === cleaned.toLocaleLowerCase())) {
      setCategoryError("Ya existe una categoría con ese nombre.");
      return;
    }
    setCategories((current) => [...current, cleaned]);
    setCategory(cleaned);
    setNewCategory("");
    setCategoryError("");
  }

  function beginCategoryRename(item: string) {
    setEditingCategory(item);
    setRenamedCategory(item);
    setCategoryError("");
  }

  function saveCategoryRename(event: FormEvent<HTMLFormElement>) {
    event.preventDefault();
    if (!editingCategory) return;
    const cleaned = renamedCategory.trim();
    if (!cleaned) {
      setCategoryError("El nombre no puede quedar vacío.");
      return;
    }
    if (categories.some((item) => item !== editingCategory && item.toLocaleLowerCase() === cleaned.toLocaleLowerCase())) {
      setCategoryError("Ya existe una categoría con ese nombre.");
      return;
    }
    setCategories((current) => current.map((item) => item === editingCategory ? cleaned : item));
    setProducts((current) => current.map((product) => product.category === editingCategory ? { ...product, category: cleaned } : product));
    if (activeCategory === editingCategory) setActiveCategory(cleaned);
    if (category === editingCategory) setCategory(cleaned);
    setEditingCategory(null);
    setCategoryError("");
  }

  function deleteCategory(item: string) {
    const assignedCount = products.filter((product) => product.category === item).length;
    if (assignedCount > 0) {
      setCategoryError(`No puedes eliminar "${item}" porque tiene ${assignedCount} producto(s). Cambia esos productos a otra categoría primero.`);
      return;
    }
    if (!window.confirm(`¿Eliminar la categoría "${item}"?`)) return;
    setCategories((current) => current.filter((value) => value !== item));
    if (activeCategory === item) setActiveCategory("Todas");
    if (category === item) setCategory(categories.find((value) => value !== item) ?? "");
    setCategoryError("");
  }

  return (
    <div className="products-page">
      <PageHeader
        eyebrow="CATÁLOGO DEL RESTAURANTE"
        title="Productos"
        description="Administra los platos, bebidas y categorías de tu tienda."
        action={<Button onClick={showProductForm ? resetProductForm : startNewProduct}>{showProductForm ? "Cancelar" : "＋ Nuevo producto"}</Button>}
      />

      {showProductForm && (
        <Card className="product-form-card">
          <div className="panel-heading"><div><h2>{editingProductId === null ? "Crear producto" : "Editar producto"}</h2><p className="muted">Completa los datos que verán tus clientes en la tienda.</p></div></div>
          <form className="product-form" onSubmit={saveProduct}>
            <label>Nombre del producto<input value={name} onChange={(event) => setName(event.target.value)} placeholder="Ej. Hamburguesa clásica" required /></label>
            <label>Categoría<select value={category} onChange={(event) => setCategory(event.target.value)} required>{categories.map((item) => <option key={item} value={item}>{item}</option>)}</select></label>
            <label>Precio<input type="number" min="0.01" step="0.01" value={price} onChange={(event) => setPrice(event.target.value)} placeholder="0.00" required /></label>
            <label className="product-description-field">Descripción<textarea value={description} onChange={(event) => setDescription(event.target.value)} placeholder="Describe brevemente el producto." rows={3} /></label>
            {formError && <p className="form-error" role="alert">{formError}</p>}
            <div className="product-form-actions"><Button type="submit">{editingProductId === null ? "Guardar producto" : "Guardar cambios"}</Button><Button type="button" variant="ghost" onClick={resetProductForm}>Cancelar</Button></div>
          </form>
        </Card>
      )}

      <Card className="category-manager">
        <div className="panel-heading"><div><h2>Categorías del menú</h2><p className="muted">Crea, cambia el nombre o elimina categorías vacías.</p></div><Badge tone="info">{categories.length} categorías</Badge></div>
        <form className="new-category-form" onSubmit={createCategory}>
          <input aria-label="Nombre de nueva categoría" value={newCategory} onChange={(event) => { setNewCategory(event.target.value); setCategoryError(""); }} placeholder="Ej. Postres" />
          <Button type="submit" variant="secondary">＋ Añadir categoría</Button>
        </form>
        {categoryError && <p className="form-error category-error" role="alert">{categoryError}</p>}
        <div className="category-management-list">
          {categories.map((item) => editingCategory === item ? (
            <form className="category-management-row" key={item} onSubmit={saveCategoryRename}>
              <input aria-label="Nuevo nombre de categoría" value={renamedCategory} onChange={(event) => setRenamedCategory(event.target.value)} autoFocus />
              <Button size="sm" type="submit">Guardar</Button>
              <Button size="sm" type="button" variant="ghost" onClick={() => { setEditingCategory(null); setCategoryError(""); }}>Cancelar</Button>
            </form>
          ) : (
            <div className="category-management-row" key={item}>
              <span>{item}</span><small>{products.filter((product) => product.category === item).length} productos</small>
              <Button size="sm" variant="secondary" onClick={() => beginCategoryRename(item)}>Renombrar</Button>
              <Button size="sm" variant="danger" onClick={() => deleteCategory(item)}>Eliminar</Button>
            </div>
          ))}
        </div>
      </Card>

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
            <div className="product-card-bottom"><strong>{product.price.toFixed(2)}</strong><div className="product-actions"><Button size="sm" variant="secondary" onClick={() => startEditingProduct(product)}>Editar</Button><Button size="sm" variant="danger" onClick={() => deleteProduct(product)}>Eliminar</Button><Button size="sm" variant="ghost" onClick={() => toggleAvailability(product.id)}>{product.available ? "Desactivar" : "Activar"}</Button></div></div>
          </Card>)}
        </div>
      ) : (
        <Card padding="none"><EmptyState title="No encontramos productos" description="Prueba otra búsqueda o selecciona una categoría diferente." action={<Button variant="secondary" onClick={() => { setSearch(""); setActiveCategory("Todas"); }}>Limpiar filtros</Button>} /></Card>
      )}
      <p className="demo-notice">Modo demostración: los cambios son temporales y se pierden al recargar. La conexión con Supabase se realizará cuando terminemos el diseño de datos y la seguridad por restaurante.</p>
    </div>
  );
}
