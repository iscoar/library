<html>
<head>
  <title>Gestión de Usuarios</title>
  <style>
    #msg { text-align:center; margin:10px; font-weight:bold; }
    .success { color: green; }
    .error { color: red; }
  </style>
  <link
    rel="stylesheet"
    href="https://cdn.jsdelivr.net/npm/@picocss/pico@2/css/pico.min.css"
    >
</head>
<body>
  <h1>Usuarios</h1>
  <div id="msg"></div>
  <button onclick="addRow()">➕ Nuevo Usuario</button>
  <table id="usersTable">
    <thead>
      <tr>
        <th>ID</th><th>Nombre</th><th>Email</th><th>Acciones</th>
      </tr>
    </thead>
    <tbody></tbody>
  </table>

<script>
const apiBase = "/rest/library/users";

// Mostrar mensajes
function showMsg(text, type="success") {
  const msg = document.getElementById("msg");
  msg.className = type;
  msg.innerText = text;
  setTimeout(() => msg.innerText = "", 3000);
}

// Validar email
function isValidEmail(email) {
  return /^[^\s@]+@[^\s@]+\.[^\s@]+$/.test(email);
}

// Cargar usuarios
function loadUsers() {
  fetch(apiBase)
    .then(res => res.json())
    .then(data => {
      const tbody = document.querySelector("#usersTable tbody");
      tbody.innerHTML = "";
      data.forEach(u => {
        tbody.innerHTML += `
          <tr data-id="${u.id}">
            <td>${u.id}</td>
            <td contenteditable="true">${u.name}</td>
            <td contenteditable="true">${u.email}</td>
            <td>
              <button onclick="updateUser(${u.id}, this)">💾 Guardar</button>
              <button onclick="deleteUser(${u.id})">🗑️ Eliminar</button>
            </td>
          </tr>`;
      });
    });
}

// Crear nuevo usuario (fila vacía)
function addRow() {
  const tbody = document.querySelector("#usersTable tbody");
  tbody.innerHTML += `
    <tr>
      <td>Nuevo</td>
      <td contenteditable="true"></td>
      <td contenteditable="true"></td>
      <td>
        <button onclick="createUser(this)">✅ Crear</button>
      </td>
    </tr>`;
}

// Crear usuario
function createUser(btn) {
  const row = btn.closest("tr");
  const name = row.cells[1].innerText.trim();
  const email = row.cells[2].innerText.trim();

  if (!name) return showMsg("El nombre es obligatorio", "error");
  if (!isValidEmail(email)) return showMsg("Email inválido", "error");

  const data = {name, email};
  fetch(apiBase, {
    method: "POST",
    headers: {"Content-Type":"application/json"},
    body: JSON.stringify(data)
  })
  .then(res => {
    if(res.ok) {
      showMsg("Usuario creado correctamente");
      loadUsers();
    } else {
      showMsg("Error al crear usuario", "error");
    }
  });
}

// Actualizar usuario
function updateUser(id, btn) {
  const row = btn.closest("tr");
  const name = row.cells[1].innerText.trim();
  const email = row.cells[2].innerText.trim();

  if (!name) return showMsg("El nombre es obligatorio", "error");
  if (!isValidEmail(email)) return showMsg("Email inválido", "error");

  const data = {name, email};
  fetch(`${apiBase}/${id}`, {
    method: "PUT",
    headers: {"Content-Type":"application/json"},
    body: JSON.stringify(data)
  })
  .then(res => {
    if(res.ok) {
      showMsg("Usuario actualizado correctamente");
      loadUsers();
    } else {
      showMsg("Error al actualizar usuario", "error");
    }
  });
}

// Eliminar usuario
function deleteUser(id) {
  if (!confirm("¿Seguro que deseas eliminar este usuario?")) return;
  fetch(`${apiBase}/${id}`, {method:"DELETE"})
    .then(res => {
      if(res.ok) {
        showMsg("Usuario eliminado correctamente");
        loadUsers();
      } else {
        showMsg("Error al eliminar usuario", "error");
      }
    });
}

// Inicializar
loadUsers();
</script>
</body>
</html>