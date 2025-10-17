<%@ page contentType="text/html;charset=UTF-8" language="java" %>
<!DOCTYPE html>
<html>
<head>
  <title>Login | Leave Management</title>
  <link rel="stylesheet" href="css/style.css">
</head>
<body>
  <div class="container">
    <h2>Work Sync <br> Login</h2>
    <form action="./login" method="post" onsubmit="return validateLoginForm()">
      <label><input type="radio" name="role" value="ADMIN" checked> Admin</label>
      <label><input type="radio" name="role" value="EMPLOYEE"> Employee</label><br><br>

      <input type="text" id="loginUsername" name="username" placeholder="Username" required><br>
      <input type="password" id="loginPassword" name="password" placeholder="Password" required><br>
      <button type="submit">Login</button>
    </form>
    <p>New user? <a href="register.jsp">Register here</a></p>

    <%
      String err = (String) session.getAttribute("error");
      String succ = (String) session.getAttribute("success");
      if (err != null) {
    %>
      <script> alert("<%= err.replace("\"","\\\"") %>"); </script>
    <%
        session.removeAttribute("error");
      } else if (succ != null) {
    %>
      <script> alert("<%= succ.replace("\"","\\\"") %>"); </script>
    <%
        session.removeAttribute("success");
      }
    %>

  </div>
  <script src="js/app.js"></script>
</body>
</html>
