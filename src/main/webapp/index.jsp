<%@ page contentType="text/html;charset=UTF-8" language="java" %>
<!DOCTYPE html>
<html>
<head>
  <title>Login | Leave Management</title>
  <link rel="stylesheet" href="css/style.css">
  <style>
    body {
      /* ✨ Background image placeholder — insert your image below */
      background: 
        linear-gradient(rgba(255, 255, 255, 0.6), rgba(255, 255, 255, 0.6)),  /* transparent overlay */
        url("css/bg.png") no-repeat center center fixed;
      background-size: cover;
      font-family: Arial, sans-serif;
    }

    .container {
      background-color: rgba(255, 255, 255, 0.85); /* semi-transparent white box */
      padding: 30px;
      border-radius: 12px;
      box-shadow: 0 4px 20px rgba(0, 0, 0, 0.15);
      width: 320px;
      margin: 80px auto;
      text-align: center;
      backdrop-filter: blur(6px); /* nice frosted-glass effect */
    }

    h2 {
      color: #0d47a1;
      margin-bottom: 20px;
    }

    input[type="text"], input[type="password"] {
      width: 90%;
      padding: 8px;
      margin: 8px 0;
      border-radius: 6px;
      border: 1px solid #ccc;
      outline: none;
      transition: 0.3s;
    }

    input[type="text"]:focus, input[type="password"]:focus {
      border-color: #1976d2;
      box-shadow: 0 0 5px rgba(25, 118, 210, 0.3);
    }

    button {
      background-color: #1976d2;
      color: white;
      border: none;
      padding: 8px 16px;
      border-radius: 6px;
      cursor: pointer;
      transition: 0.3s;
    }

    button:hover {
      background-color: #0d47a1;
    }

    a {
      color: #1976d2;
      text-decoration: none;
    }

    a:hover {
      text-decoration: underline;
    }
  </style>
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
