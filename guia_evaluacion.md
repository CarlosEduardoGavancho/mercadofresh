UNIVERSIDAD ANDINA DEL CUSCO
SIS048 – Desarrollo de Software II | Ciclo VII | 2026-I
EVALUACIÓN PRÁCTICA — UNIDAD II
Depuración de código · Clean Architecture · Drift · Riverpod | 60 minutos
Asignatura SIS048 – Desarrollo de Software II
Docentes Mg. Luis Álvaro Monzón Condori | mg. Yover Collantes Valer
Unidad II Arquitectura Limpia · Persistencia Local (Drift) · Estado Global (Riverpod)
Modalidad Individual · Sin internet · Materiales: solo el código base provisto
Duración 60 minutos exactos
Entregable Código fuente .zip + Informe en plantilla provista + Captura de flutter test
Puntaje Tema A (BiblioTrack): 20 pts | Tema B (MercadoFresh): 20 pts
⚠️ INSTRUCCIONES IMPORTANTES
Cada grupo recibe UN solo tema: Grupo A → BiblioTrack | Grupo B → MercadoFresh
Prohibida la comunicación entre estudiantes y el uso de herramientas de IA.
El proyecto DEBE compilar al momento de la entrega. Un proyecto sin compilar = 0 pts.
Entregar ZIP nombrado: ApellidoNombre_TemaA_SIS048.zip (o TemaB según corresponda)
Incluir el informe en la plantilla provista con capturas de pantalla y explicaciones.
1. Contexto Pedagógico
Ambas evaluaciones aplican los mismos aprendizajes de la Unidad II en proyectos distintos para evitar
copia entre grupos. El estudiante demuestra comprensión al:
Identificar y corregir errores reales en un proyecto Flutter existente.
Implementar reglas de negocio en la capa Domain (sin importaciones de Data ni Flutter).
Completar repositorios con validaciones, manejo de Which<Failure,T> y Write-Through.
Conectar proveedores de Riverpod: streams reactivos, proveedores derivados y AsyncNotifier.
Elaborar diagramas de Casos de Uso y de Clases del proyecto asignado.
Ejecutar y pasar los tests unitarios provistos (Drift in-memory + Riverpod).
Tema Proyecto Dominio
Color
identidad
A
(Grupo
A)
BiblioTrack 📚
Gestión de préstamos de libros de una biblioteca
personal
Azul
#2C4A7C
B
(Grupo
B)
MercadoFresh 🌱 Inventario y ventas de un puesto de mercado local
Verde
#1B5E
2. Diagramas Requeridos
El estudiante debe elaborar los diagramas usando el código base provisto como fuente de análisis y
presentarlos en el informe de entrega. Los diagramas pueden dibujarse a mano o en herramienta digital.
(draw.io, PlantUML, Lucidchart).
2.1 Diagrama de Casos de Uso
Representa las funcionalidades visibles del sistema desde la perspectiva del usuario.
Tema A — BiblioTrack Tema B — MercadoFresh
Actor principal: Lector (usuario de la app) Actor principal: Vendedor (usuario de la app)
CU01: Ver lista de libros (filtrar por género) CU01: Ver inventario (filtrar por categoría)
CU02: Agregar libro al catálogo CU02: Agregar producto al inventario
CU03: Eliminar libro CU03: Eliminar producto
CU04: Registrador préstamo de un libro CU04: Registrador venta de producto
CU05: Devolver libro prestado CU05: Ver historial de ventas
CU06: Ver préstamos activos CU06: Ver ingreso total
2.2 Diagrama de Clases
Representa la estructura del código: clases, atributos, métodos y relaciones entre capas.
Elementos requeridos Tema A Elementos requeridos Tema B
BookEntity, LoanEntity (atributos + métodos reglas) ProductEntity, SaleEntity (atributos + métodos)
BookRepository, LoanRepository (interfaces) ProductRepository, SaleRepository (interfaces)
BookRepositoryImpl, LoanRepositoryImpl (impls) ProductRepositoryImpl, SaleRepositoryImpl
BooksController, LoansController (Riverpod), ProductsController, SalesController
Base de datos de la aplicación, BooksDao, LoansDao (Drift) Base de datos de la aplicación, ProductsDao, SalesDao
Relaciones: implementa, usa, depende de Relaciones: implementa, usa, depende de
💡 Pista para los diagramas
El diagrama de clases NO necesita ser exhaustivo. Lo importante es mostrar las 3 capas (Domain /
Data / Presentation) y las flechas de dependencia que respetan la Regla de Dependencia de Clean
Arquitectura: las capas externas dependen de las internas, nunca al revés.
UNIVERSIDAD ANDINA DEL CUSCO
SIS048 – Desarrollo de Software II | Ciclo VII | 2026-I
TEMA A — BiblioTrack 📚
Gestión de Préstamos de Libros | Solo para Grupo A
3. Descripción del Proyecto BiblioTrack
BiblioTrack es una aplicación de biblioteca personal que permite catalogar libros y gestionar préstamos a otras
personas. La aplicación almacena todo localmente con Drift y usa Riverpod para el estado reactivo.
Funcionalidad Tecnología usada Capa
Catálogo de libros con filtro
por género Drift Stream + selectedGenreProvider^ Datos / Presentación^
Agregar / Eliminar libros BooksDao + BookRepositoryImpl Data
Registrar préstamo a una
persona LoansDao + LoanRepositoryImpl^ Datos^
Devolver libro prestado LoansDao.returnLoan() + setAvailability() Datos
Indicador de libro vencido
(isOverdue) LoanEntity regla de negocio^ Dominio^
Badge de libros disponibles disponiblesCountProvider derivado Presentación
4. Paso a Paso — Tema A
PASO 1 — Corregir errores en app_database.dart (0:05–0:20)
El archivo app_database.dart contiene 7 errores intencionales marcados con // ❌ ERROR N. Encuéntralos
y corrígelos en orden.
Error Ubicación Descripción del
error
Corrección esperada
ERROR
1
Tabla Books · columna
disponible
BoolColumn con
withDefault pero
falta ()() al final
Agregar ()() para cerrar la definición de columna
ERROR
2
Tabla Loans · columna
ID del libro
FK sin
references(Books)() Agregar .references(Books)() después del tipo^
ERROR
3 BooksDao.getByGenre()^
Filtra por name en
lugar de category
Cambiar p.name.equals(genre) por
p.categoría.igual(género)
ERROR
4
BooksDao.actualizarLibro()
No aplica ningún
cambio — siempre
retorno falso
Usar (update(books)..where(...)).write(data) y
retornar verdadero
ERROR
5
BooksDao.deleteBook()
Lanza
UnimplementedError
— no está
implementar
Implementar:
(eliminar(libros)..donde((b)=>b.id.igual a(id))).ir()
ERROR
6
LoansDao.getLoansByBook() Filtrar por estado en
lugar de por bookId
Cambiar l.status.equals(...) por
l.bookId.equals(bookId)
ERROR
7 LoansDao.returnLoan()^
Solo cambia status,
no guarda
fecha de retorno
Agregar returnDate:
Valor(FechaHora.ahora().milisegundosDesdeÉpoca)
PASO 2 — Implementar reglas de negocio en entidades (0:20–0:30)
El archivo book_entity.dart tiene 5 métodos marcados con // TODO A..E. Implementarlos. Regla: NO
No importa nada de Drift, Flutter ni de la capa Data.
TODO Método Lógica esperada
Un BookEntity.isClassic verdadero si (DateTime.now().year - year) > 50
B BookEntity.statusLabel "Disponible" si available==true, "Prestado" si false
C BookEntity.yearLabel Retornar "Año: $year"
D LoanEntity.isOverdue
true si status=="active" && dueDate != null &&
dueDate!.isBefore(DateTime.now())
E LoanEntity.isReturned verdadero si fecha de retorno! = nulo
PASO 3 — Completar repositorios (0:30–0:45)
Implementar los TODO F..I en book_repository_impl.dart. Cada uno usa el patrón Which<Failure, T> de
dardos.
TODO Método Puntos clave
F BookRepositoryImpl.addBook()
Validar title y author no vacíos → Left(ValidationFailure). Si
ok: insertar + retornar Right(BookModel.fromDrift(...))
G BookRepositoryImpl.updateBook()
Llamar _booksDao.updateBook() con BooksCompanion.
Campos nulo → Valor.ausente(). Devolver derecha(nulo).
H LoanRepositoryImpl.createLoan()
Validar borrower. Insertar préstamo. setAvailability(bookId,
falso). Derecho de devolución (préstamo).
I LoanRepositoryImpl.returnBook()
Llamar returnLoan(loanId). Llamar setAvailability(bookId,
verdadero). Retornar Derecha(nulo).
PASO 4 — Conectar Riverpod (0:45–0:55)
Completar los TODO J..S en books_controller.dart y en books_page.dart.
TODO Dónde Qué implementar
J proveedor de libros filtrados
Observar booksStreamProvider + selectedGenreProvider. Si
género!=null filtrar lista.where((b)=>b.género==género).toList()
K proveedor de recuento disponible
Provider<int>:
ref.watch(availableBooksProvider).valueOrNull?.length ?? 0
L BooksController.addBook()
Llamar sl<BookRepository>().addBook(...). Right → rebuild; Left
→ lanzar excepción
M BooksController.deleteBook() Llamar sl().deleteBook(id). Maneja Derecha/Izquierda.
N LoansController.createLoan() Llamar sl().createPréstamo(...). Manejar resultado.
O LoansController.returnBook()
Llamar sl<LoanRepository>().returnBook(loanId, bookId). Manejar
resultado.
P injection_container.dart Registrador LoanRepository →
Implementación del repositorio de préstamos (sl)(), sl())
Q BooksPage —^
proveedor de libros filtrados
Cambiar ref.watch(booksStreamProvider) por
ref.watch(proveedorDeLibrosFiltrados)
R BooksPage —^
proveedor de recuento disponible
Mostrar "N disponibles" en el subtítulo de AppBar
Página de préstamos S —^ Devolver
botón
Llamar loansControllerProvider.notifier.returnBook(loan.id,
préstamo.bookId)
PASO 5 — Ejecutar los tests (0:55–1:00)
Los tests están COMPLETOS en test/bibliotrack_test.dart. El estudiante NO los modifica.
Para ejecutarlos:
1. Abrir una terminal en la raíz del proyecto bibliotrack/
2. Ejecutar: prueba de aleteo test/bibliotrack_test.dart -v
3. Esperar el resultado. Deben aparecer 18 pruebas con ✓ (check verde).
4. Si alguna prueba falla, el mensaje indica qué método es incorrecto.
5. Tomar una captura de pantalla de la terminal mostrando todas las pruebas en verde.
6. Incluir esa captura en la sección 4 del informe de entrega.
Grupos de pruebas y qué verifican:
Grupo 1 (5 pruebas): BookEntity — isClassic, statusLabel, yearLabel
Grupo 2 (4 pruebas): LoanEntity - isOverdue, isReturned
Grupo 3 (5 pruebas): BooksDao — INSERTAR, ACTUALIZAR, ELIMINAR, establecerDisponibilidad, observarDisponibilidad
Grupo 4 (2 pruebas): LoansDao — INSERT préstamo, returnLoan con returnDate
Grupo 5 (3 pruebas): selectedGenreProvider — valor inicial, actualizar, limpiar
Tiempo Actividad Resultado esperado
0:00–0:
Leer guía, descomprimir ZIP, flutter pub get +
build_runner Proyecto compila sin errores^
0:05–0:
PASO 1 — Corregir errores en app_database.dart
(7–8 errores marcados) build_runner pasa sin advertencias^
0:20–0:
PASO 2 — Implementar reglas de negocio en las
entidades Pruebas de Dominio del Grupo 1 y 2 pasan^
0:30–0:
PASO 3 — Completar repositorios: validaciones +
CRUD de escritura directa funcional en la aplicación^
0:45–0:
PASO 4 — Conectar Riverpod: providers derivados
+ controladores Filtro y placa funcionan en UI^
0:55–1:
Ejecutar flutter test, captura de pantalla, comprimir
y entregar Todos los tests pasan ✅^
UNIVERSIDAD ANDINA DEL CUSCO
SIS048 – Desarrollo de Software II | Ciclo VII | 2026-I
TEMA B — MercadoFresh 🌱
Inventario y Ventas de Mercado Local | Solo para Grupo B
5. Descripción del Proyecto MercadoFresh
MercadoFresh es una app de puesto de mercado que permite gestionar el inventario de productos y
registrador de ventas. Cada venta descuenta el stock automáticamente. Todo se almacena localmente con Drift.
Funcionalidad Tecnología usada Capa
Inventario con filtro por
categoría Drift Stream + selectedCategoryProvider^ Datos / Presentación^
Agregar / productos Eliminar ProductsDao + ProductRepositoryImpl Data
Registrar venta (descuenta
stock) SalesDao + SaleRepositoryImpl^ Datos^
Validar stock suficiente antes
de vender SaleRepositoryImpl + StockFailure^ Datos / Dominio^
Alerta de stock bajo
(isLowStock) ProductEntity regla de negocio^ Dominio^
Total de ingresos del día totalRevenueProvider (FutureProvider) Presentación
6. Paso a Paso — Tema B
PASO 1 — Corregir errores en app_database.dart (0:05–0:20)
El archivo contiene 8 errores marcados con // ❌ ERROR N. Identifícalos y corrígelos.
Error Ubicación Descripción del
error
Corrección esperada
ERROR
R 1
Tabla Products · columna
existencias
stock es RealColumn
pero debería guardar
enteros y decimales
— en realidad
RealColumn es
correcto para
cantidades
fraccionarias (kg).
Cambiar solo si el
docente indica que
debe ser IntColumn.
Mantener RealColumn o cambiar a IntColumn
según instrucción del docente
ERROR
R 2
Tabla Sales · columna
ID del producto
FK sin
references(Products)
()
Agregar .references(Productos)()
ERROR
R 3 ProductosDao.getByCategory()^
Filtra por p.name en
lugar de p.category
Cambiar p.name.equals(category) →
p.categoría.igual(categoría)
ERROR
R 4
ProductsDao.updateProduct() Retorna false sin
aplicar cambios
Usar (update(products)..where(...)).write(data) y
retornar verdadero
ERROR
R 5
ProductsDao.decrementStock
()
No valida si hay
stock suficiente antes
decrementar
if (product.stock < quantity) throw
Excepción de acciones(). Luego aplique la actualización.
ERROR
R 6
ProductosDao.eliminarProducto() Lanza
Error no implementado
(delete(products)..where((p)=>p.id.equals(id))).g
o()
ERROR
R 7 SalesDao.getTodaySales()^
Retorna todas las
ventas, no solo las
de hoy
Filtrar donde saleDate >= inicio del día actual en
milisegundos
ERROR
R 8
SalesDao.getTotalRevenue() Retorna 0.0 siempre
— no suma
Usar selectOnly + sales.total.sum() o iterar
todas las ventas y suma
PASO 2 — Implementar reglas de negocio en entidades (0:20–0:30)
TODO Método Lógica esperada
Un ProductEntity.isLowStock verdadero si stock <= 5.
B ProductEntity.stockLabel Concatenar "$stock $unit" → "10.0 kg"
C ProductEntity.formattedPrice Devolver "S/ ${price.toStringAsFixed(2)}"
D ProductEntity.categoryDisplay
"VERDURAS"→"🥦 VERDURAS" / "FRUTAS"→"🍎 FRUTAS" /
"CARNES"→"🥩 CARNES" / otros→"📦 $category"
E SaleEntity.isLargeSale verdadero si total > 100.
F SaleEntity.formattedTotal "S/ ${total.toStringAsFixed(2)}"
PASO 3 — Completar repositorios (0:30–0:45)
TODO Método Puntos clave
F ProductRepositoryImpl.addProduct()
Validar name no vacío, price > 0, stock >= 0. Insertar +
Derecha(ProductModel.fromDrift(...))
G ProductRepositoryImpl.updateProduct()
BooksCompanion con Value/Value.absent(). Llamar
_dao.updateProduct. Devolver derecho(nulo).
H SaleRepositoryImpl.registerSale()
1.Verificar stock. 2.total=qty*price. 3.insertSale.
4. Disminución de existencias. 5. Derecho (de venta)
N injection_container.dart
sl.registerLazySingleton<SaleRepository>(() =>
SaleRepositoryImpl(sl<SalesDao>(),
sl()))
PASO 4 — Conectar Riverpod (0:45–0:55)
TODO Dónde Qué implementar
He filtradoProductsProvider Observar productsStreamProvider +
Proveedor de categoría seleccionado. Filtrar por categoría si no es null.
J proveedor de ingresos totales
FutureProvider<double>: llamar
sl<SaleRepository>().getTotalRevenue(). Retornar
.fold((_)=>0.0, (v)=>v)
K ProductsController.addProduct() sl().addProduct(...). Manejador derecha/izquierda.
L ProductsController.deleteProduct() sl().eliminarProducto(id). Manejar
Derecha/Izquierda.
M SalesController.registerSale() sl().registerSale(...). Si StockFailure →
lanzar. Si derecha → ok.
O Página de productos —^
Proveedor de productos filtrados
Cambiar productsStreamProvider por
Proveedor de productos filtrados
P SaleDialog — botón Registrar Llamar salesControllerProvider.notifier.registerSale(...)
Página de ventas Q —^
proveedor de ingresos totales
Mostrar "Total: S/ XX.XX" en subtítulo del AppBar
PASO 5 — Ejecutar los tests (0:55–1:00)
Las pruebas están COMPLETOS en test/mercadofresh_test.dart. El estudiante NO los
modifica.
Para ejecutarlos:
7. Abrir terminal en la raíz del proyecto mercadofresh/
8. Ejecutar: prueba de aleteo test/mercadofresh_test.dart -v
9. Deben aparecer 20 pruebas con ✓ en verde.
10. Si alguna prueba falla, el nombre de la prueba indica exactamente qué método corregir.
11. Tomar captura de pantalla de la terminal con todas las pruebas en verde.
12. Pegar la captura en la sección 4 del informe de entrega.
Grupos de tests:
Grupo 1 (9 pruebas): ProductEntity — isLowStock, stockLabel, formattedPrice, categoryDisplay
Grupo 2 (3 pruebas): SaleEntity — isLargeSale, formattedTotal
Grupo 3 (5 pruebas): ProductsDao — INSERTAR, ACTUALIZAR, ELIMINAR, obtenerPorCategoría,
decremento de existencias
Grupo 4 (2 pruebas): SalesDao — INSERT venta, getTotalRevenue suma correctamente
Grupo 5 (3 pruebas): selectedCategoryProvider — valor inicial, actualizar, limpiar
Tiempo Actividad Resultado esperado
0:00–0:05 Leer guía, descomprimir ZIP, flutter pub get +
constructor de compilación
Proyecto compila sin errores
0:05–0:20 PASO 1 —^ Corregir errores en app_database.dart
(7–8 errores marcados)
build_runner pasa sin advertencias
0:20–0:30 PASO 2 —^ Implementar reglas de negocio en las
entidades Dominio
Tests del Grupo 1 y 2 pasan
0:30–0:45 PASO 3 —^ Completar repositorios: validaciones +
Escritura completa
CRUD funcional en la app
0:45–0:55 PASO 4 —^ Conectar Riverpod: proveedores derivados
+ controladores
Filtro y placa funcionan en UI
0:55–1:00 Ejecutar flutter test, captura de pantalla, comprimir
y entregar Todos los tests pasan ✅^
7. Rúbrica de Evaluación (aplica a ambos temas)
Escala: Excelente (100%) · Satisfactorio (65%) · Básico (35%) · No logrado (0%)
Criterio Pt
s
Excelente Satisfactorio Básico No logrado
Corrección de
errores en
app_database.da
rt
5
Los 7/8 errores corregidos.
build_runner sin errores.
5 – 6 errores
corregidos. Al
menos 1 DAO
funcional.
3 – 4 errores
corregidos. La
BD compila
advertencias.
Menos de 3 errores
o no compila.
Reglas de
negocio en
entidades
(Dominio)
4
Todos los TODO A..F
implementados
correctamente. Sin imports de
Datos/Flutter.
4 – 5 métodos
correctos. 1
viola Regla de
Dependencia.
2 – 3 métodos
correctos.
Menos de 2 o lanza
UnimplementedErro
r.
Repositorios:
validaciones y
Cualquiera
4
Todos los TODO F..I (A) /
F..H,N (B) correctos.
Validaciones funcionan. Either
usado correctamente.
3 de 4
repositorios.
Validaciones
parciales.
1 – 2
repositorios.
Either no
usado.
Sin implementación
o no compila.
Riverpod:
providers y
controladores
4
filteredProvider,
countProvider/revenueProvide
r, controllers con Right/Left, DI
completo.
filteredProvide
r + controllers
funcionales.
Badge/total
sin
implementar.
Solo 1– 2
providers.
Controllers
con throw sin
manejar.
Sin cambios en
providers o error de
compilación.
UI conectada y
funcional 3
App ejecuta, filtro activo,
badge/total visible, CRUD
completo en pantalla.
App ejecuta,
CRUD
funciona, filtro
insignia del pecado.
App ejecuta
pero con
funcionalidade
s parciales.
App no ejecuta o
pantallas en blanco.
Tests: flutter test
pasa
5
18/20 tests pasan (ambos
temas respectivamente).
Captura incluida en informe.
13 – 14/18 o
15 – 16/
pruebas pasan.
8 – 12/18 o 10–
14/20 pasan.
Menos del 50%
pasan o no se
ejecución.
Diagramas
(Casos de Uso +
Clases)
4
Ambos diagramas correctos,
con actores, CUs, clases de
las 3 capas y relaciones.
Ambos
presentes con
omisiones
menores (falta
1 CU o 2
clases).
Solo 1
diagrama o
diagramas
incompletos.
Sin diagramas o
incorrectos.
Informe: capturas
+ explicaciones
3
Todas las secciones
completas, capturas claras,
explicaciones técnicas
precisas.
Secciones
completas con
explicaciones
superficiales.
Solo capturas
sin texto
explicativo.
Sin informe o
plantilla vacía.
TOTAL 32 Fórmula: Nota = (pts / 32) ×
20
Criterios transversales (pueden penalizar) Penalización
Violación de la Regla de Dependencia (Domain importa Data o Flutter) −2 pts
Proyecto no compila al momento de la entrega La parte afectada = 0 pts
ZIP mal nombrado o informe en formato incorrecto −1 pt
Código idéntico al de otro estudiante del mismo grupo 0 pts en toda la
evaluación