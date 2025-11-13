<%@ page import="java.sql.*" %>
<%@ page contentType="text/html;charset=UTF-8" language="java" %>
<%
    // --- CONFIGURACIÓN DE BASE DE DATOS ---
    String url = "jdbc:postgresql://localhost:5432/crud_php"; // Ajusta tu DB
    String user = "postgres";
    String password = "l";

    Connection conn = null;
    PreparedStatement ps = null;
    ResultSet rs = null;
    ResultSet editRs = null;

    try {
        Class.forName("org.postgresql.Driver");
        conn = DriverManager.getConnection(url, user, password);

        // --- AGREGAR CLIENTE ---
        if (request.getParameter("agregar") != null) {
            String nombre = request.getParameter("nombre");
            String direccion = request.getParameter("direccion");
            String telefono = request.getParameter("telefono");

            ps = conn.prepareStatement("INSERT INTO clientes (nombre, direccion, telefono) VALUES (?, ?, ?)");
            ps.setString(1, nombre);
            ps.setString(2, direccion);
            ps.setString(3, telefono);
            ps.executeUpdate();
            response.sendRedirect("index.jsp");
        }

        // --- ELIMINAR CLIENTE ---
        if (request.getParameter("eliminar") != null) {
            int clave = Integer.parseInt(request.getParameter("eliminar"));
            ps = conn.prepareStatement("DELETE FROM clientes WHERE clave = ?");
            ps.setInt(1, clave);
            ps.executeUpdate();
            response.sendRedirect("index.jsp");
        }

        // --- EDITAR CLIENTE (MOSTRAR FORMULARIO) ---
        if (request.getParameter("editarId") != null) {
            int clave = Integer.parseInt(request.getParameter("editarId"));
            ps = conn.prepareStatement("SELECT * FROM clientes WHERE clave = ?");
            ps.setInt(1, clave);
            editRs = ps.executeQuery();
            if (editRs.next()) {
                request.setAttribute("editClave", editRs.getInt("clave"));
                request.setAttribute("editNombre", editRs.getString("nombre"));
                request.setAttribute("editDireccion", editRs.getString("direccion"));
                request.setAttribute("editTelefono", editRs.getString("telefono"));
            }
            editRs.close();
        }

        // --- ACTUALIZAR CLIENTE ---
        if (request.getParameter("editar") != null) {
            int clave = Integer.parseInt(request.getParameter("clave"));
            String nombre = request.getParameter("nombre");
            String direccion = request.getParameter("direccion");
            String telefono = request.getParameter("telefono");

            ps = conn.prepareStatement("UPDATE clientes SET nombre=?, direccion=?, telefono=? WHERE clave=?");
            ps.setString(1, nombre);
            ps.setString(2, direccion);
            ps.setString(3, telefono);
            ps.setInt(4, clave);
            ps.executeUpdate();
            response.sendRedirect("index.jsp");
        }

        // --- LISTAR CLIENTES ---
        ps = conn.prepareStatement("SELECT * FROM clientes ORDER BY clave ASC");
        rs = ps.executeQuery();

    } catch (Exception e) {
        out.println("<p style='color:red'>Error: " + e.getMessage() + "</p>");
    }
%>

<!DOCTYPE html>
<html lang="es">
<head>
    <meta charset="UTF-8">
    <title>CRUD de Clientes</title>
    <style>
        body { background: #f4f8ff; font-family: Arial, sans-serif; }
        h1 { color: #1565c0; text-align: center; margin-top: 20px; }
        table { border-collapse: collapse; width: 80%; margin: 20px auto; background: #fff; box-shadow: 0 2px 6px #1565c033; }
        th, td { border: 1px solid #1565c0; padding: 8px 12px; text-align: center; }
        th { background: #1565c0; color: #fff; }
        tr:nth-child(even) { background: #e3f2fd; }
        form { background: #fff; padding: 20px; border-radius: 8px; width: 400px; margin: 20px auto; box-shadow: 0 2px 8px #1565c033; }
        input[type="text"], input[type="tel"] { width: 90%; padding: 6px; margin: 6px 0; border: 1px solid #1565c0; border-radius: 4px; }
        input[type="submit"] { background: #1565c0; color: #fff; border: none; padding: 8px 16px; border-radius: 4px; cursor: pointer; }
        input[type="submit"]:hover { background: #0d47a1; }
        a { color: #1565c0; text-decoration: none; }
        a:hover { text-decoration: underline; }
        hr { width: 80%; margin: 20px auto; border: 1px solid #1565c0; }
    </style>
</head>
<body>
<h1>CRUD de Clientes</h1>

<!-- FORMULARIO -->
<form method="post">
    <input type="hidden" name="clave" value="<%= (request.getAttribute("editClave") != null) ? request.getAttribute("editClave") : "" %>">
    <input type="text" name="nombre" placeholder="Nombre" value="<%= (request.getAttribute("editNombre") != null) ? request.getAttribute("editNombre") : "" %>" required><br>
    <input type="text" name="direccion" placeholder="Dirección" value="<%= (request.getAttribute("editDireccion") != null) ? request.getAttribute("editDireccion") : "" %>" required><br>
    <input type="tel" name="telefono" placeholder="Teléfono" value="<%= (request.getAttribute("editTelefono") != null) ? request.getAttribute("editTelefono") : "" %>" required><br>
    <% if (request.getAttribute("editClave") != null) { %>
        <input type="submit" name="editar" value="Actualizar">
        <a href="index.jsp">Cancelar</a>
    <% } else { %>
        <input type="submit" name="agregar" value="Agregar">
    <% } %>
</form>

<hr>

<!-- TABLA DE CLIENTES -->
<table>
    <tr>
        <th>Clave</th>
        <th>Nombre</th>
        <th>Dirección</th>
        <th>Teléfono</th>
        <th>Acciones</th>
    </tr>
    <%
        while (rs != null && rs.next()) {
    %>
    <tr>
        <td><%= rs.getInt("clave") %></td>
        <td><%= rs.getString("nombre") %></td>
        <td><%= rs.getString("direccion") %></td>
        <td><%= rs.getString("telefono") %></td>
        <td>
            <a href="index.jsp?editarId=<%= rs.getInt("clave") %>">Editar</a> |
            <a href="index.jsp?eliminar=<%= rs.getInt("clave") %>" onclick="return confirm('¿Eliminar cliente?')">Eliminar</a>
        </td>
    </tr>
    <%
        }
        if (rs != null) rs.close();
        if (ps != null) ps.close();
        if (conn != null) conn.close();
    %>
</table>
</body>
</html>
